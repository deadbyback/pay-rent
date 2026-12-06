// Replays recorded ML Kit output through the candidate picker and prints
// the bench statistics per subset, without a device.
//
// The recordings come from integration_test/ocr_eval_test.dart (the JSON
// files it writes to app_flutter/ocr-eval-out). They hold text read from
// third-party photos, so they stay off the repository: extract the bench's
// out.tar under build/ and point this script at the folder.
//
// ```text
// dart run tool/ocr_replay.dart build/ocr-eval/run-all/out/app_flutter/ocr-eval-out
// ```
//
// With `--log <file>` each photo's result and candidates are written
// there too.
import 'dart:convert';
import 'dart:io';

import 'package:decimal/decimal.dart';
import 'package:pay_rent/features/ocr/domain/ocr_text.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';

/// Names of the variants the app reads when its own preparation falls
/// short (`fallbackVariants` in meter_text_recognizer.dart, which needs
/// Flutter and so can't be imported here).
const fallbackNames = {'crop120', 'crop320', 'inverted'};

void main(List<String> args) {
  final logAt = args.indexOf('--log');
  final logPath = logAt >= 0 ? args[logAt + 1] : null;
  final rest = [
    for (final (i, a) in args.indexed)
      if (logAt < 0 || (i != logAt && i != logAt + 1)) a,
  ];
  final dir = Directory(
    rest.firstOrNull ?? 'build/ocr-eval/run-all/out/app_flutter/ocr-eval-out',
  );
  if (!dir.existsSync()) {
    stderr.writeln('No recordings in ${dir.path}');
    exitCode = 2;
    return;
  }
  final files =
      dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  // subset -> mode -> [photos, right, filled right, filled wrong, whole
  // part right, whole filled right, whole filled wrong, within one step of
  // the last drum, filled and beyond one step].
  final stats = <String, Map<String, List<int>>>{};
  final log = StringBuffer();
  for (final file in files) {
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final name = json['name']! as String;
    final truth = json['truth'] as String?;
    final type = json['type']! as String;
    final base = [
      for (final r in json['results']! as List<Object?>)
        OcrResult.fromJson(r! as Map<String, Object?>),
    ];
    // Recordings of a bench that compared preparations also hold the
    // variants' output: each is read alone and together with the base.
    final variants = <String, List<OcrResult>>{};
    for (final r in (json['variantResults'] as List<Object?>?) ?? const []) {
      final result = OcrResult.fromJson(r! as Map<String, Object?>);
      variants.putIfAbsent(result.variant, () => []).add(result);
    }
    final sets = <(String, List<OcrResult>)>[
      ('', base),
      for (final MapEntry(key: tag, value: own) in variants.entries) ...[
        (' [$tag]', own),
        (' [base+$tag]', [...base, ...own]),
      ],
      // What the app does: the fallback variants only where the base
      // gave no value sure enough (decided per mode, below).
      if (variants.isNotEmpty) (' [as app]', const <OcrResult>[]),
    ];
    final wholeOnly = RegExp(r'-int(\d)(?:-|$)').firstMatch(name);
    final digits = wholeOnly == null ? 5 : int.parse(wholeOnly.group(1)!);
    final fractionDigits = wholeOnly != null || type == 'electricity' ? 0 : 3;
    // Electricity displays often show one digit more than the type's 5.
    final maxDigits = wholeOnly == null && type == 'electricity' ? 6 : digits;
    final expected = truth == null
        ? null
        : Decimal.parse(truth.replaceAll(',', '.'));
    final month = Decimal.fromInt(type == 'gas' ? 30 : 3);
    final baseSubset = subsetOf(name);
    for (final (label, results) in sets) {
      final subset = '$baseSubset$label';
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
        var used = results;
        if (label == ' [as app]') {
          used = base;
          final first = pickReadingCandidates(
            base,
            expectation,
            limit: 3,
          ).firstOrNull;
          // Only with a previous reading to check against.
          if (expectation.previous != null && !(first?.isConfident ?? false)) {
            used = [
              ...base,
              for (final v in variants.values.expand((r) => r))
                if (fallbackNames.contains(v.variant)) v,
            ];
          }
        }
        final candidates = pickReadingCandidates(used, expectation, limit: 3);
        final best = candidates.firstOrNull;
        final ok = best != null && best.value == expected;
        // A drum caught between two digits may be labeled with either: the
        // last drum a step off still counts for the "±1" columns.
        final step = Decimal.parse(
          fractionDigits == 0 ? '1' : '0.${'0' * (fractionDigits - 1)}1',
        );
        final near =
            best != null &&
            expected != null &&
            (best.value - expected).abs() <= step;
        for (final key in [subset, 'all$label']) {
          final tally = stats
              .putIfAbsent(key, () => {})
              .putIfAbsent(mode, () => [0, 0, 0, 0, 0, 0, 0, 0, 0]);
          tally[0]++;
          if (ok) tally[1]++;
          if (near) tally[7]++;
          if (best != null && best.isConfident) ok ? tally[2]++ : tally[3]++;
          if (best != null && best.isConfident && !near) tally[8]++;
          if (best != null &&
              expected != null &&
              best.value.truncate() == expected.truncate()) {
            tally[4]++;
          }
          if (best != null && best.isWholeConfident) {
            best.value.truncate() == expected?.truncate()
                ? tally[5]++
                : tally[6]++;
          }
        }
        {
          final how = best == null
              ? ''
              : best.isConfident
              ? 'FILLED'
              : best.isWholeConfident
              ? 'WHOLE'
              : 'chip';
          // ? unsure fraction, D doubtful, C contested.
          String describe(ReadingCandidate c) =>
              '${c.value} "${c.text}" ${c.score.toStringAsFixed(1)}'
              '${c.sure ? '' : '?'}${c.doubtful ? 'D' : ''}'
              '${c.contested ? 'C' : ''}';
          log.writeln(
            '${ok ? 'OK ' : 'BAD'} $mode$label $name: truth $expected, '
            'got ${best?.value} $how | ${candidates.map(describe).join(' | ')}',
          );
        }
      }
    }
  }
  final out = StringBuffer()
    ..writeln(
      '| subset | mode | photos | right first | filled right | filled wrong '
      '| whole part right | whole filled right | whole filled wrong '
      '| within ±1 step | filled beyond ±1 |',
    )
    ..writeln('|---|---|---|---|---|---|---|---|---|---|---|');
  final keys = stats.keys.where((k) => !k.startsWith('all')).toList()..sort();
  final totals = stats.keys.where((k) => k.startsWith('all')).toList()..sort();
  for (final key in [...keys, ...totals]) {
    for (final mode in ['fresh', 'history']) {
      final t = stats[key]![mode];
      if (t == null) continue;
      String pct(int n) => '$n (${(100 * n / t[0]).floor()}%)';
      out.writeln(
        '| ${key.startsWith('all') ? '**$key**' : key} | $mode | ${t[0]} | '
        '${pct(t[1])} | ${t[2]} | ${t[3]} | ${pct(t[4])} | ${t[5]} | ${t[6]} | '
        '${pct(t[7])} | ${t[8]} |',
      );
    }
  }
  stdout.write(out);
  if (logPath != null) {
    File(logPath).writeAsStringSync('$log');
  }
}

/// The bench subset a photo belongs to, from its name.
String subsetOf(String name) {
  if (name.contains('dryad')) {
    final size = name.contains('-6d-') ? '6d' : '5d';
    final kind = name.contains('halfroll')
        ? 'halfroll'
        : name.contains('upside-down')
        ? 'upside-down'
        : 'clean';
    return 'dryad $size $kind';
  }
  if (name.contains('-tm-')) {
    for (final kind in ['horizontal', 'tilted', 'vertical']) {
      if (name.contains('-tm-$kind')) return 'tm $kind';
    }
    return 'tm other';
  }
  final web = RegExp(r'-c(\d+)$').firstMatch(name);
  if (web != null) {
    if (const {'145', '172'}.contains(web.group(1))) return 'web wholeonly';
    return 'web ${name.split('-').first}';
  }
  return name.endsWith('-whole') ? 'original whole' : 'original framed';
}
