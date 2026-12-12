/// How a column travels between the phone and the server.
enum SyncKind {
  /// A UUID or free text: the string as it is.
  text,
  integer,

  /// A decimal number, kept as a string on both sides.
  decimal,

  /// A moment: UTC ISO-8601 with milliseconds on the wire.
  time,
  boolean,
}

/// A column of a synchronizable table.
class SyncColumn {
  const new(this.name, this.kind, {this.nullable = false});

  final String name;
  final SyncKind kind;
  final bool nullable;
}

/// A synchronizable table as the API's row schema describes it. Every row
/// also has `id`, `created_at`, `updated_at` and `deleted_at`.
///
/// Keep in step with `api/openapi.yaml` (`*Row`); a test compares them.
class SyncTable {
  const new(this.name, this.columns, {this.localDefaults = const {}});

  final String name;

  /// The columns on the wire, without the four shared ones.
  final List<SyncColumn> columns;

  /// Columns only this phone has, with the value a row received from the
  /// server starts with (a photo's file path).
  final Map<String, Object> localDefaults;

  /// Columns that point at a photo.
  Iterable<String> get photoColumns => columns
      .where((c) => c.name == 'photo_id' || c.name == 'initial_photo_id')
      .map((c) => c.name);
}

const SyncKind _t = SyncKind.text;
const SyncKind _i = SyncKind.integer;
const SyncKind _d = SyncKind.decimal;
const SyncKind _ts = SyncKind.time;
const SyncKind _b = SyncKind.boolean;

/// Parents before children, the order rows are pushed and applied in.
const syncTables = [
  SyncTable('properties', [
    SyncColumn('name', _t),
    SyncColumn('address', _t, nullable: true),
    SyncColumn('region_code', _t, nullable: true),
    SyncColumn('city', _t, nullable: true),
    SyncColumn('area_m2', _d, nullable: true),
    SyncColumn('residents', _i),
    SyncColumn('currency', _t),
    SyncColumn('role', _t),
  ]),
  SyncTable(
    'photos',
    [SyncColumn('sha256', _t), SyncColumn('taken_at', _ts)],
    // The file itself is not synchronized yet: a photo that came from the
    // server has no file here.
    localDefaults: {'path': ''},
  ),
  SyncTable('meters', [
    SyncColumn('property_id', _t),
    SyncColumn('type', _t),
    SyncColumn('unit', _t),
    SyncColumn('serial', _t, nullable: true),
    SyncColumn('digits', _i),
    SyncColumn('fraction_digits', _i),
    SyncColumn('installed_at', _ts),
    SyncColumn('initial_value', _d),
    SyncColumn('initial_value_night', _d, nullable: true),
    SyncColumn('initial_photo_id', _t, nullable: true),
    SyncColumn('replaced_by_id', _t, nullable: true),
    SyncColumn('supplier_id', _t, nullable: true),
    SyncColumn('supplier_name', _t, nullable: true),
    SyncColumn('supplier_account', _t, nullable: true),
    SyncColumn('supplier_link', _t, nullable: true),
    SyncColumn('submit_from_day', _i, nullable: true),
    SyncColumn('submit_to_day', _i, nullable: true),
  ]),
  SyncTable('meter_schemes', [
    SyncColumn('meter_id', _t),
    SyncColumn('scheme', _t),
    SyncColumn('valid_from', _ts),
  ]),
  SyncTable('readings', [
    SyncColumn('meter_id', _t),
    SyncColumn('taken_at', _ts),
    SyncColumn('value', _d),
    SyncColumn('value_night', _d, nullable: true),
    SyncColumn('source', _t),
    SyncColumn('photo_id', _t, nullable: true),
    SyncColumn('note', _t, nullable: true),
  ]),
  SyncTable('charges', [
    SyncColumn('property_id', _t),
    SyncColumn('kind', _t),
    SyncColumn('meter_id', _t, nullable: true),
    SyncColumn('zone', _t),
    SyncColumn('title', _t),
    SyncColumn('annual_capacity', _d, nullable: true),
    SyncColumn('active_months', _i),
  ]),
  SyncTable('tariff_rates', [
    SyncColumn('charge_id', _t),
    SyncColumn('price', _d),
    SyncColumn('valid_from', _ts),
  ]),
  SyncTable('statements', [
    SyncColumn('property_id', _t),
    SyncColumn('period', _t),
    SyncColumn('status', _t),
    SyncColumn('total_minor', _i, nullable: true),
    SyncColumn('closed_at', _ts, nullable: true),
  ]),
  SyncTable('statement_lines', [
    SyncColumn('statement_id', _t),
    SyncColumn('charge_id', _t),
    SyncColumn('position', _i),
    SyncColumn('title', _t),
    SyncColumn('kind', _t),
    SyncColumn('unit', _t),
    SyncColumn('meter_id', _t, nullable: true),
    SyncColumn('quantity', _d, nullable: true),
    SyncColumn('unit_price', _d, nullable: true),
    SyncColumn('amount_minor', _i, nullable: true),
    SyncColumn('prev_value', _d, nullable: true),
    SyncColumn('curr_value', _d, nullable: true),
    SyncColumn('prev_reading_id', _t, nullable: true),
    SyncColumn('curr_reading_id', _t, nullable: true),
    SyncColumn('adjustment_minor', _i),
    SyncColumn('comment', _t, nullable: true),
  ]),
  SyncTable('payments', [
    SyncColumn('statement_id', _t),
    SyncColumn('paid_at', _ts),
    SyncColumn('amount_minor', _i),
    SyncColumn('note', _t, nullable: true),
  ]),
  SyncTable('reminders', [
    SyncColumn('property_id', _t),
    SyncColumn('type', _t),
    SyncColumn('day_of_month', _i),
    SyncColumn('time_minutes', _i),
    SyncColumn('enabled', _b),
  ]),
  SyncTable('submissions', [
    SyncColumn('meter_id', _t),
    SyncColumn('reading_id', _t),
    SyncColumn('submitted_at', _ts),
    SyncColumn('channel', _t, nullable: true),
    SyncColumn('confirmation', _t, nullable: true),
    SyncColumn('photo_id', _t, nullable: true),
  ]),
];

/// Looks a synchronizable table up by name.
SyncTable? syncTableNamed(String name) {
  for (final table in syncTables) {
    if (table.name == name) return table;
  }
  return null;
}
