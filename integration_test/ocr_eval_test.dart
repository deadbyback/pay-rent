// Measures how well meter readings are recognized on real photos, with the
// real ML Kit on a device or emulator (stage 2 accuracy check).
//
// The photos stay off the repository. The app reads them from its external
// files folder; the folder must be created by the app itself, so run the
// test once first (it reports no photos), then push and run again:
//
// ```text
// flutter test integration_test/ocr_eval_test.dart -d <device> --no-uninstall
// adb shell mkdir -p /sdcard/Android/data/app.payrent/files/ocr-eval
// adb push photos/. /sdcard/Android/data/app.payrent/files/ocr-eval/
// adb shell chmod -R 777 /sdcard/Android/data/app.payrent/files/ocr-eval
// flutter test integration_test/ocr_eval_test.dart -d <device> --no-uninstall
// adb exec-out run-as app.payrent tar -cf - app_flutter/ocr-eval-out > out.tar
// ```
//
// On Windows, put `flutter\bin` and the SDK's `platform-tools` on PATH,
// and run the last command through `cmd /c "..."`: PowerShell 5.1's `>`
// re-encodes binary output and breaks the tar.
//
// A photo's name starts with the meter type (water, gas, electricity) and
// holds the true value, e.g. `water-gross-01124.465-a.png`. An optional
// `<name>.frame` file next to it holds `left,top,width,height` (fractions
// of the photo) to read it as if aimed with the camera frame. Without it
// the whole photo is read, as a gallery photo is.
//
// A `-intN-` tag in the name, e.g. `water-dryad-01303-int5-test1.png`, says
// the meter shows N whole digits and no fraction drums (a cropped register
// from a public dataset), so the reading is expected without a fraction.
//
// Each photo is judged twice: as a first reading (no history) and with a
// previous reading a usual month earlier, as the app always has one.
//
// `--dart-define=OCR_EVAL_ONLY=-tm-,gross` reads only the photos whose
// names hold one of the comma-separated parts, for a quicker look at one
// subset.
//
// `--dart-define=OCR_EVAL_VARIANTS=crop120,local,green` also prepares each
// picture those ways (see `PrepVariant`: crop80, crop120, crop200, crop320,
// gray, local, sharp, green, padded, inverted) and reports, per variant,
// how it reads alone and together with the app's own preparation, so one
// run compares them. `all` takes every variant. The variants' output is
// saved next to the app's in the JSON (`variantResults`).
//
// The recognizer output of each photo is saved as JSON in the app's
// documents folder (`app_flutter/ocr-eval-out`), to replay in unit tests
// while tuning the candidate picker.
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
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart'
    show PrepVariant;
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

/// Parts of photo names to read; empty reads every photo.
const _only = String.fromEnvironment('OCR_EVAL_ONLY');

/// Preparations to compare with the app's own; empty compares none.
const _variantNames = String.fromEnvironment('OCR_EVAL_VARIANTS');

