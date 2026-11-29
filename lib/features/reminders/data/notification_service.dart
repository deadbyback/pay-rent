import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

part 'notification_service.g.dart';

/// Android notification channels (docs/DESIGN.md, section 9).
enum NotificationChannel { readings, payments }

/// A localized notification to show at a local wall-clock time.
class NotificationRequest {
  const new({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.channel,
    required this.channelName,
    required this.route,
  });

  final int id;

  /// Local date and time.
  final DateTime at;
  final String title;
  final String body;
  final NotificationChannel channel;

  /// Localized channel name, shown in Android settings.
  final String channelName;

  /// Where tapping the notification leads.
  final String route;
}

/// Shows reminders through the system.
abstract interface class NotificationService {
  /// Prepares the plugin. [onTap] receives the route of a tapped
  /// notification while the app runs.
  Future<void> init({required void Function(String route) onTap});

  /// The route of the notification that launched the app, if any.
  Future<String?> launchRoute();

  /// Asks for the permission to post notifications (Android 13+).
  Future<bool> requestPermission();

  /// Replaces every scheduled notification with [requests].
  Future<void> replaceAll(List<NotificationRequest> requests);
}

class LocalNotificationService implements NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  var _ready = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> init({required void Function(String route) onTap}) async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object {
      // Unknown zone name: keep UTC rather than lose the reminders.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload case final route?) onTap(route);
      },
    );
    _ready = true;
  }

  @override
  Future<String?> launchRoute() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? true;

  @override
  Future<void> replaceAll(List<NotificationRequest> requests) async {
    if (!_ready) return;
    await _plugin.cancelAllPendingNotifications();
    for (final request in requests) {
      final at = tz.TZDateTime(
        tz.local,
        request.at.year,
        request.at.month,
        request.at.day,
        request.at.hour,
        request.at.minute,
      );
      if (!at.isAfter(tz.TZDateTime.now(tz.local))) continue;
      await _plugin.zonedSchedule(
        id: request.id,
        scheduledDate: at,
        title: request.title,
        body: request.body,
        payload: request.route,
        // Inexact is fine for a monthly reminder and needs no extra
        // permission.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            request.channel.name,
            request.channelName,
            importance: switch (request.channel) {
              NotificationChannel.readings => Importance.defaultImportance,
              NotificationChannel.payments => Importance.high,
            },
            priority: switch (request.channel) {
              NotificationChannel.readings => Priority.defaultPriority,
              NotificationChannel.payments => Priority.high,
            },
            styleInformation: BigTextStyleInformation(request.body),
          ),
        ),
      );
    }
  }
}

@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) => LocalNotificationService();
