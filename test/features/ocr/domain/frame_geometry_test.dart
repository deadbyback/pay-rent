import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';

void main() {
  test('maps a frame over a cover-fit preview onto the photo', () {
    // A 3000 × 4000 photo in a 400 × 800 view: scaled by 0.2, the photo's
    // sides are cut off (2000 × 4000 of it shows).
    final rect = frameOnPicture(
      pictureWidth: 3000,
      pictureHeight: 4000,
      viewWidth: 400,
      viewHeight: 800,
      frameLeft: 100,
      frameTop: 200,
      frameWidth: 200,
      frameHeight: 100,
    );
    expect(rect.left, closeTo((500 + 500) / 3000, 1e-9));
    expect(rect.top, closeTo(1000 / 4000, 1e-9));
    expect(rect.width, closeTo(1000 / 3000, 1e-9));
    expect(rect.height, closeTo(500 / 4000, 1e-9));
  });

  test('a view with the photo’s aspect maps one to one', () {
    const frame = ViewFrame(
      viewWidth: 300,
      viewHeight: 400,
      left: 30,
      top: 100,
      width: 240,
      height: 80,
    );
    final rect = frame.onPicture(3000, 4000);
    expect(rect.left, closeTo(0.1, 1e-9));
    expect(rect.top, closeTo(0.25, 1e-9));
    expect(rect.width, closeTo(0.8, 1e-9));
    expect(rect.height, closeTo(0.2, 1e-9));
  });

  test('inflating keeps the frame inside the picture', () {
    final rect = const FrameRect(0.05, 0.4, 0.9, 0.2).inflate(0.1);
    expect(rect.left, 0);
    expect(rect.top, closeTo(0.38, 1e-9));
    expect(rect.left + rect.width, 1);
    expect(rect.top + rect.height, closeTo(0.62, 1e-9));
  });
}
