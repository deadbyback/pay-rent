/// An amount of money in minor units (kopiykas for UAH).
///
/// Money is never stored or computed as a floating point number. Rounding
/// to minor units happens once, where a price is multiplied by a quantity.
extension type const Money._(int minor) {
  const new minor(int minor) : this._(minor);

  static const Money zero = Money._(0);

  Money operator +(Money other) => Money._(minor + other.minor);

  Money operator -(Money other) => Money._(minor - other.minor);

  Money operator -() => Money._(-minor);

  Money operator *(int factor) => Money._(minor * factor);

  bool operator <(Money other) => minor < other.minor;

  bool operator >(Money other) => minor > other.minor;

  bool get isNegative => minor < 0;

  bool get isZero => minor == 0;

  /// Sum of [amounts], or [zero] for an empty iterable.
  static Money sum(Iterable<Money> amounts) =>
      amounts.fold(zero, (total, amount) => total + amount);
}
