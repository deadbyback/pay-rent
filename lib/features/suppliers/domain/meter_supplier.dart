import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';
import 'package:pay_rent/features/suppliers/domain/supplier.dart';

part 'meter_supplier.freezed.dart';

/// Who takes a meter's readings, and how (FR-31).
///
/// Either a supplier from the directory ([supplierId]) or one the user
/// named, with a link of their own.
@freezed
abstract class MeterSupplier with _$MeterSupplier {
  const factory({
    required SubmissionWindow window,
    String? supplierId,

    /// The user's name for a supplier not in the directory.
    String? name,

    /// Personal account number, as on the bill.
    String? account,

    /// A bot, form or phone number the user added: an `https://` link or
    /// a phone number.
    String? link,
  }) = _MeterSupplier;

  const new _();

  /// Channels to offer: the directory's, then the user's own link.
  List<SupplierChannel> channels(Supplier? known) => [
    ...?known?.channels,
    if (link case final text?) ?SupplierChannel.custom(text),
  ];
}
