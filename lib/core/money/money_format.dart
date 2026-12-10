import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';
import 'package:pay_rent/core/money/money.dart';

/// Formats [Money] for display according to the app locale.
///
/// en: `₴19,384.34`, uk/ru: `19 384,34 ₴` (narrow no-break spaces),
/// pl: `19 384,34 zł`.
class MoneyFormat {
  new(String locale, {this.currency = 'UAH'})
    : _format = NumberFormat.currency(
        locale: locale,
        name: currency,
        symbol: _symbols[currency] ?? currency,
        decimalDigits: 2,
      ),
      _priceFormat =
          NumberFormat.currency(
              locale: locale,
              name: currency,
              symbol: _symbols[currency] ?? currency,
            )
            ..minimumFractionDigits = 2
            ..maximumFractionDigits = 4;

  final String currency;

  /// The currency sign, such as `₴`.
  String get symbol => _symbols[currency] ?? currency;
  final NumberFormat _format;
  final NumberFormat _priceFormat;

  static const _symbols = {'UAH': '₴', 'PLN': 'zł', 'EUR': '€'};

  /// U+00A0 no-break space, which intl uses for grouping and before the
  /// symbol in uk/ru, is replaced with U+202F narrow no-break space as the
  /// design asks.
  String format(Money amount) =>
      _format.format(amount.minor / 100).replaceAll(' ', ' ');

  /// A tariff price, which can be finer than a kopiyka: `4,32 ₴` or
  /// `30,384 ₴`.
  String formatPrice(Decimal price) =>
      _priceFormat.format(price.toDouble()).replaceAll('\u00A0', '\u202F');
}
