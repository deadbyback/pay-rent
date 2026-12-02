import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';

/// One plane of a camera preview frame.
class PreviewPlane {
  const new(this.bytes, {required this.rowStride, this.pixelStride = 1});

  final Uint8List bytes;

  /// Bytes from one row to the next.
  final int rowStride;

  /// Bytes from one pixel to the next in a row.
  final int pixelStride;
}

/// A frame of the live camera preview, as the sensor delivers it: three
/// YUV 4:2:0 planes (Android's YUV_420_888), or one NV21 plane (Y, then
/// V and U interleaved).
class PreviewFrame {
  const new({
    required this.width,
    required this.height,
    required this.rotation,
    required this.planes,
  });

  /// Size as the sensor delivers it, usually lying on its side.
  final int width;
  final int height;

  /// Degrees clockwise that turn the frame upright, as on the screen.
  final int rotation;
  final List<PreviewPlane> planes;

  bool get _sideways => rotation % 180 != 0;

  /// Size once turned upright.
  int get uprightWidth => _sideways ? height : width;
  int get uprightHeight => _sideways ? width : height;
}

/// A picture ready for the recognizer, in memory: NV21 bytes of an even
/// size, and the color picture for telling red drums from black ones.
typedef PreparedPreview = ({
  Uint8List nv21,
  int width,
  int height,
  img.Image color,
});

/// The longest side the recognizer gets from a preview: fast enough to
/// read a few times a second, digits still tall enough.
const previewLongSide = 1000;

/// The shortest it gets: small crops are stretched to it.
const previewMinLongSide = 720;

/// Prepares the part of [frame] inside [area] (fractions of the upright
/// frame) for the recognizer, the way a photo's crop is prepared: turned
/// so its long side runs across and then by [turn] degrees (0 or 180),
/// as is and in grayscale with stretched contrast.
Future<List<PreparedPreview>> preparePreview(
  PreviewFrame frame,
  FrameRect area, {
  int turn = 0,
}) => Isolate.run(() => preparePreviewSync(frame, area, turn: turn));

/// [preparePreview] without the isolate, for tests.
List<PreparedPreview> preparePreviewSync(
  PreviewFrame frame,
  FrameRect area, {
  int turn = 0,
}) {
  var picture = cropPreview(frame, area);
  if (picture == null) return const [];
  if (picture.height > picture.width) {
    picture = img.copyRotate(picture, angle: 90);
  }
  if (turn != 0) picture = img.copyRotate(picture, angle: turn);
  final enhanced = img.normalize(
    img.grayscale(img.Image.from(picture)),
    min: 0,
    max: 255,
  );
  return [
    (
      nv21: toNv21(picture),
      width: picture.width & ~1,
      height: picture.height & ~1,
      color: picture,
    ),
    (
      nv21: toNv21(enhanced, gray: true),
      width: enhanced.width & ~1,
      height: enhanced.height & ~1,
      color: picture,
    ),
  ];
}

/// The part of [frame] inside [area] (fractions of the upright frame),
/// upright and in color, its long side between [previewMinLongSide] and
/// [previewLongSide]. `null` when the area misses the frame.
img.Image? cropPreview(PreviewFrame frame, FrameRect area) {
  final uw = frame.uprightWidth;
  final uh = frame.uprightHeight;
  final left = area.left.clamp(0.0, 1.0) * uw;
  final top = area.top.clamp(0.0, 1.0) * uh;
  final right = (area.left + area.width).clamp(0.0, 1.0) * uw;
  final bottom = (area.top + area.height).clamp(0.0, 1.0) * uh;
  final cropW = right - left;
  final cropH = bottom - top;
  if (cropW < 8 || cropH < 8) return null;
  final long = math.max(cropW, cropH);
  final scale = long.clamp(previewMinLongSide, previewLongSide) / long;
  final outW = math.max(2, (cropW * scale).round());
  final outH = math.max(2, (cropH * scale).round());
  final out = img.Image(width: outW, height: outH);
  final sampler = _YuvSampler(frame);
  final stepX = cropW / outW;
  final stepY = cropH / outH;
  for (var oy = 0; oy < outH; oy++) {
    final uy = top + (oy + 0.5) * stepY - 0.5;
    for (var ox = 0; ox < outW; ox++) {
      final ux = left + (ox + 0.5) * stepX - 0.5;
      sampler.rgbAt(ux, uy, out.getPixel(ox, oy));
    }
  }
  return out;
}

