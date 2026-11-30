import 'package:pay_rent/features/meters/domain/meter_type.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:pay_rent/features/suppliers/domain/submission_window.dart';

/// How a supplier takes readings. Ordered from the quickest to use.
enum ChannelKind {
  telegram,
  viber,
  app,
  webForm,
  cabinet,
  phone,

  /// A link the user typed in.
  other;

  static ChannelKind fromName(String value) =>
      values.firstWhere((k) => k.name == value, orElse: () => other);
}

/// One place to send readings to: a bot, a form, an app or a number.
class SupplierChannel {
  const new({required this.kind, required this.uri});

  final ChannelKind kind;

  /// `https://…` for bots, forms, cabinets and store pages; `tel:…` for
  /// phone lines.
  final Uri uri;

  /// A channel the user typed in: an `https://` link or a phone number.
  /// `null` when it is neither.
  static SupplierChannel? custom(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;
    final phone = value.replaceAll(RegExp(r'[\s()\-]'), '');
    if (RegExp(r'^\+?\d{5,15}$').hasMatch(phone)) {
      return SupplierChannel(
        kind: ChannelKind.phone,
        uri: Uri(scheme: 'tel', path: phone),
      );
    }
    final link = Uri.tryParse(value.contains('://') ? value : 'https://$value');
    if (link == null ||
        !{'http', 'https'}.contains(link.scheme) ||
        !link.host.contains('.')) {
      return null;
    }
    final host = link.host.toLowerCase();
    return SupplierChannel(
      kind: host == 't.me'
          ? ChannelKind.telegram
          : host.contains('viber')
          ? ChannelKind.viber
          : ChannelKind.other,
      uri: link,
    );
  }
}

/// A utility company that takes meter readings, from the bundled
/// directory (assets/suppliers/ua.json).
class Supplier {
  const new({
    required this.id,
    required this.names,
    required this.meterTypes,
    required this.window,
    required this.channels,
    required this.regions,
    this.accountDigits,
    this.coverage,
  });

  /// Stable id kept on meters, like `gas.grmu`.
  final String id;

  /// Name by language code; `uk` is always there.
  final Map<String, String> names;

  final Set<MeterType> meterTypes;
  final SubmissionWindow window;

  /// Quickest first.
  final List<SupplierChannel> channels;

  /// Where it operates, in Ukrainian, for display.
  final String regions;

  /// Length of the account number, when the supplier has one format.
  final int? accountDigits;

  /// Where it operates, for matching a property's region. `null` when the
  /// directory does not say.
  final SupplierCoverage? coverage;

  /// Whether the supplier likely serves [area]. `false` when either is
  /// unknown.
  bool serves(PropertyArea area) => coverage?.serves(area) ?? false;

  String nameIn(String languageCode) =>
      names[languageCode] ?? names['en'] ?? names['uk']!;
}

/// Regions (ISO 3166-2:UA codes) and settlements a supplier serves.
class SupplierCoverage {
  const new({
    this.allRegions = false,
    this.regions = const {},
    this.cities = const {},
    this.exceptRegions = const {},
    this.exceptCities = const {},
  });

  /// Reads the directory's `coverage` object.
  factory fromJson(Map<String, dynamic> json) {
    Set<String> strings(String key) => {
      for (final v in json[key] as List<dynamic>? ?? const []) v as String,
    };
    return SupplierCoverage(
      allRegions: json['allRegions'] as bool? ?? false,
      regions: strings('regions'),
      cities: {for (final c in strings('cities')) normalizeCity(c)},
      exceptRegions: strings('exceptRegions'),
      exceptCities: {for (final c in strings('exceptCities')) normalizeCity(c)},
    );
  }

  /// Serves every region except [exceptRegions] and [exceptCities].
  final bool allRegions;
  final Set<String> regions;

  /// Settlements served outside [regions], by Ukrainian name.
  final Set<String> cities;
  final Set<String> exceptRegions;
  final Set<String> exceptCities;

  bool serves(PropertyArea area) {
    final region = area.region?.code;
    final city = area.city == null ? null : normalizeCity(area.city!);
    if (city != null && exceptCities.contains(city)) return false;
    if (region != null && exceptRegions.contains(region)) return false;
    if (city != null && cities.contains(city)) return true;
    if (region == null) return false;
    return allRegions || regions.contains(region);
  }

  /// `м. Київ`, `місто Київ` and `київ` are the same place.
  static String normalizeCity(String name) => name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp("['’ʼ`]"), '')
      .replaceFirst(RegExp(r'^(м\.|місто|г\.|город|смт\.?|с\.|село)\s*'), '');
}
