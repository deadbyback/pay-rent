import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/app_lock/data/app_lock.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// The More tab's switch for the app lock. Turning it on asks for the
/// screen lock once, so nobody locks themselves out by mistake.
class AppLockTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SwitchListTile(
      key: const Key('settings.appLock'),
      secondary: const Icon(Symbols.lock_rounded),
      title: Text(l10n.appLockSetting),
      subtitle: Text(l10n.appLockSettingHint),
      value: ref.watch(appLockEnabledProvider),
      onChanged: (on) => _set(context, ref, enabled: on),
    );
  }

  Future<void> _set(
    BuildContext context,
    WidgetRef ref, {
    required bool enabled,
  }) async {
    final controller = ref.read(appLockEnabledProvider.notifier);
    final auth = ref.read(deviceAuthProvider);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (!await auth.isAvailable()) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.appLockUnavailable)));
      return;
    }
    // Both ways: only the phone's owner may turn it off as well.
    if (!await auth.authenticate(l10n.appLockReason)) return;
    await controller.set(enabled: enabled);
  }
}
