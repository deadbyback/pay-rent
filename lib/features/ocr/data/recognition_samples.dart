import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/ocr/data/ocr_image_prep.dart';
import 'package:pay_rent/features/ocr/data/sample_uploader.dart';
import 'package:pay_rent/features/ocr/domain/frame_geometry.dart';
import 'package:pay_rent/features/ocr/domain/reading_candidates.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'recognition_samples.g.dart';

/// Whether the user agreed to keep scanned digits for improving
/// recognition. Asked once, after the first scanned reading is saved.
enum SampleConsent { notAsked, granted, declined }

/// What a scanned reading looked like and what it really was: one training
/// example. Holds no place, address or name.
class RecognitionSample {
  const new({
    required this.meterType,
    required this.digits,
    required this.fractionDigits,
    required this.confirmed,
    required this.source,
    required this.candidates,
  });

  /// The meter type's stored name, e.g. `cold_water`.
  final String meterType;
  final int digits;
  final int fractionDigits;

  /// The value the user saved: the truth.
  final String confirmed;

  /// `ocr` when saved as recognized, `ocr_edited` when corrected.
  final String source;
  final List<ReadingCandidate> candidates;

  Map<String, Object?> toJson(DateTime takenOn) => {
    'format': 1,
    'meterType': meterType,
    'digits': digits,
    'fractionDigits': fractionDigits,
    'confirmed': confirmed,
    'source': source,
    'candidates': [
      for (final c in candidates)
        {
          'value': c.value.toString(),
          'text': c.text,
          'score': double.parse(c.score.toStringAsFixed(2)),
        },
    ],
    // The day only: enough to tell samples apart, nothing more.
    'takenOn': takenOn.toIso8601String().substring(0, 10),
  };
}

/// Scanned meter digits kept on this phone, with the confirmed value, so
/// the user can send them to improve recognition (stage 2 dataset). They
/// leave the phone only when the user shares the zip, or by themselves
/// when the user also turned on [uploads] (see `SampleUploader`).
class RecognitionSamples {
  new(this._prefs, this._directory, this._clock, {this.onAdded});

  static const consentKey = 'ocr.sample_consent';

  /// Whether kept samples are also sent to the developer by themselves.
  static const uploadKey = 'ocr.sample_upload';

  /// Called after a sample is kept, to send it on.
  final void Function()? onAdded;

  final SharedPreferencesWithCache _prefs;
  final Future<Directory> Function() _directory;
  final Clock _clock;

  SampleConsent get consent => switch (_prefs.getString(consentKey)) {
    'granted' => SampleConsent.granted,
    'declined' => SampleConsent.declined,
    _ => SampleConsent.notAsked,
  };

  /// Whether samples are sent on by themselves. Off for users who agreed
  /// before sending existed: they agreed to keep samples on the phone only.
  bool get uploads =>
      consent == SampleConsent.granted && (_prefs.getBool(uploadKey) ?? false);

  /// Records the user's answer. Agreeing in the first-scan question covers
  /// sending too, as its text says; [upload] overrides that.
  Future<void> setConsent({required bool granted, bool? upload}) async {
    await _prefs.setString(consentKey, granted ? 'granted' : 'declined');
    await _prefs.setBool(uploadKey, granted && (upload ?? true));
  }

  /// Turns sending on or off without changing the consent to keep.
  Future<void> setUploads({required bool on}) =>
      _prefs.setBool(uploadKey, on && consent == SampleConsent.granted);

  /// Every kept sample's folder, oldest first.
  Future<List<Directory>> folders() async {
    final dir = await _directory();
    if (!dir.existsSync()) return const [];
    return dir.listSync().whereType<Directory>().toList()
      ..sort((a, b) => _order(a).compareTo(_order(b)));
  }

  static int _order(Directory d) => int.tryParse(p.basename(d.path)) ?? 0;

  /// Keeps the framed part of [photoPath] with [sample].
  Future<void> add({
    required String photoPath,
    required ViewFrame frame,
    required RecognitionSample sample,
  }) async {
    final now = _clock.now();
    final dir = Directory(
      p.join((await _directory()).path, '${now.microsecondsSinceEpoch}'),
    );
    await cropToFrame(photoPath, frame, p.join(dir.path, 'digits.jpg'));
    await File(p.join(dir.path, 'sample.json')).writeAsString(
      const JsonEncoder.withIndent('  ').convert(sample.toJson(now)),
    );
    onAdded?.call();
  }

  Future<int> count() async {
    final dir = await _directory();
    if (!dir.existsSync()) return 0;
    return dir.listSync().whereType<Directory>().length;
  }

  /// All samples in one zip at [outPath], ready to share.
  Future<String> export(String outPath) async {
    final dir = await _directory();
    final encoder = ZipFileEncoder()..create(outPath);
    try {
      if (dir.existsSync()) {
        for (final sample in dir.listSync().whereType<Directory>()) {
          for (final file in sample.listSync().whereType<File>()) {
            // Service marks such as `.sent` are not part of the sample.
            if (p.basename(file.path).startsWith('.')) continue;
            await encoder.addFile(
              file,
              '${p.basename(sample.path)}/${p.basename(file.path)}',
            );
          }
        }
      }
    } finally {
      await encoder.close();
    }
    return outPath;
  }

  Future<void> clear() async {
    final dir = await _directory();
    if (dir.existsSync()) await dir.delete(recursive: true);
  }
}

@Riverpod(keepAlive: true)
RecognitionSamples recognitionSamples(Ref ref) => RecognitionSamples(
  ref.watch(sharedPreferencesProvider),
  () async => Directory(
    p.join((await getApplicationSupportDirectory()).path, 'recognition'),
  ),
  ref.watch(clockProvider),
  // Read when a sample is added, not now: the uploader reads this provider.
  onAdded: () => ref.read(sampleUploaderProvider).drain().ignore(),
);
