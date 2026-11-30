import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder.freezed.dart';

/// What a reminder is about.
///
/// Stored by [dbName], so renaming an enum value never breaks old data.
enum ReminderType {
  /// Time to read the meters (FR-26).
  readings(dbName: 'readings'),

  /// The month's bill is due (FR-27).
  payment(dbName: 'payment'),

  /// A supplier takes readings now (FR-33). Days come from each meter's
  /// supplier window, so [Reminder.dayOfMonth] is not used.
  submission(dbName: 'submission');

  new({required this.dbName});

  final String dbName;

  static ReminderType fromDbName(String value) =>
      values.firstWhere((type) => type.dbName == value);
}

/// A monthly reminder of a property.
@freezed
abstract class Reminder with _$Reminder {
  const factory({
    required String propertyId,
    required ReminderType type,

    /// 1–[maxDay]: the day to read meters, or the day a month's bill is
    /// due in the following month.
    required int dayOfMonth,

    /// Local time of day in minutes after midnight.
    required int timeMinutes,
    required bool enabled,
    String? id,
  }) = _Reminder;

  /// Off until the user turns it on, at 9:00 as in docs/DESIGN.md.
  factory defaults(String propertyId, ReminderType type) => Reminder(
    propertyId: propertyId,
    type: type,
    dayOfMonth: switch (type) {
      ReminderType.readings => 25,
      ReminderType.payment => 10,
      ReminderType.submission => 1,
    },
    timeMinutes: 9 * 60,
    enabled: false,
  );

  /// Days that exist in every month.
  static const maxDay = 28;
}
