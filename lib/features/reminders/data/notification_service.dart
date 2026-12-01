import 'dart:convert';

import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

part 'notification_service.g.dart';

/// Android notification channels (docs/DESIGN.md, section 9).
enum NotificationChannel { readings, payments }

/// A button under a notification.
class NotificationAction {
  /// Opens [route] in the app.
  const new open({
    required this.id,
    required this.label,
    required String this.route,
  });

  /// Hides the notification and shows it again tomorrow at the same time,
  /// without opening the app.
  const new snooze({required this.label}) : id = snoozeId, route = null;

  factory fromJson(Map<String, Object?> json) => switch (json['route']) {
    final String route => NotificationAction.open(
      id: json['id']! as String,
      label: json['label']! as String,
      route: route,
    ),
    _ => NotificationAction.snooze(label: json['label']! as String),
  };

  static const snoozeId = 'snooze';

  final String id;
  final String label;

  /// Where the button leads; `null` for [NotificationAction.snooze].
  final String? route;

  bool get isSnooze => route == null;

  Map<String, Object?> toJson() => {'id': id, 'label': label, 'route': route};
}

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
    this.actions = const [],
  });

  /// Reads back a request from [encode]; `null` for anything else, such
  /// as the bare route earlier versions stored.
  static NotificationRequest? decode(int id, String? payload) {
    if (payload == null || !payload.startsWith('{')) return null;
    try {
      final json = jsonDecode(payload) as Map<String, Object?>;
      return NotificationRequest(
        id: id,
        at: DateTime.parse(json['at']! as String),
        title: json['title']! as String,
        body: json['body']! as String,
        channel: NotificationChannel.values.byName(json['channel']! as String),
        channelName: json['channelName']! as String,
        route: json['route']! as String,
        actions: [
          for (final a in json['actions']! as List<Object?>)
            NotificationAction.fromJson(a! as Map<String, Object?>),
        ],
      );
    } on Object {
      return null;
    }
  }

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

  /// Buttons under the notification, at most three on Android.
  final List<NotificationAction> actions;

  /// The notification's payload: everything needed to show it again when
  /// snoozed, since that runs without the app's data or language.
  String encode() => jsonEncode({
    'at': at.toIso8601String(),
    'title': title,
    'body': body,
    'channel': channel.name,
    'channelName': channelName,
    'route': route,
    'actions': [for (final a in actions) a.toJson()],
  });

  NotificationRequest copyWith({int? id, DateTime? at}) => NotificationRequest(
    id: id ?? this.id,
    at: at ?? this.at,
    title: title,
    body: body,
    channel: channel,
    channelName: channelName,
    route: route,
    actions: actions,
  );

  /// Where a tap on the notification or on the button [actionId] leads;
  /// `null` for snoozing.
  String? routeFor(String? actionId) {
    if (actionId == null || actionId.isEmpty) return route;
    for (final action in actions) {
      if (action.id == actionId) return action.route;
    }
    return route;
  }
}

/// Ids from here up belong to snoozed notifications, which outlive a new
/// plan. Planned notifications count from 1.
const int snoozedIdBase = 1 << 20;

/// When a notification snoozed at [now] comes back: tomorrow, at the time
/// it was first planned for.
DateTime snoozeTime(DateTime plannedAt, DateTime now) => DateTime(
  now.year,
  now.month,
  now.day + 1,
  plannedAt.hour,
  plannedAt.minute,
);

/// The id of a notification snoozed to [day]: one per day, so snoozing
/// the same reminder again replaces it.
int snoozedId(DateTime day) =>
    snoozedIdBase +
    DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(2000)).inDays;

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Planned or snoozed notifications that make a snooze to [day] for
/// [route] needless: one about the same thing already comes that day.
bool remindedOn(
  DateTime day,
  String route,
  Iterable<NotificationRequest> pending,
) => pending.any((p) => _sameDay(p.at, day) && p.route == route);

/// Shows reminders through the system.
abstract interface class NotificationService {
  /// Prepares the plugin. [onTap] receives the route of a tapped
  /// notification or button while the app runs.
  Future<void> init({required void Function(String route) onTap});

