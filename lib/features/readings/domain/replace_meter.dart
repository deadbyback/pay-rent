import 'package:decimal/decimal.dart';
import 'package:pay_rent/core/transactions/transaction_runner.dart';
import 'package:pay_rent/features/meters/domain/meter.dart';
import 'package:pay_rent/features/meters/domain/meter_repository.dart';
import 'package:pay_rent/features/readings/domain/reading.dart';
import 'package:pay_rent/features/readings/domain/reading_repository.dart';
import 'package:pay_rent/features/tariffs/domain/charge_repository.dart';

/// Replaces a meter with a new one (FR-6). The old meter keeps its history
/// and takes no more readings; the new one starts from its own starting
/// value, so the swap never shows negative consumption. Per-unit charges
/// move to the new meter, and so does the supplier.
class ReplaceMeter {
  new(this._meters, this._readings, this._charges, this._transactions);

  final MeterRepository _meters;
  final ReadingRepository _readings;
  final ChargeRepository _charges;
  final TransactionRunner _transactions;

  /// [finalValue] is the old meter's last reading on [replacedAt], if the
  /// user took one. The new meter keeps the old one's type, unit and drum
  /// layout and the scheme in effect on [replacedAt].
  Future<Meter> call(
    Meter old, {
    required DateTime replacedAt,
    required Decimal initialValue,
    Decimal? initialValueNight,
    Decimal? finalValue,
    Decimal? finalValueNight,
    String? serial,
  }) => _transactions.run(() async {
    if (old.isReplaced) {
      throw StateError('Meter ${old.id} is already replaced');
    }
    if (finalValue != null) {
      await _readings.create(
        ReadingDraft(
          meterId: old.id,
          takenAt: replacedAt,
          value: finalValue,
          valueNight: finalValueNight,
        ),
      );
    }
    final replacement = await _meters.create(
      MeterDraft(
        propertyId: old.propertyId,
        type: old.type,
        unit: old.unit,
        digits: old.digits,
        fractionDigits: old.fractionDigits,
        installedAt: replacedAt,
        initialValue: initialValue,
        initialValueNight: initialValueNight,
        serial: serial,
        scheme: old.schemeAt(replacedAt),
      ),
    );
    await _meters.update(old.copyWith(replacedById: replacement.id));
    // The supplier and account stay with the place, not the device.
    if (old.supplier case final supplier?) {
      await _meters.update(replacement.copyWith(supplier: supplier));
    }
    // Tariffs follow the meter: the same utility is billed by the new one.
    await _charges.reassignMeter(old.id, replacement.id);
    return replacement;
  });
}
