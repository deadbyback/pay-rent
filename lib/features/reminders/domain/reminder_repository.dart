import 'package:pay_rent/features/reminders/domain/reminder.dart';

abstract interface class ReminderRepository {
  /// Stored reminders of a property; at most one of each type.
  Stream<List<Reminder>> watchByProperty(String propertyId);

  /// Creates or updates the property's reminder of [Reminder.type].
  Future<void> save(Reminder reminder);
}
