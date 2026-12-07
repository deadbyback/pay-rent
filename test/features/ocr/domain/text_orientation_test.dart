import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/text_orientation.dart';

OcrResult _read(List<(String, double?)> lines, {int turn = 0}) => OcrResult(
  width: 1000,
  height: 300,
  turn: turn,
  lines: [
    for (final (text, angle) in lines)
      OcrLine(text, const OcrBox(0, 0, 100, 20), angle: angle),
  ],
);

void main() {
  group('textAngle', () {
    test('is the way the lines with digits run', () {
      expect(
        textAngle([
          _read([('01124465', 20), ('m3', 20)]),
        ]),
        closeTo(20, 0.001),
      );
    });

    test('counts a picture turned upside down from the crop', () {
      // Upright in the picture turned 180°: upside down in the crop.
      expect(
        textAngle([
          _read([('01124465', 0)], turn: 180),
        ]),
        closeTo(-180, 0.001),
      );
      // Slanted 170° (a meter upside down and leaning) in the crop.
      expect(
        textAngle([
          _read([('01124465', -10)], turn: 180),
        ]),
        closeTo(170, 0.001),
      );
    });

    test('goes by the picture with most digits', () {
      final angle = textAngle([
        _read([('1124', 95)]),
        _read([('01124465', 10), ('2009010900', 12)]),
      ]);
      expect(angle, closeTo(11, 1));
    });

    test('is null without lines with digits or angles', () {
      expect(textAngle(const []), isNull);
      expect(
        textAngle([
          _read([('m3', 30), ('12', 30), ('01124465', null)]),
        ]),
        isNull,
      );
    });

    test('is null when the lines disagree', () {
      expect(
        textAngle([
          _read([('01124465', 0), ('01124465', 90), ('01124465', 180)]),
        ]),
        isNull,
      );
    });
  });

  group('deskewOf', () {
    test('turns slanted and sideways digits level', () {
      expect(deskewOf(30), -30);
      expect(deskewOf(-20), 20);
      expect(deskewOf(90), -90);
      expect(deskewOf(170), -170);
    });

    test('leaves level and upside down digits to the plain read', () {
      expect(deskewOf(null), isNull);
      expect(deskewOf(0), isNull);
      expect(deskewOf(5), isNull);
      expect(deskewOf(-7), isNull);
      expect(deskewOf(180), isNull);
      expect(deskewOf(-176), isNull);
    });
  });

  group('ViewFrame.turned', () {
    const frame = ViewFrame(
      viewWidth: 400,
      viewHeight: 800,
      left: 28,
      top: 270,
      width: 344,
      height: 115,
    );

    test('turns a quarter around the center', () {
      final t = frame.turned;
      expect(t.width, 115);
      expect(t.height, 344);
      expect(t.left + t.width / 2, closeTo(200, 0.001));
      expect(t.top + t.height / 2, closeTo(327.5, 0.001));
    });

    test('is shrunk and kept inside a view it does not fit', () {
      const wide = ViewFrame(
        viewWidth: 400,
        viewHeight: 300,
        left: 0,
        top: 100,
        width: 400,
        height: 100,
      );
      final t = wide.turned;
      expect(t.height, 300);
      expect(t.width, 75);
      expect(t.top, 0);
      expect(t.left, greaterThanOrEqualTo(0));
      expect(t.left + t.width, lessThanOrEqualTo(400));
    });
  });

  group('recorded output', () {
    test('keeps a line angle and a turn in JSON', () {
      final result = _read([('01124465', 12.34)], turn: 180);
      final back = OcrResult.fromJson(result.toJson());
      expect(back.turn, 180);
      expect(back.lines.single.angle, 12.3);
      // Older recordings have neither.
      final old = OcrResult.fromJson({
        'w': 10,
        'h': 10,
        'l': [
          {
            't': '12',
            'b': [0, 0, 1, 1],
          },
        ],
      });
      expect(old.turn, 0);
      expect(old.lines.single.angle, isNull);
    });
  });
}
