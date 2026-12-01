import 'package:flutter_test/flutter_test.dart';
import 'package:pay_rent/features/reminders/data/notification_service.dart';

void main() {
  final request = NotificationRequest(
    id: 3,
    at: DateTime(2026, 12, 8, 9),
    title: 'November 2026 bill: ₴12,000.00',
    body: 'Due on Dec 10',
    channel: NotificationChannel.payments,
    channelName: 'Payments',
    route: '/bills/2026-11',
    actions: const [
      NotificationAction.open(
        id: 'pay',
        label: 'Mark as paid',
        route: '/bills/2026-11?pay=1',
      ),
      NotificationAction.snooze(label: 'Remind tomorrow'),
    ],
  );

  test('the payload brings back the whole notification', () {
    final back = NotificationRequest.decode(7, request.encode())!;
    expect(back.id, 7);
    expect(back.at, request.at);
    expect(back.title, request.title);
    expect(back.body, request.body);
    expect(back.channel, NotificationChannel.payments);
    expect(back.channelName, 'Payments');
    expect(back.route, '/bills/2026-11');
    expect(
      [for (final a in back.actions) (a.id, a.label, a.route, a.isSnooze)],
      [
        ('pay', 'Mark as paid', '/bills/2026-11?pay=1', false),
        ('snooze', 'Remind tomorrow', null, true),
      ],
    );
  });

  test('a bare route from an earlier version is no request', () {
    expect(NotificationRequest.decode(1, '/bills/2026-11'), isNull);
    expect(NotificationRequest.decode(1, null), isNull);
    expect(NotificationRequest.decode(1, '{broken'), isNull);
  });

  test('a tap opens the notification route, a button its own', () {
    expect(request.routeFor(null), '/bills/2026-11');
    expect(request.routeFor(''), '/bills/2026-11');
    expect(request.routeFor('pay'), '/bills/2026-11?pay=1');
    expect(request.routeFor('snooze'), isNull);
    expect(request.routeFor('unknown'), '/bills/2026-11');
  });

  test('a snoozed notification comes back tomorrow at its time', () {
    expect(
      snoozeTime(request.at, DateTime(2026, 12, 31, 18, 40)),
      DateTime(2027, 1, 1, 9),
    );
  });

  test('snoozed ids are one per day and above planned ones', () {
    final a = snoozedId(DateTime(2026, 12, 9, 9));
    expect(a, greaterThanOrEqualTo(snoozedIdBase));
    expect(snoozedId(DateTime(2026, 12, 9, 21)), a);
    expect(snoozedId(DateTime(2026, 12, 10)), a + 1);
  });

  test('no snooze when the same reminder already comes that day', () {
    final tomorrow = request.copyWith(at: DateTime(2026, 12, 9, 9));
    expect(
      remindedOn(DateTime(2026, 12, 9, 9), request.route, [tomorrow]),
      isTrue,
    );
    expect(
      remindedOn(DateTime(2026, 12, 10, 9), request.route, [tomorrow]),
      isFalse,
    );
    expect(remindedOn(DateTime(2026, 12, 9, 9), '/month', [tomorrow]), isFalse);
  });
}
