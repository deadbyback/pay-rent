import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/updates/domain/app_version.dart';

void main() {
  test('parses tags and pubspec versions alike', () {
    const expected = AppVersion(0, 2, 10);
    expect(AppVersion.tryParse('v0.2.10'), expected);
    expect(AppVersion.tryParse('0.2.10+17'), expected);
    expect(AppVersion.tryParse(' 0.2.10-beta '), expected);
  });

  test('rejects text that is not a version', () {
    expect(AppVersion.tryParse(''), isNull);
    expect(AppVersion.tryParse('latest'), isNull);
    expect(AppVersion.tryParse('1.2'), isNull);
  });

  test('compares numerically, not as text', () {
    expect(const AppVersion(0, 10, 0) > const AppVersion(0, 9, 9), isTrue);
    expect(const AppVersion(1, 0, 0) > const AppVersion(0, 99, 99), isTrue);
    expect(const AppVersion(0, 2, 0) > const AppVersion(0, 2, 0), isFalse);
  });
}
