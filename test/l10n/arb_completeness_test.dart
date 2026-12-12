import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every string in the English template must be translated: a missing key
/// silently falls back to English in the uk, ru and pl builds.
void main() {
  Set<String> keysOf(String locale) {
    final file = File('lib/l10n/arb/app_$locale.arb');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    return json.keys.where((key) => !key.startsWith('@')).toSet();
  }

  final template = keysOf('en');

  for (final locale in ['uk', 'ru', 'pl']) {
    test('app_$locale.arb has every key of app_en.arb', () {
      final keys = keysOf(locale);
      expect(template.difference(keys), isEmpty, reason: 'missing in $locale');
      expect(keys.difference(template), isEmpty, reason: 'extra in $locale');
    });
  }
}
