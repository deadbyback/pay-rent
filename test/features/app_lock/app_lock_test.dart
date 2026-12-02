import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/app_lock/data/app_lock.dart';

import '../../helpers/fakes.dart';
import '../../helpers/interactions.dart';
import '../../helpers/pump_app.dart';

class _FakeAuth implements DeviceAuth {
  bool available = true;
  bool succeed = true;
  int asked = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    asked++;
    return succeed;
  }
}

void main() {
  late _FakeAuth auth;

  setUp(() => auth = _FakeAuth());

  Future<void> openSetting(WidgetTester tester) async {
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings.appLock')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tapKey('settings.appLock');
  }

  Future<void> background(
    WidgetTester tester,
    FakeClock clock,
    Duration away,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.current = clock.current.add(away);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  testWidgets('turned on in More, it locks after a minute away', (
    tester,
  ) async {
    final container = await tester.pumpApp(
      overrides: [deviceAuthProvider.overrideWithValue(auth)],
    );
    final clock = container.read(clockProvider) as FakeClock;
    await openSetting(tester);
    expect(auth.asked, 1);
    expect(container.read(appLockStoreProvider).isEnabled, isTrue);

    await background(tester, clock, const Duration(seconds: 20));
    expect(find.byKey(const Key('appLock.screen')), findsNothing);

    // The system prompt is dismissed the first time.
    auth.succeed = false;
    await background(tester, clock, const Duration(minutes: 2));
    expect(find.text('PayRent is locked'), findsOneWidget);

    auth.succeed = true;
    await tester.tapKey('appLock.unlock');
    expect(find.byKey(const Key('appLock.screen')), findsNothing);
    expect(find.text('More'), findsWidgets);
  });

  testWidgets('asks at launch when it is on', (tester) async {
    auth.succeed = false;
    await tester.pumpApp(
      overrides: [
        deviceAuthProvider.overrideWithValue(auth),
        appLockEnabledProvider.overrideWithBuild((ref, _) => true),
      ],
    );
    await tester.pumpAndSettle();

    expect(auth.asked, 1);
    expect(find.byKey(const Key('appLock.screen')), findsOneWidget);
  });

  testWidgets('needs a screen lock on the phone', (tester) async {
    auth.available = false;
    final container = await tester.pumpApp(
      overrides: [deviceAuthProvider.overrideWithValue(auth)],
    );
    await openSetting(tester);
    expect(
      find.text('Set up a screen lock on the phone first.'),
      findsOneWidget,
    );
    expect(container.read(appLockStoreProvider).isEnabled, isFalse);
  });
}
