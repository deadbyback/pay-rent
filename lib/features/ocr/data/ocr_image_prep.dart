import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';

/// A picture ready for the recognizer. `colorPath` is the color version
/// of the same picture, for telling red drums from black ones.
typedef OcrImage = ({String path, String colorPath, int width, int height});

/// Width the recognizer gets: digits stay tall enough without wasting
/// time on huge pictures.
const _maxWidth = 1600;
const _minWidth = 900;

/// Longest side of a whole photo (no frame) given to the recognizer.
const _maxSide = 1600;

/// Prepares [photoPath] for the recognizer and writes the pictures into
/// [outDir].
///
/// With a camera [frame], the photo is cropped to it (with a margin) and
/// turned so the frame's long side is horizontal: a meter mounted on its
/// side is aimed at with a tall frame. The crop is read upright and upside
/// down, since a tall frame can't tell which way the digits run. Without a
/// frame (a gallery photo), the whole picture is read in all four turns.
///
/// Each turn comes as is and in grayscale with stretched contrast, which
/// reads better on dim or glossy dials.
Future<List<OcrImage>> prepareForOcr(
  String photoPath, {
  required String outDir,
  ViewFrame? frame,
}) => Isolate.run(() {
  final bytes = File(photoPath).readAsBytesSync();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return const <OcrImage>[];
  var picture = img.bakeOrientation(decoded);
  final List<int> turns;
  if (frame != null) {
    final area = frame
        .onPicture(picture.width.toDouble(), picture.height.toDouble())
        .inflate(0.08);
    picture = img.copyCrop(
      picture,
      x: (area.left * picture.width).round(),
      y: (area.top * picture.height).round(),
      width: (area.width * picture.width).round().clamp(1, picture.width),
      height: (area.height * picture.height).round().clamp(1, picture.height),
    );
    if (picture.height > picture.width) {
      picture = img.copyRotate(picture, angle: 90);
    }
    if (picture.width > _maxWidth) {
      picture = img.copyResize(picture, width: _maxWidth);
    } else if (picture.width < _minWidth) {
      picture = img.copyResize(
        picture,
        width: _minWidth,
        interpolation: img.Interpolation.cubic,
      );
    }
    turns = const [0, 180];
  } else {
    if (picture.width >= picture.height && picture.width > _maxSide) {
      picture = img.copyResize(picture, width: _maxSide);
    } else if (picture.height > _maxSide) {
      picture = img.copyResize(picture, height: _maxSide);
    }
    turns = const [0, 90, 180, 270];
  }
  Directory(outDir).createSync(recursive: true);
  String write(String name, img.Image image) {
    final path = p.join(outDir, name);
    File(path).writeAsBytesSync(img.encodeJpg(image, quality: 92));
    return path;
  }

  return [
    for (final turn in turns)
      ...() {
        final color = turn == 0
            ? picture
            : img.copyRotate(picture, angle: turn);
        final colorPath = write('color-$turn.jpg', color);
        final enhanced = img.normalize(
          img.grayscale(img.Image.from(color)),
          min: 0,
          max: 255,
        );
        return [
          (
            path: colorPath,
            colorPath: colorPath,
            width: color.width,
            height: color.height,
          ),
          (
            path: write('enhanced-$turn.jpg', enhanced),
            colorPath: colorPath,
            width: color.width,
            height: color.height,
          ),
        ];
      }(),
  ];
});

/// How red each box in [boxes] is on the picture at [colorPath]: the share
/// of its pixels that are clearly red. Boxes are shrunk a little so a
/// neighbor's edge doesn't count.
Future<List<double>> measureRedness(String colorPath, List<OcrBox> boxes) =>
    Isolate.run(() {
      final picture = img.decodeImage(File(colorPath).readAsBytesSync());
      if (picture == null) return [for (final _ in boxes) 0.0];
      return [for (final box in boxes) rednessOf(picture, box)];
    });

/// Share of clearly red pixels inside [box] on [picture].
double rednessOf(img.Image picture, OcrBox box) {
  final insetX = box.width * 0.12;
  final insetY = box.height * 0.08;
  final left = (box.left + insetX).floor().clamp(0, picture.width - 1);
  final right = (box.right - insetX).ceil().clamp(left + 1, picture.width);
  final top = (box.top + insetY).floor().clamp(0, picture.height - 1);
  final bottom = (box.bottom - insetY).ceil().clamp(top + 1, picture.height);
  var red = 0;
  var all = 0;
  for (var y = top; y < bottom; y++) {
    for (var x = left; x < right; x++) {
      final pixel = picture.getPixel(x, y);
      final r = pixel.r.toInt();
      final other = math.max(pixel.g.toInt(), pixel.b.toInt());
      if (r > 90 && r - other > 45) red++;
      all++;
    }
  }
  return all == 0 ? 0 : red / all;
}

/// Writes the part of [photoPath] inside the camera [frame] (with a
/// margin, turned so the digits run across, at most 1200 px wide) to
/// [outPath]: a sample of meter digits for training a recognizer.
Future<void> cropToFrame(String photoPath, ViewFrame frame, String outPath) =>
    Isolate.run(() {
      final decoded = img.decodeImage(File(photoPath).readAsBytesSync());
      if (decoded == null) throw const FormatException('Not a picture');
      var picture = img.bakeOrientation(decoded);
      final area = frame
          .onPicture(picture.width.toDouble(), picture.height.toDouble())
          .inflate(0.08);
      picture = img.copyCrop(
        picture,
        x: (area.left * picture.width).round(),
        y: (area.top * picture.height).round(),
        width: (area.width * picture.width).round().clamp(1, picture.width),
        height: (area.height * picture.height).round().clamp(1, picture.height),
      );
      if (picture.height > picture.width) {
        picture = img.copyRotate(picture, angle: 90);
      }
      if (picture.width > 1200) picture = img.copyResize(picture, width: 1200);
      File(outPath)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(img.encodeJpg(picture, quality: 90));
    });

/// Longest side of a stored meter photo: enough to read every digit, small
/// enough for backups and PDF exports.
const storedPhotoSize = 2048;

/// Writes an upright copy of [photoPath] no larger than [storedPhotoSize]
/// to [outPath].
Future<String> shrinkPhoto(String photoPath, String outPath) => Isolate.run(() {
  final decoded = img.decodeImage(File(photoPath).readAsBytesSync());
  if (decoded == null) return photoPath;
  var picture = img.bakeOrientation(decoded);
  if (picture.width >= picture.height && picture.width > storedPhotoSize) {
    picture = img.copyResize(picture, width: storedPhotoSize);
  } else if (picture.height > storedPhotoSize) {
    picture = img.copyResize(picture, height: storedPhotoSize);
  }
  File(outPath)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(img.encodeJpg(picture, quality: 85));
  return outPath;
});
