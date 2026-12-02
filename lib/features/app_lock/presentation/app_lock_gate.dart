import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/app_lock/data/app_lock.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// How long the app may stay in the background before it locks again: a
/// photo from the system camera or a share sheet should not lock it.
const appLockGrace = Duration(minutes: 1);

/// Covers the app until the phone's screen lock is passed, at launch and
/// after [appLockGrace] in the background, while the lock is on.
class AppLockGate extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  late bool _locked = ref.read(appLockEnabledProvider);
  DateTime? _leftAt;
  var _authenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The system prompt itself sends the app to the background.
    if (_authenticating) return;
    final now = ref.read(clockProvider).now();
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _leftAt ??= now;
      case AppLifecycleState.resumed:
        final leftAt = _leftAt;
        _leftAt = null;
        if (!_locked &&
            ref.read(appLockEnabledProvider) &&
            leftAt != null &&
            now.difference(leftAt) >= appLockGrace) {
          setState(() => _locked = true);
          unawaited(_unlock());
        }
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _unlock() async {
    if (_authenticating || !mounted) return;
    _authenticating = true;
    final reason = context.l10n.appLockReason;
    try {
      final ok = await ref.read(deviceAuthProvider).authenticate(reason);
      if (ok && mounted) setState(() => _locked = false);
    } finally {
      _authenticating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Turning the lock off in settings opens the app at once.
    ref.listen(appLockEnabledProvider, (_, enabled) {
      if (!enabled && _locked) setState(() => _locked = false);
    });
    return Stack(
      fit: StackFit.expand,
      children: [
        // Kept with its state under the lock, but neither painted nor
        // reachable.
        Offstage(offstage: _locked, child: widget.child),
        if (_locked) _LockScreen(onUnlock: _unlock),
      ],
    );
  }
}

class _LockScreen extends StatelessWidget {
  const new({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      key: const Key('appLock.screen'),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Symbols.lock_rounded,
                  size: 56,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.appLockTitle,
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('appLock.unlock'),
                  onPressed: onUnlock,
                  icon: const Icon(Symbols.fingerprint_rounded),
                  label: Text(l10n.appLockUnlock),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
