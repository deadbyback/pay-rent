import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pay_rent/features/ocr/domain/drum_geometry.dart';
import 'package:pay_rent/features/ocr/domain/drum_reading.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';

/// The two networks of the drum model, as the pipeline calls them. An
/// interface so tests need no native runtime.
abstract interface class DrumNets {
  /// Finds the register window in a crop: [crop] is
  /// [refinerHeight] × [refinerWidth] × 3 (rows, columns, RGB), 0–1, and the
  /// answer is the window's four corners (top left, top right, bottom
  /// right, bottom left) as eight fractions of the crop, `x, y` each.
  Future<List<double>> refine(Float32List crop);

  /// Reads the drums off a strip: [strip] is [stripHeight] × [stripWidth]
  /// × 3, 0–1, and the answer is ten probabilities for each of the
  /// [drumCount] drums.
  Future<List<List<double>>> read(Float32List strip);
}

/// Size of the crop the refiner looks at.
const refinerWidth = 384;
const refinerHeight = 128;

/// Width the framed crop is brought to before it is looked at: the
/// refiner was trained on windows a few hundred pixels wide, and a larger
/// crop shrunk in one step alias its digits.
const _regionWidth = 500;

/// Margin around the camera frame, as a share of its size.
const _margin = 0.08;

/// The framed part of a photo, upright and sized, ready for the refiner.
typedef DrumCrop = ({
  int width,
  int height,
  Uint8List rgb,
  Float32List refinerInput,
});

/// Cuts the framed part of [photoPath] (the whole photo without a
/// [frame]) and turns it so the digits run left to right, upright and
/// upside down: the model never saw a window the wrong way up, and a
/// tall frame can't tell which way the digits run.
Future<List<DrumCrop>> prepareDrumCrops(String photoPath, {ViewFrame? frame}) =>
    Isolate.run(() {
      final decoded = img.decodeImage(File(photoPath).readAsBytesSync());
      if (decoded == null) return const <DrumCrop>[];
      var picture = img.bakeOrientation(decoded);
      if (frame != null) {
        final area = frame
            .onPicture(picture.width.toDouble(), picture.height.toDouble())
            .inflate(_margin);
        picture = img.copyCrop(
          picture,
          x: (area.left * picture.width).round(),
          y: (area.top * picture.height).round(),
          width: (area.width * picture.width).round().clamp(1, picture.width),
          height: (area.height * picture.height).round().clamp(
            1,
            picture.height,
          ),
        );
      }
      if (picture.height > picture.width) {
        picture = img.copyRotate(picture, angle: 90);
      }
      if (picture.width > _regionWidth) {
        picture = img.copyResize(
          picture,
          width: _regionWidth,
          interpolation: img.Interpolation.linear,
        );
      }
      return [
        for (final turned in [picture, img.copyRotate(picture, angle: 180)])
          _crop(turned),
      ];
    });

DrumCrop _crop(img.Image region) {
  final rgb = region.convert(numChannels: 3, format: img.Format.uint8);
  final small = img.copyResize(
    rgb,
    width: refinerWidth,
    height: refinerHeight,
    interpolation: img.Interpolation.linear,
  );
  final bytes = small.getBytes(order: img.ChannelOrder.rgb);
  final input = Float32List(bytes.length);
  for (var i = 0; i < bytes.length; i++) {
    input[i] = bytes[i] / 255;
  }
  return (
    width: rgb.width,
    height: rgb.height,
    rgb: rgb.getBytes(order: img.ChannelOrder.rgb),
    refinerInput: input,
  );
}

/// Cuts the strip of drums out of [crop] between the window's [corners]
/// (the refiner's eight numbers).
Future<Float32List> cutDrumStrip(DrumCrop crop, List<double> corners) =>
    Isolate.run(() => cutStrip(crop, corners));

/// The synchronous part of [cutDrumStrip].
Float32List cutStrip(DrumCrop crop, List<double> corners) {
  final points = stripCorners(
    cornersInCrop(
      corners,
      width: crop.width.toDouble(),
      height: crop.height.toDouble(),
    ),
  );
  final out = Float32List(stripWidth * stripHeight * 3);
  final w = crop.width;
  final h = crop.height;
  final rgb = crop.rgb;
  var o = 0;
  for (var row = 0; row < stripHeight; row++) {
    for (var column = 0; column < stripWidth; column++) {
      final source = stripSource(points, column, row);
      // Pixel centers sit at +0.5, so pixel i holds the point i + 0.5.
      final x = (source.x - 0.5).clamp(0.0, w - 1.0);
      final y = (source.y - 0.5).clamp(0.0, h - 1.0);
      final x0 = x.floor();
      final y0 = y.floor();
      final x1 = x0 + 1 < w ? x0 + 1 : x0;
      final y1 = y0 + 1 < h ? y0 + 1 : y0;
      final fx = x - x0;
      final fy = y - y0;
      for (var c = 0; c < 3; c++) {
        final top =
            rgb[(y0 * w + x0) * 3 + c] * (1 - fx) +
            rgb[(y0 * w + x1) * 3 + c] * fx;
        final bottom =
            rgb[(y1 * w + x0) * 3 + c] * (1 - fx) +
            rgb[(y1 * w + x1) * 3 + c] * fx;
        out[o++] = (top * (1 - fy) + bottom * fy) / 255;
      }
    }
  }
  return out;
}

/// Reads the drums of a meter off a photo: finds the register window,
/// cuts the strip of drums and reads each drum.
class DrumPipeline {
  const new(this.nets);

  final DrumNets nets;

  /// The reading of the framed part of [photoPath], null when the photo
  /// can't be read. Of the two ways up the crop may be turned, the one
  /// the reader is surer of wins.
  Future<DrumReading?> read(String photoPath, {ViewFrame? frame}) async {
    final crops = await prepareDrumCrops(photoPath, frame: frame);
    DrumReading? best;
    for (final crop in crops) {
      final corners = await nets.refine(crop.refinerInput);
      final strip = await cutDrumStrip(crop, corners);
      final reading = DrumReading.fromProbabilities(await nets.read(strip));
      if (best == null || reading.meanConfidence > best.meanConfidence) {
        best = reading;
      }
    }
    return best;
  }
}
