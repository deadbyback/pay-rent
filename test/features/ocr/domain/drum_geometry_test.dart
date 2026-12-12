import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/ocr/domain/drum_geometry.dart';

void main() {
  const whole = [0.0, 0.0, 1.0, 0.0, 1.0, 1.0, 0.0, 1.0];

  test('corners are given in pixels of the crop', () {
    final corners = cornersInCrop(
      [0.1, 0.2, 0.9, 0.2, 0.9, 0.8, 0.1, 0.8],
      width: 400,
      height: 100,
    );
    expect(corners[0], (x: 40.0, y: 20.0));
    expect(corners[2], (x: 360.0, y: 80.0));
  });

  group('stripCorners', () {
    test('keeps a window as wide as a drum row should be', () {
      // 8 drums of 2.3:1 are 18.4 tall for every 8 × 2.3 wide.
      final corners = cornersInCrop(whole, width: 184, height: 80);
      final grown = stripCorners(corners);
      expect(grown[0].y, closeTo(0, 1e-9));
      expect(grown[3].y, closeTo(80, 1e-9));
    });

    test('grows a window cut too flat, along the drums height', () {
      final corners = cornersInCrop(whole, width: 400, height: 40);
      final grown = stripCorners(corners);
      // 2.3 × 400 / 8 = 115 tall wanted for the 40 there: grown by 37.5
      // on each side.
      expect(grown[0].y, closeTo(-37.5, 1e-9));
      expect(grown[3].y, closeTo(77.5, 1e-9));
      expect(grown[0].x, closeTo(0, 1e-9));
    });

    test('a window already taller is left as it is', () {
      final corners = cornersInCrop(whole, width: 100, height: 300);
      expect(stripCorners(corners), corners);
    });
  });

  test('the strips corners come from the windows corners', () {
    final corners = cornersInCrop(
      [0.1, 0.2, 0.9, 0.2, 0.9, 0.8, 0.1, 0.8],
      width: 100,
      height: 100,
    );
    final topLeft = stripSource(corners, 0, 0);
    final bottomRight = stripSource(corners, stripWidth - 1, stripHeight - 1);
    expect(topLeft.x, closeTo(10, 0.5));
    expect(topLeft.y, closeTo(20, 0.5));
    expect(bottomRight.x, closeTo(90, 0.5));
    expect(bottomRight.y, closeTo(80, 0.5));
  });
}
