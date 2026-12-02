import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pay_rent/features/ocr/data/preview_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';

const _all = FrameRect(0, 0, 1, 1);

/// A 40 × 20 sensor frame, dark, with a bright red block in its top-left
/// corner (x < 10, y < 6), as three YUV planes.
PreviewFrame _yuvFrame({int rotation = 90}) {
  const w = 40;
  const h = 20;
  final y = Uint8List(w * h);
  final u = Uint8List(w * h ~/ 4)..fillRange(0, w * h ~/ 4, 128);
  final v = Uint8List(w * h ~/ 4)..fillRange(0, w * h ~/ 4, 128);
  for (var row = 0; row < 6; row++) {
    for (var col = 0; col < 10; col++) {
      y[row * w + col] = 120;
      v[(row >> 1) * (w ~/ 2) + (col >> 1)] = 230;
      u[(row >> 1) * (w ~/ 2) + (col >> 1)] = 90;
    }
  }
  return PreviewFrame(
    width: w,
    height: h,
    rotation: rotation,
    planes: [
      PreviewPlane(y, rowStride: w),
      PreviewPlane(u, rowStride: w ~/ 2),
      PreviewPlane(v, rowStride: w ~/ 2),
    ],
  );
}

bool _isRed(img.Pixel p) => p.r > 150 && p.g < 90 && p.b < 120;
bool _isDark(img.Pixel p) => p.r < 30 && p.g < 30 && p.b < 30;

void main() {
  test('a sideways sensor frame comes out upright', () {
    final frame = _yuvFrame();
    expect(frame.uprightWidth, 20);
    expect(frame.uprightHeight, 40);
    final picture = cropPreview(frame, _all)!;
    // Stretched to the shortest long side, keeping the shape.
    expect(picture.height, previewMinLongSide);
    expect(picture.width, previewMinLongSide ~/ 2);
    // Turned clockwise: the sensor's top-left is now the top-right.
    expect(_isRed(picture.getPixel(picture.width - 10, 10)), isTrue);
    expect(_isDark(picture.getPixel(10, 10)), isTrue);
    expect(
      _isDark(picture.getPixel(picture.width - 10, picture.height - 10)),
      isTrue,
    );
  });

  test('each rotation puts the corner where the screen shows it', () {
    for (final (rotation, corner) in [
      (0, (0.1, 0.1)),
      (90, (0.9, 0.1)),
      (180, (0.9, 0.9)),
      (270, (0.1, 0.9)),
    ]) {
      final picture = cropPreview(_yuvFrame(rotation: rotation), _all)!;
      final (fx, fy) = corner;
      expect(
        _isRed(
          picture.getPixel(
            (picture.width * fx).floor(),
            (picture.height * fy).floor(),
          ),
        ),
        isTrue,
        reason: 'rotation $rotation',
      );
    }
  });

  test('only the area is cropped', () {
    // The upright right half of the top quarter: the red block.
    final picture = cropPreview(
      _yuvFrame(),
      const FrameRect(0.5, 0, 0.5, 0.25),
    )!;
    expect(picture.width, previewMinLongSide);
    expect(
      _isRed(picture.getPixel(picture.width ~/ 2, picture.height ~/ 3)),
      isTrue,
    );
    expect(cropPreview(_yuvFrame(), const FrameRect(1, 1, 0.1, 0.1)), isNull);
  });

  test('NV21 in one plane reads the same as three planes', () {
    final colored = img.Image(width: 40, height: 20);
    for (final p in colored) {
      if (p.x < 10 && p.y < 6) {
        p
          ..r = 220
          ..g = 40
          ..b = 40;
      }
    }
    final nv21 = toNv21(colored);
    expect(nv21.length, 40 * 20 * 3 ~/ 2);
    final frame = PreviewFrame(
      width: 40,
      height: 20,
      rotation: 0,
      planes: [PreviewPlane(nv21, rowStride: 40)],
    );
    final picture = cropPreview(frame, _all)!;
    final red = picture.getPixel(30, 30);
    expect(red.r, closeTo(220, 25));
    expect(red.g, closeTo(40, 25));
    expect(
      _isDark(picture.getPixel(picture.width - 20, picture.height - 20)),
      isTrue,
    );
  });

  test('prepares a tall crop turned across, as is and in grayscale', () {
    final images = preparePreviewSync(_yuvFrame(), _all);
    expect(images, hasLength(2));
    for (final image in images) {
      // The upright 20 × 40 crop runs across once turned.
      expect(image.width, greaterThan(image.height));
      expect(image.width.isEven && image.height.isEven, isTrue);
      expect(image.nv21.length, image.width * image.height * 3 ~/ 2);
    }
    // The grayscale version has no color.
    final gray = images[1].nv21;
    final chroma = gray.sublist(images[1].width * images[1].height);
    expect(chroma.every((b) => b == 128), isTrue);
  });
}
