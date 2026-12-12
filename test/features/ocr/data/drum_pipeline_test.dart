import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/ocr/data/drum_pipeline.dart';
import 'package:pay_rent/features/ocr/domain/drum_geometry.dart';
import 'package:pay_rent/features/ocr/domain/drum_reading.dart';

/// Nets that find the whole crop as the window and read a fixed answer.
class FakeNets implements DrumNets {
  final crops = <Float32List>[];
  final strips = <Float32List>[];

  @override
  Future<List<double>> refine(Float32List crop) async {
    crops.add(crop);
    return const [0, 0, 1, 0, 1, 1, 0, 1];
  }

  @override
  Future<List<List<double>>> read(Float32List strip) async {
    strips.add(strip);
    // The first look is sure of itself, the second (turned) is not.
    final sure = strips.length == 1;
    final likely = sure ? 0.95 : 0.4;
    final other = (1 - likely) / 9;
    return [
      for (var drum = 0; drum < drumCount; drum++)
        [
          for (var i = 0; i < 10; i++)
            if (i == drum) likely else other,
        ],
    ];
  }
}

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('drum'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// A wide picture, red on the left and blue on the right.
  String twoColors() {
    final picture = img.Image(width: 800, height: 240);
    for (final pixel in picture) {
      pixel
        ..r = pixel.x < 400 ? 255 : 0
        ..g = 0
        ..b = pixel.x < 400 ? 0 : 255;
    }
    final path = p.join(dir.path, 'photo.png');
    File(path).writeAsBytesSync(img.encodePng(picture));
    return path;
  }

  test('cuts the crop upright and turned half a turn', () async {
    final crops = await prepareDrumCrops(twoColors());
    expect(crops, hasLength(2));
    expect(crops.first.width, 500);
    expect(
      crops.first.refinerInput,
      hasLength(refinerHeight * refinerWidth * 3),
    );
    // First crop: red at the left (r high), second one turned: blue there.
    expect(crops[0].refinerInput[0], closeTo(1, 0.01));
    expect(crops[1].refinerInput[0], closeTo(0, 0.01));
    expect(crops[1].refinerInput[2], closeTo(1, 0.01));
  });

  test('the strip runs left to right across the window', () async {
    final crop = (await prepareDrumCrops(twoColors())).first;
    final strip = cutStrip(crop, const [0, 0, 1, 0, 1, 1, 0, 1]);
    expect(strip, hasLength(stripHeight * stripWidth * 3));
    // Top row, first pixel: red; last pixel: blue.
    expect(strip[0], closeTo(1, 0.02));
    expect(strip[2], closeTo(0, 0.02));
    const last = (stripWidth - 1) * 3;
    expect(strip[last], closeTo(0, 0.02));
    expect(strip[last + 2], closeTo(1, 0.02));
  });

  test('reads the drums and keeps the way up the reader is surer of', () async {
    final nets = FakeNets();
    final reading = await DrumPipeline(nets).read(twoColors());
    expect(nets.crops, hasLength(2));
    expect(reading?.digits, [0, 1, 2, 3, 4, 5, 6, 7]);
    expect(reading?.isSure, isTrue);
  });

  test('gives nothing for a file that is no picture', () async {
    final path = p.join(dir.path, 'nothing.jpg');
    File(path).writeAsStringSync('not a picture');
    expect(await DrumPipeline(FakeNets()).read(path), isNull);
  });
}
