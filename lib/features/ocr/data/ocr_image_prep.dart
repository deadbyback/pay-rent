import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';

/// A picture ready for the recognizer. `colorPath` is the color version
/// of the same picture, for telling red drums from black ones; `variant`
/// is the name of the [PrepVariant] it came from.
typedef OcrImage = ({
  String path,
  String colorPath,
  int width,
  int height,
  String variant,
  int turn,
});

/// Ways to prepare a picture. The app reads [base]; the others exist for
/// the bench, to compare on real photos which one the recognizer reads
/// best (they are not used by the app).
enum PrepVariant {
  /// As the app prepares it: color, and grayscale with stretched contrast.
  base,

  /// A framed crop scaled to this height in pixels (the register's digits
  /// then stand about two thirds of it), in color and stretched grayscale.
  crop80(cropHeight: 80),
  crop120(cropHeight: 120),
  crop200(cropHeight: 200),
  crop320(cropHeight: 320),

  /// Plain grayscale.
  gray,

  /// Grayscale with the local average taken off: even out shadows, glare
  /// and a dial lit from one side.
  local,

  /// Grayscale, sharpened.
  sharp,

  /// The green channel: red drums come out dark on a light dial, as
  /// black digits do, and white digits on them stay light.
  green,

  /// Stretched grayscale with a margin of the dial's color around it.
  padded,

  /// Stretched grayscale, light on dark: white digits on a black dial.
  inverted;

  new({this.cropHeight});

  /// Height a framed crop is scaled to, if this variant sets it.
  final int? cropHeight;

  /// Variants that only change the pixels, not the size.
  bool get filter => cropHeight == null && this != base;
}

/// Width the recognizer gets: digits stay tall enough without wasting
/// time on huge pictures.
const _maxWidth = 1600;
const _minWidth = 900;

/// Margin around the camera frame, as a share of its size: a frame drawn
/// a little tight still holds the digits.
const _margin = 0.08;

