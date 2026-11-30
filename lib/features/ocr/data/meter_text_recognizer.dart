import 'dart:io';
import 'dart:ui' show Rect;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'meter_text_recognizer.g.dart';

/// Finds text in a meter photo, on the device (FR-11).
abstract interface class MeterTextRecognizer {
  /// Text in [photoPath], in one result per prepared version of the
  /// picture. With [frame], only the part of the photo inside the camera
  /// frame is read.
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame});
}

/// Google ML Kit text recognition (Latin script, bundled model: works
/// offline).
class MlKitMeterTextRecognizer implements MeterTextRecognizer {
  new(this._work);

  final Future<Directory> Function() _work;
  TextRecognizer? _recognizer;

  @override
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame}) async {
    final dir = Directory(
      p.join(
        (await _work()).path,
        'ocr-${DateTime.now().microsecondsSinceEpoch}',
      ),
    );
    try {
      final images = await prepareForOcr(
        photoPath,
        outDir: dir.path,
        frame: frame,
      );
      final recognizer = _recognizer ??= TextRecognizer();
      return [
        for (final image in images)
          await _withRedness(
            _convert(
              await recognizer.processImage(
                InputImage.fromFilePath(image.path),
              ),
              image,
            ),
            image.colorPath,
          ),
      ];
    } finally {
      if (dir.existsSync()) await dir.delete(recursive: true);
    }
  }

  static OcrBox _box(Rect r) => OcrBox(r.left, r.top, r.width, r.height);

  static OcrResult _convert(RecognizedText text, OcrImage image) => OcrResult(
    width: image.width.toDouble(),
    height: image.height.toDouble(),
    lines: [
      for (final block in text.blocks)
        for (final line in block.lines)
          OcrLine(
            line.text,
            _box(line.boundingBox),
            elements: [
              for (final e in line.elements)
                OcrElement(
                  e.text,
                  _box(e.boundingBox),
                  symbols: [
                    for (final s in e.symbols)
                      OcrSymbol(s.text, _box(s.boundingBox)),
                  ],
                ),
            ],
          ),
    ],
  );

  /// Measures how red each character is on the color picture.
  static Future<OcrResult> _withRedness(
    OcrResult result,
    String colorPath,
  ) async {
    final symbols = [
      for (final line in result.lines)
        for (final e in line.elements) ...e.symbols,
    ];
    if (symbols.isEmpty) return result;
    final redness = await measureRedness(colorPath, [
      for (final s in symbols) s.box,
    ]);
    var i = 0;
    return OcrResult(
      width: result.width,
      height: result.height,
      lines: [
        for (final line in result.lines)
          OcrLine(
            line.text,
            line.box,
            elements: [
              for (final e in line.elements)
                OcrElement(
                  e.text,
                  e.box,
                  symbols: [
                    for (final s in e.symbols) s.withRedness(redness[i++]),
                  ],
                ),
            ],
          ),
      ],
    );
  }

  Future<void> close() async => await _recognizer?.close();
}

@Riverpod(keepAlive: true)
MeterTextRecognizer meterTextRecognizer(Ref ref) {
  final recognizer = MlKitMeterTextRecognizer(
    () async => Directory(p.join((await getTemporaryDirectory()).path, 'ocr')),
  );
  ref.onDispose(recognizer.close);
  return recognizer;
}
