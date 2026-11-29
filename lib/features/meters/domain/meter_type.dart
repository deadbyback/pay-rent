/// Kinds of meters the app knows about.
///
/// Stored by [dbName], so renaming an enum value never breaks old data.
enum MeterType {
  coldWater(dbName: 'cold_water', unit: 'm3', digits: 5, fractionDigits: 3),
  hotWater(dbName: 'hot_water', unit: 'm3', digits: 5, fractionDigits: 3),
  electricity(dbName: 'electricity', unit: 'kWh', digits: 5, fractionDigits: 0),
  gas(dbName: 'gas', unit: 'm3', digits: 5, fractionDigits: 3),
  heat(dbName: 'heat', unit: 'Gcal', digits: 5, fractionDigits: 3);

  new({
    required this.dbName,
    required this.unit,
    required this.digits,
    required this.fractionDigits,
  });

  final String dbName;

  /// Default unit of measure for a new meter of this type.
  final String unit;

  /// Default number of whole-number drums.
  final int digits;

  /// Default number of fractional drums.
  final int fractionDigits;

  /// Whether the meter can count day and night zones separately.
  bool get supportsZones => this == electricity;

  static MeterType fromDbName(String value) =>
      values.firstWhere((type) => type.dbName == value);
}
