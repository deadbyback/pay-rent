import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show Rect, Size;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart';
import 'package:pay_rent/features/ocr/data/preview_prep.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:pay_rent/features/ocr/domain/text_orientation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

part 'meter_text_recognizer.g.dart';

/// Finds text in a meter photo, on the device (FR-11).
abstract interface class MeterTextRecognizer {
  /// Text in [photoPath], in one result per prepared version of the
  /// picture. With [frame], only the part of the photo inside the camera
  /// frame is read.
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame});

  /// Text inside [frame] on a live camera [preview], read as is and in
  /// grayscale, turned by [turn] degrees (0 or 180): quick enough to show
  /// what the camera sees before the shot.
  Future<List<OcrResult>> readPreview(
    PreviewFrame preview,
    ViewFrame frame, {
    int turn = 0,
  });
}

/// A recognizer that can prepare a picture several ways (see
/// [PrepVariant]) and read each.
abstract interface class VariantTextRecognizer {
  /// Text in [photoPath] (inside [frame], if given), one result per
  /// prepared picture, each tagged with its variant's name.
  Future<List<OcrResult>> readVariants(
    String photoPath, {
    ViewFrame? frame,
    List<PrepVariant> variants,
  });

  /// Text inside [frame] of [photoPath], the crop first turned by
  /// [degrees] clockwise (see `deskewOf`) to level slanted or sideways
  /// digits.
  Future<List<OcrResult>> readDeskewed(
    String photoPath, {
    required ViewFrame frame,
    required double degrees,
  });
}

/// The preparations a photo is read with when the app's own gave no
/// value sure enough to fill in: the register at two other sizes, and
/// light on dark. On a bench of 200 framed photos of flat water meters
/// they found the whole part of the reading in a third of the photos
/// instead of a fifth, and filled in more values, none wrong.
const List<PrepVariant> fallbackVariants = [
  PrepVariant.crop120,
  PrepVariant.crop320,
  PrepVariant.inverted,
];

extension ThoroughRead on MeterTextRecognizer {
  /// Reads the photo at [path] in the frame, for a shot or a gallery
  /// photo (not the live preview: it is too slow for that).
  ///
  /// When the app's own preparation gives no value [expectation] is sure
  /// of, it looks again at what that read tells about the meter's
  /// position, and all the versions are returned together:
  ///
  /// - digits that run slanted or sideways in the frame (the recognizer
  ///   reports which way each line runs): the crop is leveled by that
  ///   angle and read again (unless the whole part is read surely, which
  ///   turning can't improve);
  /// - no number in the frame at all: the frame turned a quarter, as a
  ///   meter mounted on its side needs it and the default frame is wide;
  /// - with a previous reading to check against, the [fallbackVariants]:
  ///   without one, the extra versions filled in wrong values as often as
  ///   right ones on the bench.
  Future<List<OcrResult>> readThoroughly(
    String path, {
    required ReadingExpectation expectation,
    ViewFrame? frame,
  }) async {
    var results = await read(path, frame: frame);
    if (frame == null) return results;
    ReadingCandidate? best() =>
        pickReadingCandidates(results, expectation, limit: 3).firstOrNull;
    bool sure() => best()?.isConfident ?? false;
    // The whole part read surely: the meter sits right, and only the red
    // drums, which turning doesn't help, are left.
    bool settled() => best()?.isWholeConfident ?? false;
    if (sure()) return results;
    final self = this;
    final variant = self is VariantTextRecognizer
        ? self as VariantTextRecognizer
        : null;
    final degrees = deskewOf(textAngle(results));
    if (variant != null && degrees != null && !settled()) {
      results = [
        ...results,
        ...await variant.readDeskewed(path, frame: frame, degrees: degrees),
      ];
      if (sure()) return results;
    }
    if (!results.any((r) => r.hasNumber) && !settled()) {
      results = [...results, ...await read(path, frame: frame.turned)];
      if (sure()) return results;
    }
    if (variant == null || expectation.previous == null) return results;
    return [
      ...results,
      ...await variant.readVariants(
        path,
        frame: frame,
        variants: fallbackVariants,
      ),
    ];
  }
}

