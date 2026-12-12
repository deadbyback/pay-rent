/// What the sync service is doing.
enum SyncPhase {
  /// Not signed in, or sync is switched off.
  off,

  /// Everything that could be sent has been sent.
  idle,

  syncing,

  /// The last attempt failed; see [SyncState.problem].
  error,
}

/// Why the last attempt failed.
enum SyncProblem {
  /// No network, or the server did not answer.
  offline,

  /// The session ended: sign in again.
  signInRequired,

  /// The server no longer reads this version of the app's data.
  upgradeRequired,

  /// The server failed or answered something unexpected.
  server,
}

class SyncState {
  const new({
    this.phase = SyncPhase.off,
    this.lastSyncedAt,
    this.problem,
    this.rejected = 0,
  });

  final SyncPhase phase;

  /// When a run last finished without a problem.
  final DateTime? lastSyncedAt;
  final SyncProblem? problem;

  /// Rows the server refused in the last run. They are dropped from the
  /// queue: sending them again would not help.
  final int rejected;

  SyncState copyWith({
    SyncPhase? phase,
    DateTime? lastSyncedAt,
    SyncProblem? problem,
    bool clearProblem = false,
    int? rejected,
  }) => SyncState(
    phase: phase ?? this.phase,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    problem: clearProblem ? null : problem ?? this.problem,
    rejected: rejected ?? this.rejected,
  );
}
