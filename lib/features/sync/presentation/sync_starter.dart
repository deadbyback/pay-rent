import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/sync/presentation/sync_providers.dart';

/// Decides when to sync: a little after the app starts, when it comes
/// back to the front, a few seconds after a change is made, when the
/// network returns, and every quarter of an hour while it is open.
///
/// Does nothing in builds without a server.
class SyncStarter extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  /// Waits for more edits before sending, so that a burst of changes makes
  /// one trip.
  static const settle = Duration(seconds: 8);
  static const startDelay = Duration(seconds: 3);
  static const every = Duration(minutes: 15);

  final Widget child;

  @override
  ConsumerState<SyncStarter> createState() => _SyncStarterState();
}

class _SyncStarterState extends ConsumerState<SyncStarter>
    with WidgetsBindingObserver {
  Timer? _settle;
  Timer? _periodic;

  @override
  void initState() {
    super.initState();
    if (!ref.read(syncAvailableProvider)) return;
    WidgetsBinding.instance.addObserver(this);
    _settle = Timer(SyncStarter.startDelay, _sync);
    _periodic = Timer.periodic(SyncStarter.every, (_) => _sync());
    ref.listenManual(connectivityChangesProvider, (_, next) {
      final results = next.value;
      if (results != null && !results.contains(ConnectivityResult.none)) {
        _sync();
      }
    });
    ref.listenManual(syncPendingProvider, (_, next) {
      // Only changes to send start a run; the queue emptying does not.
      if ((next.value ?? 0) > 0) {
        _settle?.cancel();
        _settle = Timer(SyncStarter.settle, _sync);
      }
    });
  }

  void _sync() {
    if (mounted) unawaited(ref.read(syncServiceProvider).sync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settle?.cancel();
    _periodic?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