/// The closer look: a thinner margin, and the register enlarged to at
/// least this width and height (drum digits behind their windows read
/// best a few hundred pixels tall), up to [_closerMaxWidth].
const _closerMargin = 0.06;
const _closerWidth = 1280;
const _closerHeight = 480;
const _closerMaxWidth = 2400;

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
///
/// With [closer], the frame is cropped with a thinner margin and enlarged
/// (see [_closerHeight]): a second look when the first found no number,
/// as the small drums of a flat's water meter often give.
///
/// With [deskew] (degrees clockwise, see `deskewOf`), the crop is first
/// turned by that angle, to level digits that run slanted or sideways. A
/// framed crop only.
///
/// [variants] (for the bench; the app reads [PrepVariant.base] only) add
/// other preparations of the same picture, each tagged with its name.
/// Crop heights apply to a framed crop only; the closer look is always
/// the base.
Future<List<OcrImage>> prepareForOcr(
  String photoPath, {
  required String outDir,
  ViewFrame? frame,
  bool closer = false,
  double deskew = 0,
  List<PrepVariant> variants = const [PrepVariant.base],
}) => Isolate.run(() {
  final bytes = File(photoPath).readAsBytesSync();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return const <OcrImage>[];
  var picture = img.bakeOrientation(decoded);
  // The framed crop before it is sized, for the variants that size it
  // their own way.
  img.Image? cropped;
  final List<int> turns;
  if (frame != null) {
    final area = frame
        .onPicture(picture.width.toDouble(), picture.height.toDouble())
        .inflate(closer ? _closerMargin : _margin);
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
    if (deskew != 0) {
      // Sized first and turned with plain blending: turning a crop of a
      // 12 MP photo at full size, blended cubic, took seconds.
      if (picture.width > _maxWidth) {
        picture = img.copyResize(picture, width: _maxWidth);
      }
      picture = img.copyRotate(
        picture,
        angle: deskew,
        interpolation: img.Interpolation.linear,
      );
    }
    cropped = picture;
    if (closer) {
      final scale = math.min(
        math.max(_closerWidth / picture.width, _closerHeight / picture.height),
        _closerMaxWidth / picture.width,
      );
      if (scale > 1) {
        picture = img.copyResize(
          picture,
          width: (picture.width * scale).round(),
          height: (picture.height * scale).round(),
          interpolation: img.Interpolation.cubic,
        );
      }
    } else if (picture.width > _maxWidth) {
      picture = img.copyResize(picture, width: _maxWidth);
    } else if (picture.width < _minWidth) {
      picture = img.copyResize(
        picture,
        width: _minWidth,
        interpolation: img.Interpolation.cubic,
      );
    }
    // A leveled crop runs upright already.
    turns = deskew == 0 ? const [0, 180] : const [0];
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

  final prefix = closer
      ? 'closer-'
      : deskew != 0
      ? 'deskew-'
      : '';
  final images = <OcrImage>[];
  for (final variant in closer ? const [PrepVariant.base] : variants) {
    // Crop heights need a framed crop; a gallery photo has none.
    final crop = variant.cropHeight;
    if (crop != null && cropped == null) continue;
    final sized = crop == null
        ? picture
        : img.copyResize(
            cropped!,
            height: crop,
            interpolation: crop > cropped.height
                ? img.Interpolation.cubic
                : img.Interpolation.average,
          );
    final tag = variant == PrepVariant.base ? '' : '${variant.name}-';
    for (final turn in turns) {
      final color = turn == 0 ? sized : img.copyRotate(sized, angle: turn);
      final colorPath = write('$prefix${tag}color-$turn.jpg', color);
      OcrImage image(String path) => (
        path: path,
        colorPath: colorPath,
        width: color.width,
        height: color.height,
        variant: variant.name,
        turn: turn,
      );
      final enhanced = img.normalize(
        img.grayscale(img.Image.from(color)),
        min: 0,
        max: 255,
      );
      if (variant == PrepVariant.base || variant.cropHeight != null) {
        images
          ..add(image(colorPath))
          ..add(image(write('$prefix${tag}enhanced-$turn.jpg', enhanced)));
      } else {
        images.add(
          image(
            write('$prefix$tag$turn.jpg', _filtered(variant, color, enhanced)),
          ),
        );
      }
    }
  }
  return images;
});

/// [color] prepared the way [variant] says (one of the pixel filters).
img.Image _filtered(PrepVariant variant, img.Image color, img.Image enhanced) {
  switch (variant) {
    case PrepVariant.gray:
      return img.grayscale(img.Image.from(color));
    case PrepVariant.local:
      final gray = img.grayscale(img.Image.from(color));
      final blurred = img.gaussianBlur(
        img.Image.from(gray),
        radius: math.max(8, gray.height ~/ 4),
      );
      for (final pixel in gray) {
        final v =
            pixel.r.toInt() - blurred.getPixel(pixel.x, pixel.y).r.toInt();
        final out = (128 + 2 * v).clamp(0, 255);
        pixel
          ..r = out
          ..g = out
          ..b = out;
      }
      return img.normalize(gray, min: 0, max: 255);
    case PrepVariant.sharp:
      return img.convolution(
        img.grayscale(img.Image.from(color)),
        filter: const [0, -1, 0, -1, 5, -1, 0, -1, 0],
      );
    case PrepVariant.green:
      final green = img.Image.from(color);
      for (final pixel in green) {
        final v = pixel.g.toInt();
        pixel
          ..r = v
          ..g = v
          ..b = v;
      }
      return img.normalize(green, min: 0, max: 255);
    case PrepVariant.padded:
      final edge = color.getPixel(0, 0);
      return img.copyExpandCanvas(
        enhanced,
        padding: (color.height * 0.35).round(),
        backgroundColor: img.ColorRgb8(
          edge.luminance.round(),
          edge.luminance.round(),
          edge.luminance.round(),
        ),
      );
    case PrepVariant.inverted:
      return img.invert(img.Image.from(enhanced));
    case PrepVariant.base:
    case PrepVariant.crop80:
    case PrepVariant.crop120:
    case PrepVariant.crop200:
    case PrepVariant.crop320:
      return enhanced;
  }
}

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
