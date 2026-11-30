// Measures how well meter readings are recognized on real photos, with the
// real ML Kit on a device or emulator (stage 2 accuracy check).
//
// The photos stay off the repository. Push them to the app's files folder
// and run:
//
// ```text
// adb shell mkdir -p /sdcard/Android/data/app.payrent/files/ocr-eval
// adb push photos/. /sdcard/Android/data/app.payrent/files/ocr-eval/
// flutter test integration_test/ocr_eval_test.dart -d <device>
// adb pull /sdcard/Android/data/app.payrent/files/ocr-eval/out
// ```
//
// A photo's name starts with the meter type (water, gas, electricity) and
// holds the true value, e.g. `water-gross-01124.465-a.png`. An optional
// `<name>.frame` file next to it holds `left,top,width,height` (fractions
// of the photo) to read it as if aimed with the camera frame. Without it
// the whole photo is read, as a gallery photo is.
//
// The recognizer output of each photo is saved as JSON in `out/`, to
// replay in unit tests while tuning the candidate picker.
import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/ocr/data/meter_text_recognizer.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('recognizes the readings on the sample photos', (tester) async {
    final files = await getExternalStorageDirectory();
    final dir = Directory(p.join(files!.path, 'ocr-eval'));
    final photos =
        (dir.existsSync() ? dir.listSync() : const <FileSystemEntity>[])
            .whereType<File>()
            .where(
              (f) => const {
                '.jpg',
                '.jpeg',
                '.png',
              }.contains(p.extension(f.path).toLowerCase()),
            )
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    if (photos.isEmpty) {
      // The report goes to the test output, read from the terminal.
      // ignore: avoid_print
      print('OCR-EVAL no photos in ${dir.path}');
      return;
    }
    final out = Directory(p.join(dir.path, 'out'))..createSync();
    final work = Directory(p.join((await getTemporaryDirectory()).path, 'ev'));
    final recognizer = MlKitMeterTextRecognizer(() async => work);
    var right = 0;
    var confidentRight = 0;
    var confidentWrong = 0;
    final report = StringBuffer();
    for (final photo in photos) {
      final name = p.basenameWithoutExtension(photo.path);
      final truth = RegExp(r'\d+[.,]\d+|\d{4,}').firstMatch(name)?.group(0);
      final type = name.startsWith('gas')
          ? MeterType.gas
          : name.startsWith('elec')
          ? MeterType.electricity
          : MeterType.coldWater;
      final frame = _frameFor(photo);
      final watch = Stopwatch()..start();
      final results = await recognizer.read(photo.path, frame: frame);
      final ms = watch.elapsedMilliseconds;
      File(p.join(out.path, '$name.json')).writeAsStringSync(
        jsonEncode({
          'name': name,
          'truth': truth,
          'type': type.dbName,
          'framed': frame != null,
          'results': [for (final r in results) r.toJson()],
        }),
      );
      final candidates = pickReadingCandidates(
        results,
        ReadingExpectation(
          digits: type.digits,
          fractionDigits: type.fractionDigits,
        ),
        limit: 3,
      );
      final expected = truth == null
          ? null
          : Decimal.parse(truth.replaceAll(',', '.'));
      final best = candidates.firstOrNull;
      final ok = best != null && best.value == expected;
      if (ok) right++;
      if (best != null && best.isConfident) {
        ok ? confidentRight++ : confidentWrong++;
      }
      final lines = {
        for (final r in results)
          for (final l in r.lines) l.text,
      };
      report
        ..writeln(
          'OCR-EVAL ${ok ? 'OK ' : 'BAD'} $name: truth $expected, '
          'got ${best?.value} '
          '${best == null
              ? ''
              : best.isConfident
              ? '(confident)'
              : '(chip)'}'
          ' in $ms ms',
        )
        ..writeln(
          'OCR-EVAL     candidates: '
          '${candidates.map((c) => '${c.value} "${c.text}" '
              '${c.score.toStringAsFixed(1)}').join(' | ')}',
        )
        ..writeln('OCR-EVAL     lines: ${lines.take(30).join(' / ')}');
    }
    report.writeln(
      'OCR-EVAL total: $right of ${photos.length} right first; '
      'filled without asking: $confidentRight right, $confidentWrong wrong',
    );
    File(p.join(out.path, 'report.txt')).writeAsStringSync('$report');
    // The report goes to the test output, read from the terminal.
    // ignore: avoid_print
    print(report);
    await recognizer.close();
  });
}

/// The camera frame to read [photo] with, from `<photo>.frame`, as if the
/// preview showed the photo exactly.
ViewFrame? _frameFor(File photo) {
  final sidecar = File('${p.withoutExtension(photo.path)}.frame');
  if (!sidecar.existsSync()) return null;
  final parts = sidecar
      .readAsStringSync()
      .trim()
      .split(',')
      .map(double.parse)
      .toList();
  final decoded = img.decodeImage(photo.readAsBytesSync());
  if (decoded == null || parts.length != 4) return null;
  final picture = img.bakeOrientation(decoded);
  final w = picture.width.toDouble();
  final h = picture.height.toDouble();
  return ViewFrame(
    viewWidth: w,
    viewHeight: h,
    left: parts[0] * w,
    top: parts[1] * h,
    width: parts[2] * w,
    height: parts[3] * h,
  );
}
