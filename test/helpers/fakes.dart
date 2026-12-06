import 'package:pay_rent/core/ids/id_generator.dart';
import 'package:pay_rent/core/time/clock.dart';
import 'package:pay_rent/features/experiments/data/remote_experiment_source.dart';
import 'package:pay_rent/features/experiments/domain/design_experiment.dart';
import 'package:pay_rent/features/export/data/share_service.dart';
import 'package:pay_rent/features/feedback/domain/feedback.dart';
import 'package:pay_rent/features/reminders/data/notification_service.dart';

/// The moment tests run at, unless they set their own.
final testNow = DateTime.utc(2026, 11, 29, 10);

class FakeClock implements Clock {
  new(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

class SequentialIdGenerator implements IdGenerator {
  int _next = 1;

  @override
  String newId() => 'id-${_next++}';
}

/// Records what the app schedules instead of calling the plugin.
class FakeNotificationService implements NotificationService {
  final scheduled = <List<NotificationRequest>>[];
  bool permissionGranted = true;
  int permissionRequests = 0;
  void Function(String route)? onTap;
  String? launch;

  List<NotificationRequest> get latest => scheduled.lastOrNull ?? const [];

  @override
  Future<void> init({required void Function(String route) onTap}) async {
    this.onTap = onTap;
  }

  @override
  Future<String?> launchRoute() async => launch;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return permissionGranted;
  }

  @override
  Future<void> replaceAll(List<NotificationRequest> requests) async {
    scheduled.add(requests);
  }
}

/// Records shared files instead of opening the share sheet.
class FakeShareService implements ShareService {
  final shared = <({String path, String mimeType, String? subject})>[];

  @override
  Future<void> shareFile(
    String path, {
    required String mimeType,
    String? subject,
  }) async {
    shared.add((path: path, mimeType: mimeType, subject: subject));
  }

  final texts = <String>[];

  @override
  Future<void> shareText(String text, {String? subject}) async {
    texts.add(text);
  }
}

/// Crash reporting without Sentry; records what would be sent.
class FakeCrashReporter implements CrashReporter {
  new({this.configured = false, this.running = false});

  @override
  final bool configured;

  @override
  bool running;

  final feedback = <FeedbackDraft>[];

  @override
  Future<void> start() async => running = configured;

  @override
  Future<void> stop() async => running = false;

  @override
  Future<void> sendFeedback(FeedbackDraft draft) async => feedback.add(draft);
}

/// The design-test config the app reads; none published by default.
class FakeConfigSource implements ExperimentConfigSource {
  new([this.config]);

  ExperimentConfig? config;
  int fetches = 0;

  @override
  Future<ExperimentConfig?> fetch() async {
    fetches++;
    return config;
  }
}
