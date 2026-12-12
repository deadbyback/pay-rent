import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/features/sync/data/payrent_api.dart';
import 'package:pay_rent/features/sync/data/session_store.dart';
import 'package:pay_rent/features/sync/domain/sync_state.dart';
import 'package:pay_rent/features/sync/presentation/sync_providers.dart';
import 'package:pay_rent/l10n/l10n.dart';

/// Sign in with an email code or Google, and the sync switch.
class AccountScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(syncAccountProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncTitle)),
      body: session.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const _SignIn(),
        data: (session) =>
            session == null ? const _SignIn() : _SignedIn(session: session),
      ),
    );
  }
}

/// What a failed call tells the user.
String syncErrorMessage(AppLocalizations l10n, Object error) {
  if (error is ApiUnreachable) return l10n.syncErrorOffline;
  if (error is ApiException) {
    if (error.upgradeRequired) return l10n.syncProblemUpgrade;
    return switch (error.code) {
      'invalid_email' => l10n.syncErrorEmail,
      'invalid_code' => l10n.syncErrorCode,
      'rate_limited' => l10n.syncErrorRate,
      'google_unavailable' || 'invalid_token' => l10n.syncErrorGoogle,
      _ => l10n.syncErrorServer,
    };
  }
  return l10n.syncErrorServer;
}

class _SignIn extends ConsumerStatefulWidget {
  const new();

  @override
  ConsumerState<_SignIn> createState() => _SignInState();
}

class _SignInState extends ConsumerState<_SignIn> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  var _codeSent = false;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on Object catch (error, stack) {
      if (error is! ApiException && error is! ApiUnreachable) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack, library: 'sync'),
        );
      }
      if (mounted) {
        setState(() => _error = syncErrorMessage(context.l10n, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() => _run(() async {
    await ref.read(syncAccountProvider.notifier).startEmail(_email.text.trim());
    if (mounted) setState(() => _codeSent = true);
  });

  Future<void> _verify() => _run(
    () => ref
        .read(syncAccountProvider.notifier)
        .verifyEmail(_email.text.trim(), _code.text.trim()),
  );

  Future<void> _google() =>
      _run(() => ref.read(syncAccountProvider.notifier).signInWithGoogle());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final google = ref.watch(googleIdTokenSourceProvider).available;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_busy) const LinearProgressIndicator(),
        const SizedBox(height: 8),
        Text(l10n.syncSignInTitle, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.syncSignInBody, style: muted),
        const SizedBox(height: 16),
        if (!_codeSent) ...[
          TextField(
            key: const Key('account.email'),
            controller: _email,
            enabled: !_busy,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: l10n.syncEmailLabel),
            onSubmitted: (_) => _busy ? null : _sendCode(),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('account.sendCode'),
            onPressed: _busy ? null : _sendCode,
            child: Text(l10n.syncSendCode),
          ),
        ] else ...[
          Text(l10n.syncCodeSent(_email.text.trim()), style: muted),
          const SizedBox(height: 12),
          TextField(
            key: const Key('account.code'),
            controller: _code,
            enabled: !_busy,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            maxLength: 6,
            decoration: InputDecoration(labelText: l10n.syncCodeLabel),
            onSubmitted: (_) => _busy ? null : _verify(),
          ),
          const SizedBox(height: 4),
          FilledButton(
            key: const Key('account.verify'),
            onPressed: _busy ? null : _verify,
            child: Text(l10n.syncVerify),
          ),
          TextButton(
            key: const Key('account.changeEmail'),
            onPressed: _busy
                ? null
                : () => setState(() {
                    _codeSent = false;
                    _code.clear();
                    _error = null;
                  }),
            child: Text(l10n.syncChangeEmail),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            key: const Key('account.error'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        if (google) ...[
          const SizedBox(height: 16),
          Center(child: Text(l10n.syncOr, style: muted)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('account.google'),
            onPressed: _busy ? null : _google,
            icon: const Icon(Symbols.account_circle_rounded),
            label: Text(l10n.syncGoogle),
          ),
        ],
      ],
    );
  }
}

class _SignedIn extends ConsumerWidget {
  const new({required this.session});

  final Session session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final enabled = ref.watch(syncEnabledProvider);
    final state = ref.watch(syncStateProvider).value ?? const SyncState();
    final pending = ref.watch(syncPendingProvider).value ?? 0;
    final syncing = state.phase == SyncPhase.syncing;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        if (syncing) const LinearProgressIndicator(),
        ListTile(
          key: const Key('account.signedInAs'),
          leading: const Icon(Symbols.account_circle_rounded),
          title: Text(l10n.syncSignedInAs(session.email)),
        ),
        SwitchListTile(
          key: const Key('account.switch'),
          secondary: const Icon(Symbols.cloud_sync_rounded),
          title: Text(l10n.syncSwitch),
          subtitle: Text(l10n.syncSwitchSubtitle),
          value: enabled,
          onChanged: (on) =>
              ref.read(syncEnabledProvider.notifier).set(enabled: on),
        ),
        ListTile(
          key: const Key('account.status'),
          leading: const Icon(Symbols.info_rounded),
          title: Text(_status(l10n, state, enabled)),
          subtitle: _detail(l10n, state, pending, muted),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              FilledButton.tonalIcon(
                key: const Key('account.syncNow'),
                onPressed: !enabled || syncing
                    ? null
                    : () => unawaited(ref.read(syncServiceProvider).sync()),
                icon: const Icon(Symbols.sync_rounded),
                label: Text(l10n.syncNow),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Text(l10n.syncPhotosNote, style: muted),
        ),
        const Divider(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(l10n.syncSignOutBody, style: muted),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              key: const Key('account.signOut'),
              onPressed: () =>
                  unawaited(ref.read(syncAccountProvider.notifier).signOut()),
              child: Text(l10n.syncSignOut),
            ),
          ),
        ),
      ],
    );
  }

  String _status(AppLocalizations l10n, SyncState state, bool enabled) {
    if (!enabled) return l10n.syncStatusOff;
    if (state.phase == SyncPhase.syncing) return l10n.syncStatusRunning;
    final at = state.lastSyncedAt;
    if (at == null) return l10n.syncStatusNever;
    final format = DateFormat.yMMMd(l10n.localeName).add_Hm();
    final when = format.format(at.toLocal());
    return l10n.syncStatusIdle(when);
  }

  Widget? _detail(
    AppLocalizations l10n,
    SyncState state,
    int pending,
    TextStyle? muted,
  ) {
    final lines = [
      if (state.problem != null)
        switch (state.problem!) {
          SyncProblem.offline => l10n.syncProblemOffline,
          SyncProblem.signInRequired => l10n.syncProblemSignIn,
          SyncProblem.upgradeRequired => l10n.syncProblemUpgrade,
          SyncProblem.server => l10n.syncProblemServer,
        },
      if (pending > 0) l10n.syncPending(pending),
      if (state.rejected > 0) l10n.syncRejected(state.rejected),
    ];
    if (lines.isEmpty) return null;
    return Text(lines.join('\n'));
  }
}
