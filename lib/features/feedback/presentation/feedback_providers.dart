import 'package:package_info_plus/package_info_plus.dart';
import 'package:pay_rent/core/preferences/shared_preferences_provider.dart';
import 'package:pay_rent/features/feedback/data/feedback_sender.dart';
import 'package:pay_rent/features/feedback/data/sentry_crash_reporter.dart';
import 'package:pay_rent/features/feedback/domain/feedback.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'feedback_providers.g.dart';

/// Preference: whether the user allows crash reports. On by default.
const crashReportsKey = 'diagnostics.crash_reports';

@Riverpod(keepAlive: true)
CrashReporter crashReporter(Ref ref) => const SentryCrashReporter();

/// The "Send crash reports" switch; applies at once.
@Riverpod(keepAlive: true)
class CrashReportsEnabled extends _$CrashReportsEnabled {
  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(crashReportsKey) ?? true;

  Future<void> set({required bool enabled}) async {
    state = enabled;
    await ref.read(sharedPreferencesProvider).setBool(crashReportsKey, enabled);
    final reporter = ref.read(crashReporterProvider);
    await (enabled ? reporter.start() : reporter.stop());
  }
}

@Riverpod(keepAlive: true)
FeedbackSender feedbackSender(Ref ref) => AppFeedbackSender(
  reporter: ref.watch(crashReporterProvider),
  appVersion: () async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  },
);
