import 'dart:io';
import 'dart:isolate';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';

/// A picture ready for the recognizer.
typedef OcrImage = ({String path, int width, int height});

/// Width the recognizer gets: digits stay tall enough without wasting
/// time on huge pictures.
const _maxWidth = 1600;
const _minWidth = 900;

/// Crops [photoPath] to the camera [frame] (with a margin) and writes two
/// versions
/// into [outDir]: the crop as is, and a grayscale one with stretched
/// contrast, which reads better on dim or glossy dials.
Future<List<OcrImage>> prepareForOcr(
  String photoPath, {
  required String outDir,
  ViewFrame? frame,
}) => Isolate.run(() {
  final bytes = File(photoPath).readAsBytesSync();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return const <OcrImage>[];
  var picture = img.bakeOrientation(decoded);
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
  Directory(outDir).createSync(recursive: true);
  OcrImage write(String name, img.Image image) {
    final path = p.join(outDir, name);
    File(path).writeAsBytesSync(img.encodeJpg(image, quality: 92));
    return (path: path, width: image.width, height: image.height);
  }

  final enhanced = img.normalize(
    img.grayscale(img.Image.from(picture)),
    min: 0,
    max: 255,
  );
  return [write('crop.jpg', picture), write('enhanced.jpg', enhanced)];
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
