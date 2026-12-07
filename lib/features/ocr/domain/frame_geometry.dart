import 'dart:math' as math;

/// A rectangle as fractions (0–1) of a picture's width and height.
class FrameRect {
  const new(this.left, this.top, this.width, this.height);

  final double left;
  final double top;
  final double width;
  final double height;

  /// Grown by [fraction] of its size on each side, kept inside the picture.
  FrameRect inflate(double fraction) {
    final l = (left - width * fraction).clamp(0.0, 1.0);
    final t = (top - height * fraction).clamp(0.0, 1.0);
    final r = (left + width * (1 + fraction)).clamp(0.0, 1.0);
    final b = (top + height * (1 + fraction)).clamp(0.0, 1.0);
    return FrameRect(l, t, r - l, b - t);
  }

  @override
  String toString() => 'FrameRect($left, $top, $width, $height)';
}

/// Where a frame drawn over a camera preview falls on the photo.
///
/// The preview of a [pictureWidth] × [pictureHeight] photo fills a
/// [viewWidth] × [viewHeight] view, cropped at the edges (cover); the frame
/// is given in view pixels.
FrameRect frameOnPicture({
  required double pictureWidth,
  required double pictureHeight,
  required double viewWidth,
  required double viewHeight,
  required double frameLeft,
  required double frameTop,
  required double frameWidth,
  required double frameHeight,
}) {
  final scale = viewWidth / pictureWidth > viewHeight / pictureHeight
      ? viewWidth / pictureWidth
      : viewHeight / pictureHeight;
  // The part of the photo the view shows, in photo pixels.
  final shownWidth = viewWidth / scale;
  final shownHeight = viewHeight / scale;
  final offsetX = (pictureWidth - shownWidth) / 2;
  final offsetY = (pictureHeight - shownHeight) / 2;
  return FrameRect(
    (offsetX + frameLeft / scale) / pictureWidth,
    (offsetY + frameTop / scale) / pictureHeight,
    frameWidth / scale / pictureWidth,
    frameHeight / scale / pictureHeight,
  );
}

/// A frame drawn over a camera preview that fills a view (cover).
class ViewFrame {
  const new({
    required this.viewWidth,
    required this.viewHeight,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final double viewWidth;
  final double viewHeight;
  final double left;
  final double top;
  final double width;
  final double height;

  /// The frame as fractions of the view, to remember it.
  FrameRect get fraction => FrameRect(
    left / viewWidth,
    top / viewHeight,
    width / viewWidth,
    height / viewHeight,
  );

  /// The frame turned a quarter around its center, as the turn button
  /// does for a meter mounted on its side; shrunk if it no longer fits
  /// the view.
  ViewFrame get turned {
    var w = height;
    var h = width;
    final fit = math.min(1, math.min(viewWidth / w, viewHeight / h));
    w *= fit;
    h *= fit;
    return ViewFrame(
      viewWidth: viewWidth,
      viewHeight: viewHeight,
      left: (left + width / 2 - w / 2).clamp(0, viewWidth - w),
      top: (top + height / 2 - h / 2).clamp(0, viewHeight - h),
      width: w,
      height: h,
    );
  }

  /// Where the frame falls on a photo of the given size.
  FrameRect onPicture(double pictureWidth, double pictureHeight) =>
      frameOnPicture(
        pictureWidth: pictureWidth,
        pictureHeight: pictureHeight,
        viewWidth: viewWidth,
        viewHeight: viewHeight,
        frameLeft: left,
        frameTop: top,
        frameWidth: width,
        frameHeight: height,
      );
}
