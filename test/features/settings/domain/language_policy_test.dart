import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/settings/domain/app_settings.dart';
import 'package:pay_rent/features/settings/domain/language_policy.dart';

void main() {
  const hideRu = LanguagePolicy(hidden: {AppLanguage.ru});

  test('hides nothing by default and keeps every choice', () {
    const policy = LanguagePolicy();
    expect(policy.visible, AppLanguage.values);
    final decision = policy.decide(saved: AppLanguage.ru, deviceCode: 'ru');
    expect(decision.language, AppLanguage.ru);
    expect(decision.announce, isFalse);
  });

  test('a hidden language is not listed', () {
    expect(hideRu.visible, [AppLanguage.en, AppLanguage.uk, AppLanguage.pl]);
  });

  test('a saved hidden language gives way to the device language', () {
    final decision = hideRu.decide(saved: AppLanguage.ru, deviceCode: 'pl');
    expect(decision.language, AppLanguage.pl);
    expect(decision.announce, isTrue);
  });

  test('a saved hidden language falls back to Ukrainian when the device '
      'language is hidden or unsupported', () {
    for (final device in ['ru', 'de']) {
      final decision = hideRu.decide(saved: AppLanguage.ru, deviceCode: device);
      expect(decision.language, AppLanguage.uk, reason: device);
      expect(decision.announce, isTrue, reason: device);
    }
  });

  test('following a hidden device language falls back to Ukrainian', () {
    final decision = hideRu.decide(saved: null, deviceCode: 'ru');
    expect(decision.language, AppLanguage.uk);
    expect(decision.announce, isTrue);
  });

  test('other choices are left alone', () {
    for (final (saved, device) in [
      (AppLanguage.pl, 'ru'),
      (null, 'pl'),
      (null, 'de'),
    ]) {
      final decision = hideRu.decide(saved: saved, deviceCode: device);
      expect(decision.language, saved);
      expect(decision.announce, isFalse);
    }
  });

  test('without Ukrainian the first visible language is the fallback', () {
    const policy = LanguagePolicy(hidden: {AppLanguage.ru, AppLanguage.uk});
    expect(policy.fallback, AppLanguage.en);
  });
}
