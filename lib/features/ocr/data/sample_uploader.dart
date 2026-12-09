import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/ocr/data/recognition_samples.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

part 'sample_uploader.g.dart';

/// One kept sample on its way out: the photo of the digits and its
/// `sample.json`.
class SampleUpload {
  const new({
    required this.id,
    required this.installId,
    required this.photo,
    required this.json,
  });

  /// The sample's folder name, unique on this phone.
  final String id;

  /// Random, made for sending samples only; see [SampleUploader.installId].
  final String installId;
  final Uint8List photo;
  final Map<String, Object?> json;
}

/// How a send went.
enum SendResult {
  sent,

  /// Try again later: no network, server busy, rate limited.
  retry,

  /// The server will never take it (too big, malformed): skip it.
  rejected,
}

/// Where samples go. Sentry during closed testing; our own server later
/// (stage 3), behind the same interface.
abstract interface class SampleSink {
  bool get configured;

  Future<SendResult> send(SampleUpload upload);

  /// Asks to delete every sample sent with [installId].
  Future<SendResult> requestDeletion(String installId);
}

/// Sends samples to a Sentry project of their own (not the crash reports
/// one), as events with two attachments. Each installation's samples
/// group into one issue, so deleting that issue deletes them all; a
/// deletion request is an event in an issue of its own that
/// `tool/samples_pull.dart` acts on.
///
/// The key comes from `--dart-define=SENTRY_SAMPLES_DSN=...`; without it
/// nothing is sent and the switch is hidden.
class SentrySampleSink implements SampleSink {
  new({
    http.Client? client,
    this.dsn = const String.fromEnvironment('SENTRY_SAMPLES_DSN'),
    Future<String> Function()? release,
    Clock? clock,
  }) : _client = client ?? http.Client(),
       _release = release ?? _appRelease,
       _clock = clock ?? const SystemClock();

  final String dsn;
  final http.Client _client;
  final Future<String> Function() _release;
  final Clock _clock;

  static Future<String> _appRelease() async {
    final info = await PackageInfo.fromPlatform();
    return 'payrent@${info.version}+${info.buildNumber}';
  }

  @override
  bool get configured => Uri.tryParse(dsn)?.userInfo.isNotEmpty ?? false;

  Uri get _endpoint {
    final uri = Uri.parse(dsn);
    final project = uri.pathSegments.lastWhere((s) => s.isNotEmpty);
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: '/api/$project/envelope/',
    );
  }

  @override
  Future<SendResult> send(SampleUpload upload) {
    final json = upload.json;
    return _post(
      {
        'level': 'info',
        'logger': 'samples',
        'message': {'formatted': 'OCR sample'},
        'fingerprint': ['sample', upload.installId],
        'tags': {
          'kind': 'sample',
          'install': upload.installId,
          'sample': upload.id,
          if (json['meterType'] case final String type) 'meter_type': type,
          if (json['source'] case final String source) 'source': source,
        },
      },
      attachments: [
        ('digits.jpg', 'image/jpeg', upload.photo),
        ('sample.json', 'application/json', utf8.encode(jsonEncode(json))),
      ],
    );
  }

  @override
  Future<SendResult> requestDeletion(String installId) => _post({
    'level': 'warning',
    'logger': 'samples',
    'message': {'formatted': 'Delete samples'},
    'fingerprint': ['revoke', installId],
    'tags': {'kind': 'revoke', 'install': installId},
  });

  Future<SendResult> _post(
    Map<String, Object?> event, {
    List<(String, String, List<int>)> attachments = const [],
  }) async {
    final id = const Uuid().v4().replaceAll('-', '');
    final now = _clock.now().toUtc().toIso8601String();
    final body = BytesBuilder(copy: false);
    void line(Object json) => body
      ..add(utf8.encode(jsonEncode(json)))
      ..addByte(0x0a);
    final eventBytes = utf8.encode(
      jsonEncode({
        'event_id': id,
        'timestamp': now,
        'platform': 'other',
        'release': await _release(),
        ...event,
      }),
    );
    line({'event_id': id, 'sent_at': now});
    line({'type': 'event', 'length': eventBytes.length});
    body
      ..add(eventBytes)
      ..addByte(0x0a);
    for (final (name, type, bytes) in attachments) {
      line({
        'type': 'attachment',
        'length': bytes.length,
        'filename': name,
        'content_type': type,
      });
      body
        ..add(bytes)
        ..addByte(0x0a);
    }
    final key = Uri.parse(dsn).userInfo.split(':').first;
    try {
      final response = await _client
          .post(
            _endpoint,
            headers: {
              'Content-Type': 'application/x-sentry-envelope',
              'X-Sentry-Auth':
                  'Sentry sentry_version=7, sentry_key=$key, '
                  'sentry_client=payrent-samples/1',
            },
            body: body.takeBytes(),
          )
          .timeout(const Duration(seconds: 30));
      return switch (response.statusCode) {
        200 => SendResult.sent,
        400 || 413 => SendResult.rejected,
        _ => SendResult.retry,
      };
    } on Exception {
      return SendResult.retry;
    }
  }
}

