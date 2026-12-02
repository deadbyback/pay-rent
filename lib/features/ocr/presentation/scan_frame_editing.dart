import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';

/// The smallest frame side, in logical pixels: still easy to grab.
const minFrameSide = 72.0;

/// How close to a corner a touch grabs it for resizing.
const cornerGrab = 40.0;

/// The default frame: a wide box a little above the middle, as drums are.
Rect scanFrame(Size view) {
  final width = view.width * 0.86;
  final height = width / 3;
  return Rect.fromLTWH(
    (view.width - width) / 2,
    view.height * 0.4 - height / 2,
    width,
    height,
  );
}

/// [frame] kept whole inside [view].
Rect keepInside(Rect frame, Size view) {
  final width = math.min(frame.width, view.width);
  final height = math.min(frame.height, view.height);
  return Rect.fromLTWH(
    frame.left.clamp(0, view.width - width),
    frame.top.clamp(0, view.height - height),
    width,
    height,
  );
}

/// [frame] dragged by [delta].
Rect moveFrame(Rect frame, Offset delta, Size view) =>
    keepInside(frame.shift(delta), view);

/// The corner of [frame] within [cornerGrab] of [point], if any: the
/// opposite corner, which stays put while resizing.
Offset? anchorFor(Rect frame, Offset point) {
  final corners = [
    (frame.topLeft, frame.bottomRight),
    (frame.topRight, frame.bottomLeft),
    (frame.bottomLeft, frame.topRight),
    (frame.bottomRight, frame.topLeft),
  ];
  for (final (corner, opposite) in corners) {
    if ((corner - point).distance <= cornerGrab) return opposite;
  }
  return null;
}

/// The frame between the fixed [anchor] corner and the dragged [point].
Rect resizeFrame(Offset anchor, Offset point, Size view) {
  final x = point.dx.clamp(0.0, view.width);
  final y = point.dy.clamp(0.0, view.height);
  final left = x < anchor.dx
      ? math.min(x, anchor.dx - minFrameSide)
      : anchor.dx;
  final right = x < anchor.dx
      ? anchor.dx
      : math.max(x, anchor.dx + minFrameSide);
  final top = y < anchor.dy ? math.min(y, anchor.dy - minFrameSide) : anchor.dy;
  final bottom = y < anchor.dy
      ? anchor.dy
      : math.max(y, anchor.dy + minFrameSide);
  return keepInside(Rect.fromLTRB(left, top, right, bottom), view);
}

/// [frame] turned a quarter around its center, for a meter mounted on its
/// side; shrunk if it no longer fits.
Rect rotateFrame(Rect frame, Size view) {
  var width = frame.height;
  var height = frame.width;
  final fit = math.min(1, math.min(view.width / width, view.height / height));
  width *= fit;
  height *= fit;
  return keepInside(
    Rect.fromCenter(center: frame.center, width: width, height: height),
    view,
  );
}

/// [frame] as fractions of [view], to remember it.
FrameRect frameToFraction(Rect frame, Size view) => FrameRect(
  frame.left / view.width,
  frame.top / view.height,
  frame.width / view.width,
  frame.height / view.height,
);

/// A remembered [fraction] back in pixels of [view].
Rect frameFromFraction(FrameRect fraction, Size view) => keepInside(
  Rect.fromLTWH(
    fraction.left * view.width,
    fraction.top * view.height,
    math.max(fraction.width * view.width, minFrameSide),
    math.max(fraction.height * view.height, minFrameSide),
  ),
  view,
);

/// Where a [photo] of this size sits in [view] at [scale] (1 = whole
/// photo in view) with its center moved by [offset] from the view's.
Rect photoRect(
  Size photo,
  Size view, {
  double scale = 1,
  Offset offset = .zero,
}) {
  final fit = math.min(view.width / photo.width, view.height / photo.height);
  return Rect.fromCenter(
    center: view.center(Offset.zero) + offset,
    width: photo.width * fit * scale,
    height: photo.height * fit * scale,
  );
}

/// [offset] kept so the photo's center stays inside [view].
Offset keepPhotoInView(Offset offset, Size view) => Offset(
  offset.dx.clamp(-view.width / 2, view.width / 2),
  offset.dy.clamp(-view.height / 2, view.height / 2),
);

/// The camera [frame] over a photo shown at [shown], as a frame on the
/// photo itself: a view of the photo's own size, so the recognizer crops
/// the same part a camera shot would. `null` when the frame misses the
/// photo.
ViewFrame? frameOnPhoto(Rect frame, Rect shown, Size photo) {
  final part = frame.intersect(shown);
  if (part.width <= 1 || part.height <= 1) return null;
  final sx = photo.width / shown.width;
  final sy = photo.height / shown.height;
  return ViewFrame(
    viewWidth: photo.width,
    viewHeight: photo.height,
    left: (part.left - shown.left) * sx,
    top: (part.top - shown.top) * sy,
    width: part.width * sx,
    height: part.height * sy,
  );
}
