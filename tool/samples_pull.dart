// Downloads recognition samples that testers' phones sent to Sentry and
// carries out deletion requests. Run it at least once a week: Sentry keeps
// events for 30 days on the free plan.
//
//   SENTRY_AUTH_TOKEN=... dart run tool/samples_pull.dart \
//     --org <org-slug> --project <samples-project-slug> [--out build/samples]
//
// The token needs the event:read, event:admin and project:read scopes.
// Each sample lands in <out>/<install>/<event id>/ as digits.jpg and
// sample.json. A deletion request ("Delete samples" issue) removes that
// installation's issue in Sentry and its folder in <out>, then the request
// itself. See docs/RELEASE.md, "Recognition samples".
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const _host = 'https://de.sentry.io';

Future<void> main(List<String> args) async {
  String? arg(String name) {
    final i = args.indexOf('--$name');
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final token = Platform.environment['SENTRY_AUTH_TOKEN'];
  final org = arg('org');
  final project = arg('project');
  final out = Directory(arg('out') ?? 'build/samples');
  if (token == null || org == null || project == null) {
    stderr.writeln(
      'Usage: SENTRY_AUTH_TOKEN=... dart run tool/samples_pull.dart '
      '--org <org> --project <project> [--out <dir>]',
    );
    exit(64);
  }
  final api = _Api(token);
  try {
    final issues = await api.pages(
      '/api/0/projects/$org/$project/issues/?query=&statsPeriod=&limit=100',
    );
    final samples = <String, String>{}; // install -> issue id
    final revokes = <String, String>{};
    for (final issue in issues) {
      final id = issue['id']! as String;
      final latest = await api.json(
        '/api/0/organizations/$org/issues/$id/events/latest/',
      );
      final tags = _tags(latest! as Map<String, Object?>);
      final install = tags['install'];
      if (install == null) continue;
      switch (tags['kind']) {
        case 'sample':
          samples[install] = id;
        case 'revoke':
          revokes[install] = id;
      }
    }

    for (final MapEntry(key: install, value: revokeId) in revokes.entries) {
      if (samples.remove(install) case final sampleId?) {
        await api.delete('/api/0/organizations/$org/issues/$sampleId/');
      }
      final folder = Directory('${out.path}/$install');
      if (folder.existsSync()) folder.deleteSync(recursive: true);
      await api.delete('/api/0/organizations/$org/issues/$revokeId/');
      stdout.writeln('deleted samples of $install');
    }

    var fresh = 0;
    for (final MapEntry(key: install, value: issueId) in samples.entries) {
      final events = await api.pages(
        '/api/0/organizations/$org/issues/$issueId/events/?per_page=100',
      );
      for (final event in events) {
        final eventId = event['eventID']! as String;
        final folder = Directory('${out.path}/$install/$eventId');
        if (folder.existsSync()) continue;
        final attachments = await api.json(
          '/api/0/projects/$org/$project/events/$eventId/attachments/',
        );
        final temp = Directory('${folder.path}.part')
          ..createSync(recursive: true);
        for (final a in (attachments! as List).cast<Map<String, Object?>>()) {
          final name = a['name']! as String;
          if (name.contains('/') || name.contains(r'\')) continue;
          final bytes = await api.bytes(
            '/api/0/projects/$org/$project/events/$eventId/attachments/'
            '${a['id']}/?download=1',
          );
          File('${temp.path}/$name').writeAsBytesSync(bytes);
        }
        temp.renameSync(folder.path);
        fresh++;
      }
    }
    stdout.writeln(
      '$fresh new samples from ${samples.length} installations in ${out.path}',
    );
  } finally {
    api.close();
  }
}

Map<String, String> _tags(Map<String, Object?> event) => {
  for (final tag
      in (event['tags'] as List? ?? const []).cast<Map<String, Object?>>())
    tag['key']! as String: tag['value']! as String,
};

class _Api {
  new(this._token);

  final String _token;
  final _client = http.Client();

  Map<String, String> get _headers => {'Authorization': 'Bearer $_token'};

  Future<http.Response> _get(String path) async {
    final response = await _client.get(
      Uri.parse(path.startsWith('http') ? path : '$_host$path'),
      headers: _headers,
    );
    if (response.statusCode != 200) {
      throw HttpException('${response.statusCode} on $path: ${response.body}');
    }
    return response;
  }

  Future<Object?> json(String path) async =>
      jsonDecode((await _get(path)).body);

  Future<List<int>> bytes(String path) async => (await _get(path)).bodyBytes;

  /// Follows Sentry's cursor links until the last page.
  Future<List<Map<String, Object?>>> pages(String path) async {
    final all = <Map<String, Object?>>[];
    String? next = path;
    while (next != null) {
      final response = await _get(next);
      all.addAll((jsonDecode(response.body) as List).cast());
      next = _nextLink(response.headers['link']);
    }
    return all;
  }

  static String? _nextLink(String? header) {
    if (header == null) return null;
    for (final part in header.split(',')) {
      if (part.contains('rel="next"') && part.contains('results="true"')) {
        return RegExp('<([^>]+)>').firstMatch(part)?.group(1);
      }
    }
    return null;
  }

  Future<void> delete(String path) async {
    final response = await _client.delete(
      Uri.parse('$_host$path'),
      headers: _headers,
    );
    if (response.statusCode >= 300) {
      throw HttpException('${response.statusCode} on $path: ${response.body}');
    }
  }

  void close() => _client.close();
}
