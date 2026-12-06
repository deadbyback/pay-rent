import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:pay_rent/features/ocr/data/recognition_samples.dart';
import 'package:pay_rent/features/ocr/data/sample_uploader.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

class _FakeSink implements SampleSink {
  final sent = <SampleUpload>[];
  final deletions = <String>[];
  SendResult next = SendResult.sent;

  @override
  bool configured = true;

  @override
  Future<SendResult> send(SampleUpload upload) async {
    if (next == SendResult.sent) sent.add(upload);
    return next;
  }

  @override
  Future<SendResult> requestDeletion(String installId) async {
    if (next == SendResult.retry) return next;
    deletions.add(installId);
    return SendResult.sent;
  }
}

/// Holds every send until its gate opens.
class _BlockingSink implements SampleSink {
  new(this._inner, this._gate);

  final _FakeSink _inner;
  final Future<void> _gate;
  int started = 0;

  @override
  bool get configured => true;

  @override
  Future<SendResult> send(SampleUpload upload) async {
    started++;
    await _gate;
    return await _inner.send(upload);
  }

  @override
  Future<SendResult> requestDeletion(String installId) =>
      _inner.requestDeletion(installId);
}

void main() {
  late Directory root;
  late SharedPreferencesWithCache prefs;
  late RecognitionSamples samples;
  late _FakeSink sink;
  late bool wifi;
  late SampleUploader uploader;

  Directory dir() => Directory(p.join(root.path, 'recognition'));

  void keep(String id, {String confirmed = '104.284'}) {
    final folder = Directory(p.join(dir().path, id))
      ..createSync(recursive: true);
    File(p.join(folder.path, 'digits.jpg')).writeAsBytesSync([1, 2, 3]);
    File(p.join(folder.path, 'sample.json')).writeAsStringSync(
      jsonEncode({'meterType': 'cold_water', 'confirmed': confirmed}),
    );
  }

  setUp(() async {
    root = Directory.systemTemp.createTempSync('upload');
    prefs = await createTestPreferences();
    samples = RecognitionSamples(prefs, () async => dir(), FakeClock(testNow));
    sink = _FakeSink();
    wifi = true;
    uploader = SampleUploader(
      samples: samples,
      prefs: prefs,
      sink: sink,
      onWifi: () async => wifi,
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('agreeing in the first-scan question turns sending on', () async {
    await samples.setConsent(granted: true);
    expect(samples.uploads, isTrue);
    await samples.setConsent(granted: true, upload: false);
    expect(samples.uploads, isFalse);
  });

  test('consent given before sending existed does not send', () async {
    await prefs.setString(RecognitionSamples.consentKey, 'granted');
    keep('1');
    await uploader.drain();
    expect(sink.sent, isEmpty);
  });

  test('sends waiting samples oldest first, once each', () async {
    await samples.setConsent(granted: true);
    keep('20', confirmed: '2');
    keep('3', confirmed: '1');
    await uploader.drain();
    expect(sink.sent.map((u) => u.json['confirmed']), ['1', '2']);
    expect(sink.sent.map((u) => u.installId).toSet(), hasLength(1));
    await uploader.drain();
    expect(sink.sent, hasLength(2));
  });

  test('waits for Wi-Fi', () async {
    await samples.setConsent(granted: true);
    keep('1');
    wifi = false;
    await uploader.drain();
    expect(sink.sent, isEmpty);
    wifi = true;
    await uploader.drain();
    expect(sink.sent, hasLength(1));
  });

  test(
    'a failed send stays for the next try; a rejected one is skipped',
    () async {
      await samples.setConsent(granted: true);
      keep('1');
      keep('2');
      sink.next = SendResult.retry;
      await uploader.drain();
      expect(sink.sent, isEmpty);

      sink.next = SendResult.rejected;
      await uploader.drain();
      sink.next = SendResult.sent;
      keep('3');
      await uploader.drain();
      expect(sink.sent.map((u) => u.id), ['3']);
    },
  );

  test('turning sending off asks to delete what was sent, with a new ID '
      'afterwards', () async {
    await samples.setConsent(granted: true);
    keep('1');
    await uploader.drain();
    final first = sink.sent.single.installId;

    await uploader.setEnabled(on: false);
    expect(sink.deletions, [first]);
    expect(samples.uploads, isFalse);

    await uploader.setEnabled(on: true);
    expect(sink.sent, hasLength(2), reason: 'kept samples go again');
    expect(sink.sent.last.installId, isNot(first));
  });

  test('a deletion request waits for the network', () async {
    await samples.setConsent(granted: true);
    keep('1');
    await uploader.drain();
    sink.next = SendResult.retry;
    await uploader.revoke();
    expect(sink.deletions, isEmpty);
    sink.next = SendResult.sent;
    await uploader.drain();
    expect(sink.deletions, hasLength(1));
  });

  test('nothing sent, nothing to delete', () async {
    await samples.setConsent(granted: true);
    await uploader.revoke();
    expect(sink.deletions, isEmpty);
  });

  test('without a key nothing is sent', () async {
    sink.configured = false;
    await samples.setConsent(granted: true);
    keep('1');
    await uploader.drain();
    expect(sink.sent, isEmpty);
  });

  test('the zip leaves out the sent marks', () async {
    await samples.setConsent(granted: true);
    keep('1');
    await uploader.drain();
    expect(
      File(p.join(dir().path, '1', SampleUploader.sentMarker)).existsSync(),
      isTrue,
    );
    final zip = p.join(root.path, 'out.zip');
    await samples.export(zip);
    expect(
      utf8.decode(File(zip).readAsBytesSync(), allowMalformed: true),
      isNot(contains('.sent')),
    );
  });

  group('SentrySampleSink', () {
    late List<http.Request> requests;
    late int status;
    late SentrySampleSink sentry;

    setUp(() {
      requests = [];
      status = 200;
      sentry = SentrySampleSink(
        dsn: 'https://abc123@o1.ingest.de.sentry.io/42',
        client: MockClient((request) async {
          requests.add(request);
          return http.Response('{}', status);
        }),
        release: () async => 'payrent@1.0.0+1',
        clock: FakeClock(testNow),
      );
    });

    test('posts an envelope with the photo and the json', () async {
      final result = await sentry.send(
        SampleUpload(
          id: '7',
          installId: 'install-1',
          photo: utf8.encode('JPEG'),
          json: const {'meterType': 'gas', 'source': 'ocr_edited'},
        ),
      );
      expect(result, SendResult.sent);
      final request = requests.single;
      expect(
        request.url.toString(),
        'https://o1.ingest.de.sentry.io/api/42/envelope/',
      );
      expect(request.headers['X-Sentry-Auth'], contains('sentry_key=abc123'));
      final lines = utf8.decode(request.bodyBytes).split('\n');
      final event = jsonDecode(lines[2]) as Map<String, Object?>;
      expect(event['fingerprint'], ['sample', 'install-1']);
      expect(event['tags'], containsPair('source', 'ocr_edited'));
      expect(event, isNot(contains('user')));
      expect(lines[3], contains('"filename":"digits.jpg"'));
      expect(lines[4], 'JPEG');
      expect(lines[5], contains('"filename":"sample.json"'));
    });

    test('maps answers to retry or reject', () async {
      Future<SendResult> go() => sentry.requestDeletion('x');
      status = 429;
      expect(await go(), SendResult.retry);
      status = 503;
      expect(await go(), SendResult.retry);
      status = 413;
      expect(await go(), SendResult.rejected);
      expect(
        (jsonDecode(utf8.decode(requests.last.bodyBytes).split('\n')[2])
            as Map)['fingerprint'],
        ['revoke', 'x'],
      );
    });

    test('is off without a key', () {
      expect(SentrySampleSink().configured, isFalse);
      expect(sentry.configured, isTrue);
    });
  });

  test('Wi-Fi returning starts a send', () async {
    final returns = StreamController<void>();
    addTearDown(returns.close);
    final listening = SampleUploader(
      samples: samples,
      prefs: prefs,
      sink: sink,
      onWifi: () async => wifi,
      wifiReturns: returns.stream,
    );
    addTearDown(listening.dispose);
    await samples.setConsent(granted: true);
    wifi = false;
    listening.start();
    await pumpEventQueue();
    keep('1');
    wifi = true;
    returns.add(null);
    // Waits for the run the event started, however far it got.
    await listening.drain();
    expect(sink.sent, hasLength(1));
  });

  test('a call during a run makes one more run follow', () async {
    await samples.setConsent(granted: true);
    keep('1');
    final gate = Completer<void>();
    final blocking = _BlockingSink(sink, gate.future);
    final slow = SampleUploader(
      samples: samples,
      prefs: prefs,
      sink: blocking,
      onWifi: () async => wifi,
    );
    final first = slow.drain();
    await pumpEventQueue();
    expect(blocking.started, 1, reason: 'the first run is sending 1');
    keep('2');
    final second = slow.drain();
    gate.complete();
    await Future.wait([first, second]);
    expect(sink.sent.map((u) => u.id), ['1', '2']);
  });
}