/// Reads colors off a YUV frame at upright coordinates.
class _YuvSampler {
  new(this.frame)
    : y = frame.planes[0],
      _nv21 = frame.planes.length < 3,
      _maxX = frame.width - 1,
      _maxY = frame.height - 1;

  final PreviewFrame frame;
  final PreviewPlane y;
  final bool _nv21;
  final int _maxX;
  final int _maxY;

  /// Sensor coordinates of the upright point ([ux], [uy]).
  (double, double) _sensor(double ux, double uy) => switch (frame.rotation) {
    90 => (uy, _maxY - ux),
    180 => (_maxX - ux, _maxY - uy),
    270 => (_maxX - uy, ux),
    _ => (ux, uy),
  };

  int _luma(int x, int y) => this.y.bytes[y * this.y.rowStride + x];

  /// (U, V) at sensor pixel ([x], [y]).
  (int, int) _chroma(int x, int y) {
    final cx = x >> 1;
    final cy = y >> 1;
    if (_nv21) {
      final plane = frame.planes.length == 2 ? frame.planes[1] : this.y;
      final base = frame.planes.length == 2
          ? 0
          : this.y.rowStride * frame.height;
      final i = base + cy * plane.rowStride + cx * 2;
      final bytes = plane.bytes;
      if (i + 1 >= bytes.length) return (128, 128);
      return (bytes[i + 1], bytes[i]);
    }
    final u = frame.planes[1];
    final v = frame.planes[2];
    final iu = cy * u.rowStride + cx * u.pixelStride;
    final iv = cy * v.rowStride + cx * v.pixelStride;
    return (
      iu < u.bytes.length ? u.bytes[iu] : 128,
      iv < v.bytes.length ? v.bytes[iv] : 128,
    );
  }

  /// Writes the color at upright ([ux], [uy]) into [pixel]: brightness
  /// blended from the four nearest pixels, color from the nearest.
  void rgbAt(double ux, double uy, img.Pixel pixel) {
    final (sx, sy) = _sensor(ux, uy);
    final x = sx.clamp(0.0, _maxX.toDouble());
    final yy = sy.clamp(0.0, _maxY.toDouble());
    final x0 = x.floor();
    final y0 = yy.floor();
    final x1 = math.min(x0 + 1, _maxX);
    final y1 = math.min(y0 + 1, _maxY);
    final fx = x - x0;
    final fy = yy - y0;
    final top = _luma(x0, y0) * (1 - fx) + _luma(x1, y0) * fx;
    final bottom = _luma(x0, y1) * (1 - fx) + _luma(x1, y1) * fx;
    final luma = top * (1 - fy) + bottom * fy;
    final (u, v) = _chroma(x.round(), yy.round());
    final du = u - 128;
    final dv = v - 128;
    pixel
      ..r = (luma + 1.402 * dv).clamp(0, 255)
      ..g = (luma - 0.344 * du - 0.714 * dv).clamp(0, 255)
      ..b = (luma + 1.772 * du).clamp(0, 255);
  }
}

/// [picture] as NV21 bytes, cut to an even size. A [gray] picture gets
/// neutral color.
Uint8List toNv21(img.Image picture, {bool gray = false}) {
  final w = picture.width & ~1;
  final h = picture.height & ~1;
  final out = Uint8List(w * h + w * h ~/ 2);
  var i = 0;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final p = picture.getPixel(x, y);
      out[i++] = (0.299 * p.r + 0.587 * p.g + 0.114 * p.b).round().clamp(
        0,
        255,
      );
    }
  }
  if (gray) {
    out.fillRange(i, out.length, 128);
    return out;
  }
  for (var y = 0; y < h; y += 2) {
    for (var x = 0; x < w; x += 2) {
      final p = picture.getPixel(x, y);
      final r = p.r.toDouble();
      final g = p.g.toDouble();
      final b = p.b.toDouble();
      out[i++] = (0.5 * r - 0.4187 * g - 0.0813 * b + 128).round().clamp(
        0,
        255,
      );
      out[i++] = (-0.1687 * r - 0.3313 * g + 0.5 * b + 128).round().clamp(
        0,
        255,
      );
    }
  }
  return out;
}
