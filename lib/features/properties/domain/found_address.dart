import 'package:pay_rent/features/properties/domain/ua_region.dart';

/// A point on the map, in degrees.
class GeoPoint {
  const new(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

/// What reverse geocoding found at a point. Any part can be missing.
class FoundAddress {
  const new({this.street, this.house, this.city, this.region});

  /// Street with its kind, like `вулиця Хрещатик`.
  final String? street;

  /// House number, like `22` or `14А`.
  final String? house;

  /// Settlement: city, town or village.
  final String? city;

  final UaRegion? region;

  /// `вулиця Хрещатик, 22, Київ`. The apartment number is left for the user
  /// to add: no geocoder knows it. Empty when nothing was found.
  String get line => [
    if (_present(street)) street!.trim(),
    if (_present(street) && _present(house)) house!.trim(),
    if (_present(city)) city!.trim(),
  ].join(', ');

  bool get isEmpty => line.isEmpty && region == null;

  PropertyArea get area => PropertyArea(region: region, city: city?.trim());

  static bool _present(String? s) => s != null && s.trim().isNotEmpty;
}
