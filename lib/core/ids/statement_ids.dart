import 'package:uuid/uuid.dart';

/// Ids of month statements.
///
/// A statement is identified by its property and month, so two devices
/// that open the same month offline create the same row, and sync merges
/// them instead of keeping two bills (BACKEND.md §7.5).
abstract final class StatementIds {
  /// UUID v5 namespace of statement ids. The server derives the same ids;
  /// never change it.
  static const namespace = '7c406aa1-214b-4acb-abfa-2ce37257ba93';

  /// UUID v5 of `<property id>/<YYYY-MM>`.
  static String of(String propertyId, String period) =>
      const Uuid().v5(namespace, '${propertyId.toLowerCase()}/$period');
}
