import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/updates/data/update_check_store.dart';
import 'package:pay_rent/features/updates/domain/app_update.dart';
import 'package:pay_rent/features/updates/domain/app_version.dart';
import 'package:pay_rent/features/updates/presentation/update_providers.dart';

import '../../helpers/fakes.dart';
import '../../helpers/pump_app.dart';

class FakeUpdateSource implements UpdateSource {
  AppUpdate? release;
  Exception? error;
  int calls = 0;

  @override
  Future<AppUpdate?> latest() async {
    calls++;
    if (error case final error?) throw error;
    return release;
  }
}

AppUpdate release(String version) => AppUpdate(
  version: AppVersion.tryParse(version)!,
  downloadUrl: Uri.parse('https://example.com/pay-rent-$version.apk'),
);

void main() {
  late FakeUpdateSource source;
  late FakeClock clock;

  setUp(() {
    source = FakeUpdateSource();
    clock = FakeClock(testNow);
  });

  Future<ProviderContainer> createContainer({bool supported = true}) async {
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          await createTestPreferences(),
        ),
        clockProvider.overrideWithValue(clock),
        updateSourceProvider.overrideWithValue(source),
        updateChecksSupportedProvider.overrideWithValue(supported),
        installedVersionProvider.overrideWith(
          (ref) async => const AppVersion(0, 1, 0),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('offers a newer release', () async {
    source.release = release('0.2.0');
    final container = await createContainer();

    expect(
      await container.read(availableUpdateProvider.future),
      release('0.2.0'),
    );
  });

  test('stays quiet when the installed version is the latest', () async {
    source.release = release('0.1.0');
    final container = await createContainer();

    expect(await container.read(availableUpdateProvider.future), isNull);
  });

  test('asks GitHub at most once a day and remembers the answer', () async {
    source.release = release('0.2.0');
    final container = await createContainer();
    await container.read(availableUpdateProvider.future);

    clock.current = testNow.add(const Duration(hours: 23));
    container.invalidate(availableUpdateProvider);
    expect(
      await container.read(availableUpdateProvider.future),
      release('0.2.0'),
    );
    expect(source.calls, 1);

    clock.current = testNow.add(const Duration(hours: 24));
    container.invalidate(availableUpdateProvider);
    await container.read(availableUpdateProvider.future);
    expect(source.calls, 2);
  });

  test('keeps the last found release while offline', () async {
    source.release = release('0.2.0');
    final container = await createContainer();
    await container.read(availableUpdateProvider.future);

    source.error = Exception('offline');
    clock.current = testNow.add(const Duration(days: 2));
    container.invalidate(availableUpdateProvider);

    expect(
      await container.read(availableUpdateProvider.future),
      release('0.2.0'),
    );
  });

  test('never checks when the user turned checks off', () async {
    source.release = release('0.2.0');
    final container = await createContainer();
    await container
        .read(updateChecksEnabledProvider.notifier)
        .set(enabled: false);

    expect(await container.read(availableUpdateProvider.future), isNull);
    expect(source.calls, 0);
    expect(
      container.read(updateCheckStoreProvider).enabled,
      isFalse,
      reason: 'the choice survives a restart',
    );
  });

  test('never checks in builds that are not from GitHub', () async {
    source.release = release('0.2.0');
    final container = await createContainer(supported: false);

    expect(await container.read(availableUpdateProvider.future), isNull);
    expect(source.calls, 0);
  });

  test('ignores a stored release with a broken link', () async {
    final container = await createContainer();
    final prefs = container.read(sharedPreferencesProvider);
    await prefs.setString(UpdateCheckStore.latestVersionKey, '0.3.0');
    await prefs.setString(UpdateCheckStore.latestUrlKey, 'not a link');

    expect(container.read(updateCheckStoreProvider).latest, isNull);
  });
}
