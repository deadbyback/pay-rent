import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';

/// Where the app learns whether the design test is on.
abstract interface class ExperimentConfigSource {
  /// The current config; `null` when none is published.
  Future<ExperimentConfig?> fetch();
}

/// Reads `site/experiments.json`, which the Pages workflow publishes next to
/// the privacy policy. The request carries nothing about the user.
class PagesExperimentConfigSource implements ExperimentConfigSource {
  new(this._client);

  static final url = Uri.https(
    'deadbyback.github.io',
    '/pay-rent/experiments.json',
  );

  final http.Client _client;

  @override
  Future<ExperimentConfig?> fetch() async {
    final response = await _client
        .get(url)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw http.ClientException('Pages answered ${response.statusCode}', url);
    }
    return parse(jsonDecode(response.body));
  }

  static ExperimentConfig? parse(Object? json) => json is Map<String, Object?>
      ? ExperimentConfig.tryParse(json['design'])
      : null;
}
