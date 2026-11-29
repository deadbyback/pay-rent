import 'package:intl/intl.dart';
import 'package:pay_rent/core/money/money.dart';

/// Formats [Money] for display according to the app locale.
///
/// en: `₴19,384.34`, uk/ru: `19 384,34 ₴` (narrow no-break spaces).
class MoneyFormat {
  new(String locale, {this.currency = 'UAH'})
    : _format = NumberFormat.currency(
        locale: locale,
        name: currency,
        symbol: _symbols[currency] ?? currency,
        decimalDigits: 2,
      );

  final String currency;
  final NumberFormat _format;

  static const _symbols = {'UAH': '₴'};

  /// U+00A0 no-break space, which intl uses for grouping and before the
  /// symbol in uk/ru, is replaced with U+202F narrow no-break space as the
  /// design asks.
  String format(Money amount) =>
      _format.format(amount.minor / 100).replaceAll(' ', ' ');
}
