import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/presentation/scan_frame_editing.dart';

void main() {
  const view = Size(400, 800);

  test('the default frame is wide and above the middle', () {
    final frame = scanFrame(view);
    expect(frame.width, closeTo(344, 1e-9));
    expect(frame.height, closeTo(344 / 3, 1e-9));
    expect(frame.center.dy, closeTo(320, 1e-9));
  });

  test('a dragged frame stays inside the view', () {
    const frame = Rect.fromLTWH(28, 300, 344, 115);
    expect(
      moveFrame(frame, const Offset(-100, -400), view),
      const Rect.fromLTWH(0, 0, 344, 115),
    );
    expect(
      moveFrame(frame, const Offset(10, 20), view),
      const Rect.fromLTWH(38, 320, 344, 115),
    );
  });

  test('a corner is grabbed near it and the opposite one stays put', () {
    const frame = Rect.fromLTWH(28, 300, 344, 115);
    expect(anchorFor(frame, const Offset(30, 305)), frame.bottomRight);
    expect(anchorFor(frame, const Offset(370, 410)), frame.topLeft);
    expect(anchorFor(frame, frame.center), isNull);
  });

  test('resizing keeps a minimum size and may flip past the anchor', () {
    const anchor = Offset(100, 100);
    expect(
      resizeFrame(anchor, const Offset(300, 500), view),
      const Rect.fromLTRB(100, 100, 300, 500),
    );
    expect(
      resizeFrame(anchor, const Offset(110, 105), view),
      const Rect.fromLTRB(100, 100, 100 + minFrameSide, 100 + minFrameSide),
    );
    expect(
      resizeFrame(anchor, const Offset(20, 10), view),
      const Rect.fromLTRB(20, 10, 100, 100),
    );
  });

  test('turning swaps the sides around the center and fits the view', () {
    const frame = Rect.fromLTWH(28, 300, 344, 115);
    final turned = rotateFrame(frame, view);
    expect(turned.width, closeTo(115, 1e-9));
    expect(turned.height, closeTo(344, 1e-9));
    expect(turned.center.dx, closeTo(frame.center.dx, 1e-9));
    expect(turned.center.dy, closeTo(frame.center.dy, 1e-9));

    final wide = rotateFrame(
      const Rect.fromLTWH(0, 0, 400, 100),
      const Size(400, 300),
    );
    expect(wide.height, closeTo(300, 1e-9));
    expect(wide.width, closeTo(75, 1e-9));
  });

  test('a remembered frame comes back in another view size', () {
    const frame = Rect.fromLTWH(100, 200, 120, 360);
    final fraction = frameToFraction(frame, view);
    expect(fraction.left, closeTo(0.25, 1e-9));
    expect(fraction.height, closeTo(0.45, 1e-9));
    final back = frameFromFraction(fraction, const Size(800, 1600));
    expect(back, const Rect.fromLTWH(200, 400, 240, 720));
    expect(
      frameFromFraction(const FrameRect(0.9, 0.9, 0.5, 0.5), view),
      const Rect.fromLTWH(200, 400, 200, 400),
    );
  });

  test('a gallery photo fits the view and zooms around its center', () {
    const photo = Size(2000, 1000);
    expect(photoRect(photo, view), const Rect.fromLTWH(0, 300, 400, 200));
    expect(
      photoRect(photo, view, scale: 2, offset: const Offset(10, 0)),
      const Rect.fromLTWH(-190, 200, 800, 400),
    );
    expect(
      keepPhotoInView(const Offset(500, -900), view),
      const Offset(200, -400),
    );
  });

  test('the frame over a gallery photo lands on the photo itself', () {
    const photo = Size(2000, 1000);
    const shown = Rect.fromLTWH(0, 300, 400, 200);
    final frame = frameOnPhoto(
      const Rect.fromLTWH(100, 350, 200, 50),
      shown,
      photo,
    )!;
    final onPhoto = frame.onPicture(photo.width, photo.height);
    expect(onPhoto.left, closeTo(0.25, 1e-9));
    expect(onPhoto.top, closeTo(0.25, 1e-9));
    expect(onPhoto.width, closeTo(0.5, 1e-9));
    expect(onPhoto.height, closeTo(0.25, 1e-9));

    // Hanging over the edge: only the part on the photo.
    final cut = frameOnPhoto(
      const Rect.fromLTWH(300, 250, 200, 100),
      shown,
      photo,
    )!.onPicture(photo.width, photo.height);
    expect(cut.left, closeTo(0.75, 1e-9));
    expect(cut.top, closeTo(0, 1e-9));
    expect(cut.width, closeTo(0.25, 1e-9));
    expect(cut.height, closeTo(0.25, 1e-9));

    expect(
      frameOnPhoto(const Rect.fromLTWH(0, 0, 100, 100), shown, photo),
      isNull,
    );
  });
}
