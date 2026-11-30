// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminders_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The current property's reminder of [type], or its defaults.

@ProviderFor(reminder)
final reminderProvider = ReminderFamily._();

/// The current property's reminder of [type], or its defaults.

final class ReminderProvider
    extends
        $FunctionalProvider<
          AsyncValue<Reminder?>,
          Reminder?,
          FutureOr<Reminder?>
        >
    with $FutureModifier<Reminder?>, $FutureProvider<Reminder?> {
  /// The current property's reminder of [type], or its defaults.
  ReminderProvider._({
    required ReminderFamily super.from,
    required ReminderType super.argument,
  }) : super(
         retry: null,
         name: r'reminderProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reminderHash();

  @override
  String toString() {
    return r'reminderProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Reminder?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Reminder?> create(Ref ref) {
    final argument = this.argument as ReminderType;
    return reminder(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ReminderProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reminderHash() => r'e11e39ac2f312d609d982b00b126e2f91628e8f4';

/// The current property's reminder of [type], or its defaults.

final class ReminderFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Reminder?>, ReminderType> {
  ReminderFamily._()
    : super(
        retry: null,
        name: r'reminderProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The current property's reminder of [type], or its defaults.

  ReminderProvider call(ReminderType type) =>
      ReminderProvider._(argument: type, from: this);

  @override
  String toString() => r'reminderProvider';
}

/// Stored reminders of the current property.

@ProviderFor(reminders)
final remindersProvider = RemindersProvider._();

/// Stored reminders of the current property.

final class RemindersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Reminder>>,
          List<Reminder>,
          Stream<List<Reminder>>
        >
    with $FutureModifier<List<Reminder>>, $StreamProvider<List<Reminder>> {
  /// Stored reminders of the current property.
  RemindersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remindersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remindersHash();

  @$internal
  @override
  $StreamProviderElement<List<Reminder>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Reminder>> create(Ref ref) {
    return reminders(ref);
  }
}

String _$remindersHash() => r'11a323a83ac49e3ec8571c431d4d2a4fcfa4dff9';

/// Notifications to schedule, rebuilt whenever reminders, readings,
/// submissions or bills change.

@ProviderFor(reminderPlan)
final reminderPlanProvider = ReminderPlanProvider._();

/// Notifications to schedule, rebuilt whenever reminders, readings,
/// submissions or bills change.

final class ReminderPlanProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PlannedNotification>>,
          List<PlannedNotification>,
          FutureOr<List<PlannedNotification>>
        >
    with
        $FutureModifier<List<PlannedNotification>>,
        $FutureProvider<List<PlannedNotification>> {
  /// Notifications to schedule, rebuilt whenever reminders, readings,
  /// submissions or bills change.
  ReminderPlanProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderPlanProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderPlanHash();

  @$internal
  @override
  $FutureProviderElement<List<PlannedNotification>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PlannedNotification>> create(Ref ref) {
    return reminderPlan(ref);
  }
}

String _$reminderPlanHash() => r'eb8ff7543ae6c35a8251339bc85b5ddd4387b3d8';
