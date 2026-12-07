import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('ocr-prep'));
  tearDown(() => dir.deleteSync(recursive: true));

  String writePhoto(int width, int height) {
    final picture = img.Image(width: width, height: height)
      ..clear(img.ColorRgb8(255, 255, 255));
    final path = '${dir.path}/photo.jpg';
    File(path).writeAsBytesSync(img.encodeJpg(picture));
    return path;
  }

  test('a tall frame is turned so the digits run across', () async {
    final photo = writePhoto(1200, 1600);
    // A view the photo's shape (3:4) with a tall frame in it.
    const frame = ViewFrame(
      viewWidth: 300,
      viewHeight: 400,
      left: 120,
      top: 50,
      width: 60,
      height: 300,
    );
    final images = await prepareForOcr(
      photo,
      outDir: '${dir.path}/out',
      frame: frame,
    );
    expect(images, hasLength(4));
    for (final image in images) {
      expect(image.width, greaterThan(image.height));
      expect(File(image.path).existsSync(), isTrue);
    }
    // Upright and upside down, each in color and enhanced.
    expect(images.map((i) => p.basename(i.path)), [
      'color-0.jpg',
      'enhanced-0.jpg',
      'color-180.jpg',
      'enhanced-180.jpg',
    ]);
    expect(images[1].colorPath, images[0].path);
  });

  test('a closer look enlarges a small register', () async {
    final photo = writePhoto(1200, 1600);
    // A wide, low frame: the register of a flat's water meter.
    const frame = ViewFrame(
      viewWidth: 300,
      viewHeight: 400,
      left: 100,
      top: 190,
      width: 80,
      height: 20,
    );
    final first = await prepareForOcr(
      photo,
      outDir: '${dir.path}/out',
      frame: frame,
    );
    final closer = await prepareForOcr(
      photo,
      outDir: '${dir.path}/out',
      frame: frame,
      closer: true,
    );
    expect(closer, hasLength(4));
    expect(closer.first.height, greaterThanOrEqualTo(480));
    expect(closer.first.height, greaterThan(first.first.height));
    expect(p.basename(closer.first.path), 'closer-color-0.jpg');
  });

  group('variants for the bench', () {
    // A wide, low frame, as the register of a flat's water meter.
    const frame = ViewFrame(
      viewWidth: 300,
      viewHeight: 400,
      left: 100,
      top: 190,
      width: 80,
      height: 20,
    );

    test('the app prepares the base variant only', () async {
      final photo = writePhoto(1200, 1600);
      final images = await prepareForOcr(
        photo,
        outDir: '${dir.path}/out',
        frame: frame,
      );
      expect(images.map((i) => i.variant).toSet(), {'base'});
      expect(images, hasLength(4));
    });

    test('a crop height sets the height of the framed crop', () async {
      final photo = writePhoto(1200, 1600);
      final images = await prepareForOcr(
        photo,
        outDir: '${dir.path}/out',
        frame: frame,
        variants: const [PrepVariant.crop80, PrepVariant.crop200],
      );
      final heights = {for (final i in images) i.variant: i.height};
      expect(heights, {'crop80': 80, 'crop200': 200});
      expect(images, hasLength(8));
      // Told apart on disk.
      expect(images.map((i) => i.path).toSet(), hasLength(8));
    });

    test('a pixel filter adds one picture per turn, in its own file', () async {
      final photo = writePhoto(1200, 1600);
      final images = await prepareForOcr(
        photo,
        outDir: '${dir.path}/out',
        frame: frame,
        variants: [
          for (final v in PrepVariant.values)
            if (v.filter) v,
        ],
      );
      final filters = PrepVariant.values.where((v) => v.filter).toList();
      expect(images, hasLength(filters.length * 2));
      for (final image in images) {
        expect(File(image.path).existsSync(), isTrue);
        expect(File(image.colorPath).existsSync(), isTrue);
        expect(image.path, isNot(image.colorPath));
      }
      expect(
        images.map((i) => i.variant).toSet(),
        filters.map((v) => v.name).toSet(),
      );
    });

    test('crop heights are skipped for a photo without a frame', () async {
      final photo = writePhoto(800, 600);
      final images = await prepareForOcr(
        photo,
        outDir: '${dir.path}/out',
        variants: const [PrepVariant.crop120, PrepVariant.gray],
      );
      expect(images.map((i) => i.variant).toSet(), {'gray'});
      expect(images, hasLength(4));
    });

    test('the closer look is always the base', () async {
      final photo = writePhoto(1200, 1600);
      final images = await prepareForOcr(
        photo,
        outDir: '${dir.path}/out',
        frame: frame,
        closer: true,
        variants: const [PrepVariant.gray],
      );
      expect(images.map((i) => i.variant).toSet(), {'base'});
    });
  });

  test('a photo without a frame is read in all four turns', () async {
    final photo = writePhoto(800, 600);
    final images = await prepareForOcr(photo, outDir: '${dir.path}/out');
    expect(images, hasLength(8));
    expect(images[2].width, 600);
    expect(images[2].height, 800);
  });

  test('redness tells red digits from black ones', () {
    final picture = img.Image(width: 300, height: 100)
      ..clear(img.ColorRgb8(245, 245, 240));
    // A black stroke, a red stroke, and a white digit on a red drum.
    img.fillRect(
      picture,
      x1: 40,
      y1: 20,
      x2: 55,
      y2: 80,
      color: img.ColorRgb8(30, 30, 30),
    );
    img.fillRect(
      picture,
      x1: 140,
      y1: 20,
      x2: 155,
      y2: 80,
      color: img.ColorRgb8(210, 40, 40),
    );
    img.fillRect(
      picture,
      x1: 200,
      y1: 0,
      x2: 299,
      y2: 99,
      color: img.ColorRgb8(200, 30, 35),
    );
    img.fillRect(
      picture,
      x1: 240,
      y1: 20,
      x2: 255,
      y2: 80,
      color: img.ColorRgb8(250, 250, 250),
    );

    final black = rednessOf(picture, const OcrBox(20, 10, 60, 80));
    final red = rednessOf(picture, const OcrBox(120, 10, 60, 80));
    final onRed = rednessOf(picture, const OcrBox(220, 10, 60, 80));
    expect(black, lessThan(0.05));
    expect(red, greaterThan(0.2));
    expect(onRed, greaterThan(0.5));
  });

  test('deskew levels a slanted crop', () async {
    // A red bar leaning 30° down to the right (clockwise), as the digits
    // of a meter photographed at a slant run.
    final picture = img.Image(width: 1200, height: 800)
      ..clear(img.ColorRgb8(255, 255, 255));
    final dx = 700 * math.cos(30 * math.pi / 180);
    final dy = 700 * math.sin(30 * math.pi / 180);
    img.drawLine(
      picture,
      x1: 250,
      y1: 150,
      x2: (250 + dx).round(),
      y2: (150 + dy).round(),
      color: img.ColorRgb8(255, 0, 0),
      thickness: 14,
    );
    final path = '${dir.path}/photo.png';
    File(path).writeAsBytesSync(img.encodePng(picture));
    // The whole photo as the frame.
    const frame = ViewFrame(
      viewWidth: 1200,
      viewHeight: 800,
      left: 0,
      top: 0,
      width: 1200,
      height: 800,
    );

    /// How far apart, up and down, the bar's pixels lie.
    Future<double> spread(double deskew) async {
      final images = await prepareForOcr(
        path,
        outDir: '${dir.path}/out-$deskew',
        frame: frame,
        deskew: deskew,
      );
      expect(images.first.turn, 0);
      expect(p.basename(images.first.path), startsWith('deskew-'));
      final out = img.decodeImage(File(images.first.path).readAsBytesSync())!;
      var top = out.height;
      var bottom = 0;
      for (final pixel in out) {
        // Red, in the middle columns: the turn leaves black corners.
        if (pixel.r - pixel.g > 100 &&
            pixel.x > out.width * 0.45 &&
            pixel.x < out.width * 0.55) {
          top = math.min(top, pixel.y);
          bottom = math.max(bottom, pixel.y);
        }
      }
      return (bottom - top) / out.height;
    }

    expect(await spread(-30), lessThan(0.1));
    expect(await spread(30), greaterThan(0.15));
  });

  test('the images say how far each was turned', () async {
    final photo = writePhoto(1200, 800);
    const frame = ViewFrame(
      viewWidth: 300,
      viewHeight: 200,
      left: 30,
      top: 60,
      width: 240,
      height: 80,
    );
    final images = await prepareForOcr(
      photo,
      outDir: '${dir.path}/out',
      frame: frame,
    );
    expect(images.map((i) => i.turn), [0, 0, 180, 180]);
  });
}
