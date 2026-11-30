import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pay_rent/features/updates/domain/app_update.dart';
import 'package:pay_rent/features/updates/domain/app_version.dart';

/// Reads the latest GitHub Release, which the Release workflow publishes
/// for every `v*` tag (see docs/RELEASE.md).
///
/// The request carries nothing about the user or their data.
class GitHubUpdateSource implements UpdateSource {
  new(this._client);

  static final latestReleaseUrl = Uri.https(
    'api.github.com',
    '/repos/deadbyback/pay-rent/releases/latest',
  );

  final http.Client _client;

  @override
  Future<AppUpdate?> latest() async {
    final response = await _client
        .get(
          latestReleaseUrl,
          headers: const {'Accept': 'application/vnd.github+json'},
        )
        .timeout(const Duration(seconds: 15));
    // No release published yet.
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw http.ClientException(
        'GitHub answered ${response.statusCode}',
        latestReleaseUrl,
      );
    }
    return parseRelease(jsonDecode(response.body));
  }

  /// The update described by a GitHub release object; `null` when the
  /// release isn't a version.
  static AppUpdate? parseRelease(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final version = AppVersion.tryParse(json['tag_name'] as String? ?? '');
    final page = Uri.tryParse(json['html_url'] as String? ?? '');
    if (version == null || page == null || !page.hasScheme) return null;
    final assets = json['assets'] as List<Object?>? ?? const [];
    final apk = assets
        .whereType<Map<String, Object?>>()
        .where((asset) => (asset['name'] as String? ?? '').endsWith('.apk'))
        .map(
          (asset) =>
              Uri.tryParse(asset['browser_download_url'] as String? ?? ''),
        )
        .nonNulls
        .where((url) => url.hasScheme)
        .firstOrNull;
    return AppUpdate(version: version, downloadUrl: apk ?? page);
  }
}
