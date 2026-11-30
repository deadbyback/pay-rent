import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pay_rent/features/updates/data/github_update_source.dart';
import 'package:pay_rent/features/updates/domain/app_version.dart';

void main() {
  GitHubUpdateSource sourceAnswering(int status, [Object? body]) =>
      GitHubUpdateSource(
        MockClient((request) async {
          expect(request.url, GitHubUpdateSource.latestReleaseUrl);
          return http.Response(jsonEncode(body ?? {}), status);
        }),
      );

  const page = 'https://github.com/deadbyback/pay-rent/releases/tag/v0.2.0';
  const apk =
      'https://github.com/deadbyback/pay-rent/releases/download/v0.2.0/pay-rent-0.2.0.apk';

  test('offers the APK of the latest release', () async {
    final update = await sourceAnswering(200, {
      'tag_name': 'v0.2.0',
      'html_url': page,
      'assets': [
        {'name': 'notes.txt', 'browser_download_url': '$page/notes.txt'},
        {'name': 'pay-rent-0.2.0.apk', 'browser_download_url': apk},
      ],
    }).latest();

    expect(update?.version, const AppVersion(0, 2, 0));
    expect(update?.downloadUrl, Uri.parse(apk));
  });

  test('falls back to the release page without an APK', () async {
    final update = await sourceAnswering(200, {
      'tag_name': 'v0.2.0',
      'html_url': page,
      'assets': <Object>[],
    }).latest();

    expect(update?.downloadUrl, Uri.parse(page));
  });

  test('ignores a release whose tag is not a version', () async {
    final update = await sourceAnswering(200, {
      'tag_name': 'nightly',
      'html_url': page,
    }).latest();

    expect(update, isNull);
  });

  test('no release yet means no update', () async {
    expect(await sourceAnswering(404).latest(), isNull);
  });

  test('throws on server errors', () async {
    await expectLater(
      sourceAnswering(503).latest(),
      throwsA(isA<http.ClientException>()),
    );
  });
}