/// Sends kept samples on by themselves when the user allowed it: on
/// Wi-Fi only, oldest first, one at a time. A sample that fails stays and
/// goes on the next try: after the next sample, at the next start or when
/// Wi-Fi comes back. Turning sending off asks the server to delete what
/// was sent.
class SampleUploader {
  new({
    required this._samples,
    required this._prefs,
    required this._sink,
    required this._onWifi,
    this._wifiReturns,
  });

  static const installIdKey = 'ocr.sample_install_id';

  /// Set while samples sent with that installation ID still have to be
  /// deleted on the server.
  static const deletePendingKey = 'ocr.sample_delete_pending';

  /// Whether anything was sent under the current installation ID.
  static const sentAnyKey = 'ocr.sample_sent_any';

  static const Set<String> keys = {installIdKey, deletePendingKey, sentAnyKey};

  /// Marks a sample's folder as sent.
  static const sentMarker = '.sent';

  final RecognitionSamples _samples;
  final SharedPreferencesWithCache _prefs;
  final SampleSink _sink;
  final Future<bool> Function() _onWifi;
  final Stream<void>? _wifiReturns;
  StreamSubscription<void>? _subscription;
  Future<void>? _running;

  /// Set when [drain] is called during a run: that run may have read the
  /// folder or the network before the call, so one more run follows.
  bool _again = false;

  bool get available => _sink.configured;

  /// Random ID that groups this installation's samples on the server, so
  /// they can be deleted together. Not the crash reports ID; a new one is
  /// made after each deletion.
  String get installId {
    final id = _prefs.getString(installIdKey);
    if (id != null) return id;
    final made = const Uuid().v4();
    _prefs.setString(installIdKey, made).ignore();
    return made;
  }

  /// Starts sending what is waiting and listens for Wi-Fi to come back.
  void start() {
    _subscription ??= _wifiReturns?.listen((_) => drain().ignore());
    drain().ignore();
  }

  Future<void> dispose() async => await _subscription?.cancel();

  /// Turns sending on or off. Off asks the server to delete what was sent.
  Future<void> setEnabled({required bool on}) async {
    await _samples.setUploads(on: on);
    if (on) {
      await drain();
    } else {
      await revoke();
    }
  }

  /// Asks the server to delete everything sent from this phone, now or as
  /// soon as there is a network. Samples kept later get a new ID.
  Future<void> revoke() async {
    if (_prefs.getBool(sentAnyKey) ?? false) {
      await _prefs.setString(deletePendingKey, installId);
    }
    await _prefs.remove(installIdKey);
    await _prefs.remove(sentAnyKey);
    // Kept samples count as unsent again, for when sending is back on.
    for (final folder in await _samples.folders()) {
      final marker = File(p.join(folder.path, sentMarker));
      if (marker.existsSync()) await marker.delete();
    }
    await drain();
  }

  /// Sends what is waiting. A call during a run makes one more run follow
  /// it, and returns when that one ends.
  Future<void> drain() {
    if (_running != null) _again = true;
    return _running ??= _loop();
  }

  Future<void> _loop() async {
    try {
      do {
        _again = false;
        await _drain();
      } while (_again);
    } finally {
      _running = null;
    }
  }

  Future<void> _drain() async {
    if (!available) return;
    try {
      if (_prefs.getString(deletePendingKey) case final id?) {
        if (await _sink.requestDeletion(id) == SendResult.retry) return;
        await _prefs.remove(deletePendingKey);
      }
      if (!_samples.uploads) return;
      final waiting = [
        for (final folder in await _samples.folders())
          if (!File(p.join(folder.path, sentMarker)).existsSync()) folder,
      ];
      if (waiting.isEmpty || !await _onWifi()) return;
      for (final folder in waiting) {
        // The user may turn sending off midway.
        if (!_samples.uploads) return;
        final upload = await _read(folder);
        final result = upload == null
            ? SendResult.rejected
            : await _sink.send(upload);
        if (result == SendResult.retry) return;
        if (result == SendResult.sent) {
          await _prefs.setBool(sentAnyKey, true);
        }
        if (folder.existsSync()) {
          await File(p.join(folder.path, sentMarker)).writeAsString('');
        }
      }
    } on Object {
      // Sending is a bonus: it never gets in the user's way.
    }
  }

  Future<SampleUpload?> _read(Directory folder) async {
    final photo = File(p.join(folder.path, 'digits.jpg'));
    final json = File(p.join(folder.path, 'sample.json'));
    if (!photo.existsSync() || !json.existsSync()) return null;
    final decoded = jsonDecode(await json.readAsString());
    if (decoded is! Map<String, Object?>) return null;
    return SampleUpload(
      id: p.basename(folder.path),
      installId: installId,
      photo: await photo.readAsBytes(),
      json: decoded,
    );
  }
}

bool _isWifi(List<ConnectivityResult> results) =>
    results.contains(ConnectivityResult.wifi) ||
    results.contains(ConnectivityResult.ethernet);

@Riverpod(keepAlive: true)
SampleUploader sampleUploader(Ref ref) {
  final connectivity = Connectivity();
  final uploader = SampleUploader(
    samples: ref.watch(recognitionSamplesProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    sink: SentrySampleSink(clock: ref.watch(clockProvider)),
    onWifi: () async => _isWifi(await connectivity.checkConnectivity()),
    wifiReturns: connectivity.onConnectivityChanged.where(_isWifi),
  );
  ref.onDispose(uploader.dispose);
  return uploader;
}