  /// The route of the notification that launched the app, if any.
  Future<String?> launchRoute();

  /// Asks for the permission to post notifications (Android 13+).
  Future<bool> requestPermission();

  /// Replaces every scheduled notification with [requests]. Snoozed ones
  /// stay unless a request covers the same thing on the same day.
  Future<void> replaceAll(List<NotificationRequest> requests);
}

const _initSettings = InitializationSettings(
  android: AndroidInitializationSettings('ic_notification'),
);

Future<void> _initTimeZone() async {
  tz_data.initializeTimeZones();
  try {
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
  } on Object {
    // Unknown zone name: keep UTC rather than lose the reminders.
  }
}

/// Runs in a background isolate when "Remind tomorrow" is tapped while
/// the app is closed.
@pragma('vm:entry-point')
Future<void> onBackgroundNotificationResponse(
  NotificationResponse response,
) async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initTimeZone();
  final plugin = FlutterLocalNotificationsPlugin();
  await plugin.initialize(settings: _initSettings);
  await _snooze(plugin, response);
}

Future<void> _snooze(
  FlutterLocalNotificationsPlugin plugin,
  NotificationResponse response,
) async {
  final request = NotificationRequest.decode(
    response.id ?? 0,
    response.payload,
  );
  if (request == null) return;
  final at = snoozeTime(request.at, DateTime.now());
  final pending = [
    for (final p in await plugin.pendingNotificationRequests())
      ?NotificationRequest.decode(p.id, p.payload),
  ];
  if (remindedOn(at, request.route, pending)) return;
  await _show(plugin, request.copyWith(id: snoozedId(at), at: at));
}

Future<void> _show(
  FlutterLocalNotificationsPlugin plugin,
  NotificationRequest request,
) async {
  final at = tz.TZDateTime(
    tz.local,
    request.at.year,
    request.at.month,
    request.at.day,
    request.at.hour,
    request.at.minute,
  );
  if (!at.isAfter(tz.TZDateTime.now(tz.local))) return;
  await plugin.zonedSchedule(
    id: request.id,
    scheduledDate: at,
    title: request.title,
    body: request.body,
    payload: request.encode(),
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
        actions: [
          for (final action in request.actions)
            AndroidNotificationAction(
              action.id,
              action.label,
              // Snoozing happens in the background; the rest open a
              // screen.
              showsUserInterface: !action.isSnooze,
            ),
        ],
      ),
    ),
  );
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
    await _initTimeZone();
    await _plugin.initialize(
      settings: _initSettings,
      onDidReceiveNotificationResponse: (response) async {
        if (_routeOf(response) case final route?) {
          onTap(route);
        } else if (response.actionId == NotificationAction.snoozeId) {
          await _snooze(_plugin, response);
        }
      },
      onDidReceiveBackgroundNotificationResponse:
          onBackgroundNotificationResponse,
    );
    _ready = true;
  }

  /// Where [response] leads: a bare route from earlier versions, or the
  /// tapped button's route. `null` for snoozing.
  static String? _routeOf(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null) return null;
    final request = NotificationRequest.decode(response.id ?? 0, payload);
    if (request == null) return payload.startsWith('/') ? payload : null;
    return request.routeFor(response.actionId);
  }

  @override
  Future<String?> launchRoute() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return switch (details.notificationResponse) {
      final response? => _routeOf(response),
      null => null,
    };
  }

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? true;

  @override
  Future<void> replaceAll(List<NotificationRequest> requests) async {
    if (!_ready) return;
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id >= snoozedIdBase) {
        final snoozed = NotificationRequest.decode(pending.id, pending.payload);
        if (snoozed != null &&
            !remindedOn(snoozed.at, snoozed.route, requests)) {
          continue;
        }
      }
      await _plugin.cancel(id: pending.id);
    }
    for (final request in requests) {
      await _show(_plugin, request);
    }
  }
}

@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) => LocalNotificationService();