List<PrepVariant> get _variants => [
  for (final v in PrepVariant.values)
    if (v != PrepVariant.base &&
        (_variantNames == 'all' || _variantNames.split(',').contains(v.name)))
      v,
];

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
            .where(
              (f) =>
                  _only.isEmpty ||
                  _only.split(',').any(p.basename(f.path).contains),
            )
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    if (photos.isEmpty) {
      // The report goes to the test output, read from the terminal.
      // ignore: avoid_print
      print('OCR-EVAL no photos in ${dir.path}');
      return;
    }
    final out = Directory(
      p.join((await getApplicationDocumentsDirectory()).path, 'ocr-eval-out'),
    )..createSync(recursive: true);
    final work = Directory(p.join((await getTemporaryDirectory()).path, 'ev'));
    final recognizer = MlKitMeterTextRecognizer(() async => work);
    // Per mode: photos, right first, filled right, filled wrong, whole
    // part right first.
    final totals = {
      'fresh': [0, 0, 0, 0, 0],
      'history': [0, 0, 0, 0, 0],
    };
    // Per "mode variant how": photos, right first, filled right, filled
    // wrong.
    final variantTotals = <String, List<int>>{};
    final report = StringBuffer();
    for (final photo in photos) {
      final name = p.basenameWithoutExtension(photo.path);
      final truth = RegExp(r'\d+[.,]\d+|\d{4,}').firstMatch(name)?.group(0);
      final type = name.startsWith('gas')
          ? MeterType.gas
          : name.startsWith('elec')
          ? MeterType.electricity
          : MeterType.coldWater;
      final wholeOnly = RegExp(r'-int(\d)(?:-|$)').firstMatch(name);
      final digits = wholeOnly == null
          ? type.digits
          : int.parse(wholeOnly.group(1)!);
      final fractionDigits = wholeOnly == null ? type.fractionDigits : 0;
      // Electricity displays often show a digit more than the type's 5,
      // as the reading form allows.
      final maxDigits = wholeOnly == null && type == MeterType.electricity
          ? digits + 1
          : digits;
      final frame = _frameFor(photo);
      final watch = Stopwatch()..start();
      final all = await recognizer.readVariants(
        photo.path,
        frame: frame,
        variants: [PrepVariant.base, ..._variants],
      );
      final results = [
        for (final r in all)
          if (r.variant.isEmpty) r,
      ];
      final ms = watch.elapsedMilliseconds;
      File(p.join(out.path, '$name.json')).writeAsStringSync(
        jsonEncode({
          'name': name,
          'truth': truth,
          'type': type.dbName,
          'framed': frame != null,
          'results': [for (final r in results) r.toJson()],
          if (_variants.isNotEmpty)
            'variantResults': [
              for (final r in all)
                if (r.variant.isNotEmpty) r.toJson(),
            ],
        }),
      );
      final expected = truth == null
          ? null
          : Decimal.parse(truth.replaceAll(',', '.'));
      // A usual month: about 3 m³ of water or 30 m³ of gas.
      final month = Decimal.fromInt(type == MeterType.gas ? 30 : 3);
      for (final (mode, expectation) in [
        (
          'fresh',
          ReadingExpectation(
            digits: digits,
            fractionDigits: fractionDigits,
            maxDigits: maxDigits,
          ),
        ),
        if (expected != null)
          (
            'history',
            ReadingExpectation(
              digits: digits,
              fractionDigits: fractionDigits,
              maxDigits: maxDigits,
              previous: expected - month * Decimal.parse('0.9'),
              expectedUsage: month,
            ),
          ),
      ]) {
        final candidates = pickReadingCandidates(
          results,
          expectation,
          limit: 3,
        );
        final best = candidates.firstOrNull;
        final ok = best != null && best.value == expected;
        for (final variant in _variants) {
          final own = [
            for (final r in all)
              if (r.variant == variant.name) r,
          ];
          if (own.isEmpty) continue;
          for (final (how, used) in [
            ('alone', own),
            ('with base', [...results, ...own]),
          ]) {
            final top = pickReadingCandidates(
              used,
              expectation,
              limit: 3,
            ).firstOrNull;
            final t = variantTotals.putIfAbsent(
              '$mode ${variant.name} $how',
              () => [0, 0, 0, 0],
            );
            t[0]++;
            final right = top != null && top.value == expected;
            if (right) t[1]++;
            if (top != null && top.isConfident) right ? t[2]++ : t[3]++;
          }
        }
        final tally = totals[mode]!;
        tally[0]++;
        if (ok) tally[1]++;
        if (best != null &&
            expected != null &&
            best.value.truncate() == expected.truncate()) {
          tally[4]++;
        }
        if (best != null && best.isConfident) ok ? tally[2]++ : tally[3]++;
        final how = best == null
            ? ''
            : best.isConfident
            ? '(filled)'
            : best.isWholeConfident
            ? '(whole filled)'
            : '(chip)';
        report
          ..writeln(
            'OCR-EVAL ${ok ? 'OK ' : 'BAD'} $mode $name: truth $expected, '
            'got ${best?.value} $how in $ms ms',
          )
          ..writeln(
            'OCR-EVAL     candidates: '
            '${candidates.map((c) => '${c.value} "${c.text}" '
                '${c.score.toStringAsFixed(1)}').join(' | ')}',
          );
      }
      final lines = {
        for (final r in results)
          for (final l in r.lines) l.text,
      };
      report.writeln('OCR-EVAL     lines: ${lines.take(30).join(' / ')}');
    }
    for (final MapEntry(key: mode, value: t) in totals.entries) {
      report.writeln(
        'OCR-EVAL total $mode: ${t[1]} of ${t[0]} right first; '
        'filled without asking: ${t[2]} right, ${t[3]} wrong; '
        'whole part right first: ${t[4]}',
      );
    }
    for (final MapEntry(key: how, value: t) in variantTotals.entries) {
      report.writeln(
        'OCR-EVAL variant $how: ${t[1]} of ${t[0]} right first; '
        'filled without asking: ${t[2]} right, ${t[3]} wrong',
      );
    }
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
