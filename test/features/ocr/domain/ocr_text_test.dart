import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';

void main() {
  test('recognizer output survives a JSON round trip', () {
    const result = OcrResult(
      width: 1000,
      height: 300,
      lines: [
        OcrLine(
          '01124465',
          OcrBox(250, 110, 450, 80),
          elements: [
            OcrElement(
              '01',
              OcrBox(250, 110, 100, 80),
              symbols: [
                OcrSymbol('0', OcrBox(250, 110, 50, 80), redness: 0.01),
                OcrSymbol('1', OcrBox(300, 110, 50, 80)),
              ],
            ),
          ],
        ),
      ],
    );
    final json =
        jsonDecode(jsonEncode(result.toJson())) as Map<String, Object?>;
    final back = OcrResult.fromJson(json);
    expect(back.width, 1000);
    final element = back.lines.single.elements.single;
    expect(element.text, '01');
    expect(element.symbols.first.redness, 0.01);
    expect(element.symbols.last.redness, isNull);
    expect(element.symbols.last.box.left, 300);
    expect(jsonEncode(back.toJson()), jsonEncode(result.toJson()));
  });
}