/// Google ML Kit text recognition (Latin script, bundled model: works
/// offline).
class MlKitMeterTextRecognizer
    implements MeterTextRecognizer, VariantTextRecognizer {
  new(this._work, {this.onError});

  final Future<Directory> Function() _work;

  /// Told about every failure before it is thrown on, so a recognizer that
  /// fails on a phone is noticed instead of showing "searching" forever.
  final FutureOr<void> Function(Object error, StackTrace stack, String where)?
  onError;
  TextRecognizer? _recognizer;

  Future<T> _reported<T>(String where, Future<T> Function() body) async {
    try {
      return await body();
    } on Object catch (error, stack) {
      unawaited(Future.sync(() => onError?.call(error, stack, where)));
      rethrow;
    }
  }

  @override
  Future<List<OcrResult>> read(String photoPath, {ViewFrame? frame}) =>
      readVariants(photoPath, frame: frame);

  /// Like [read], with each of [variants] of the picture's preparation
  /// (each result carries its variant's name). The bench compares them;
  /// without [PrepVariant.base] among them, no closer look follows.
  @override
  Future<List<OcrResult>> readVariants(
    String photoPath, {
    ViewFrame? frame,
    List<PrepVariant> variants = const [PrepVariant.base],
  }) => _reported(
    'photo',
    () => _readVariants(photoPath, frame: frame, variants: variants),
  );

  @override
  Future<List<OcrResult>> readDeskewed(
    String photoPath, {
    required ViewFrame frame,
    required double degrees,
  }) => _reported(
    'photo',
    () => _readVariants(photoPath, frame: frame, deskew: degrees),
  );

  Future<List<OcrResult>> _readVariants(
    String photoPath, {
    ViewFrame? frame,
    double deskew = 0,
    List<PrepVariant> variants = const [PrepVariant.base],
  }) async {
    final dir = Directory(
      p.join(
        (await _work()).path,
        'ocr-${DateTime.now().microsecondsSinceEpoch}',
      ),
    );
    try {
      final recognizer = _recognizer ??= TextRecognizer();
      Future<List<OcrResult>> look({bool closer = false}) async {
        final images = await prepareForOcr(
          photoPath,
          outDir: dir.path,
          frame: frame,
          closer: closer,
          deskew: deskew,
          variants: variants,
        );
        return [
          for (final image in images)
            await _withRedness(
              _convert(
                await recognizer.processImage(
                  InputImage.fromFilePath(image.path),
                ),
                width: image.width,
                height: image.height,
                variant: image.variant == PrepVariant.base.name
                    ? ''
                    : image.variant,
                turn: image.turn,
              ),
              (boxes) => measureRedness(image.colorPath, boxes),
            ),
        ];
      }

      final results = await look();
      // Nothing like a reading inside the frame: look closer, as the
      // register may be too small in the photo for its digits to read.
      if (frame != null &&
          deskew == 0 &&
          variants.contains(PrepVariant.base) &&
          !results.any((r) => r.hasNumber)) {
        return [...results, ...await look(closer: true)];
      }
      return results;
    } finally {
      if (dir.existsSync()) await dir.delete(recursive: true);
    }
  }

  @override
  Future<List<OcrResult>> readPreview(
    PreviewFrame preview,
    ViewFrame frame, {
    int turn = 0,
  }) => _reported('preview', () => _readPreview(preview, frame, turn: turn));

  Future<List<OcrResult>> _readPreview(
    PreviewFrame preview,
    ViewFrame frame, {
    int turn = 0,
  }) async {
    final area = frame
        .onPicture(
          preview.uprightWidth.toDouble(),
          preview.uprightHeight.toDouble(),
        )
        .inflate(0.08);
    final images = await preparePreview(preview, area, turn: turn);
    final recognizer = _recognizer ??= TextRecognizer();
    return [
      for (final image in images)
        await _withRedness(
          _convert(
            await recognizer.processImage(
              InputImage.fromBytes(
                bytes: image.nv21,
                metadata: InputImageMetadata(
                  size: Size(image.width.toDouble(), image.height.toDouble()),
                  rotation: InputImageRotation.rotation0deg,
                  format: InputImageFormat.nv21,
                  bytesPerRow: image.width,
                ),
              ),
            ),
            width: image.width,
            height: image.height,
          ),
          (boxes) async => [for (final b in boxes) rednessOf(image.color, b)],
        ),
    ];
  }

  static OcrBox _box(Rect r) => OcrBox(r.left, r.top, r.width, r.height);

  static OcrResult _convert(
    RecognizedText text, {
    required int width,
    required int height,
    String variant = '',
    int turn = 0,
  }) => OcrResult(
    width: width.toDouble(),
    height: height.toDouble(),
    variant: variant,
    turn: turn,
    lines: [
      for (final block in text.blocks)
        for (final line in block.lines)
          OcrLine(
            line.text,
            _box(line.boundingBox),
            angle: _angle(line.cornerPoints),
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

  /// Which way a line with these [corners] runs (clockwise from the
  /// top-left to the top-right one), in degrees: 0 for level text, 180
  /// upside down. `null` without corners.
  static double? _angle(List<math.Point<int>> corners) {
    if (corners.length < 2) return null;
    final (a, b) = (corners[0], corners[1]);
    if (a == b) return null;
    return math.atan2(b.y - a.y, b.x - a.x) * 180 / math.pi;
  }

  /// Measures how red each character is on the color picture.
  static Future<OcrResult> _withRedness(
    OcrResult result,
    Future<List<double>> Function(List<OcrBox> boxes) measure,
  ) async {
    final symbols = [
      for (final line in result.lines)
        for (final e in line.elements) ...e.symbols,
    ];
    if (symbols.isEmpty) return result;
    final redness = await measure([for (final s in symbols) s.box]);
    var i = 0;
    return OcrResult(
      width: result.width,
      height: result.height,
      variant: result.variant,
      turn: result.turn,
      lines: [
        for (final line in result.lines)
          OcrLine(
            line.text,
            line.box,
            angle: line.angle,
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
    onError: reportRecognitionFailure,
  );
  ref.onDispose(recognizer.close);
  return recognizer;
}

/// Where recognition failures went already: one report of each kind per
/// run is enough to see what is wrong.
final _reportedFailures = <String>{};

/// Sends a recognition failure to Sentry (when reporting runs), once per
/// place and error type per run. Never the photo, only the error.
Future<void> reportRecognitionFailure(
  Object error,
  StackTrace stack,
  String where,
) async {
  if (!Sentry.isEnabled) return;
  if (!_reportedFailures.add('$where/${error.runtimeType}')) return;
  await Sentry.captureException(
    error,
    stackTrace: stack,
    withScope: (scope) async {
      await scope.setTag('ocr_where', where);
      scope.fingerprint = ['ocr-failure', where, '${error.runtimeType}'];
    },
  );
}
