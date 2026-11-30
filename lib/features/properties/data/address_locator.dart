import 'package:flutter/widgets.dart' show Locale;
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';
import 'package:pay_rent/features/properties/domain/found_address.dart';
import 'package:pay_rent/features/properties/domain/ua_region.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'address_locator.g.dart';

/// Why the phone's position is not available.
enum LocateFailure {
  /// Location is turned off in the system settings.
  serviceOff,

  /// The user said no to the permission prompt.
  denied,

  /// The user said "don't ask again"; only the app settings can change it.
  deniedForever,

  /// No fix in time, or the platform failed.
  unavailable,
}

/// The phone's position, or why there is none.
sealed class LocateResult {
  const new();
}

final class Located extends LocateResult {
  const new(this.point);

  final GeoPoint point;
}

final class NotLocated extends LocateResult {
  const new(this.failure);

  final LocateFailure failure;
}

/// Finds where the phone is and what address is at a point.
///
/// Nothing here runs on its own: both calls follow a tap. The position is
/// never stored; only the address the user accepts is.
abstract interface class AddressLocator {
  /// Asks for the location permission if needed, then for one fix.
  Future<LocateResult> locate();

  /// Opens the system screen where a "don't ask again" can be undone.
  Future<void> openSettings({required bool app});

  /// Reverse geocoding through the phone's built-in geocoder. `null` when
  /// the geocoder is missing, offline or found nothing.
  Future<FoundAddress?> addressAt(GeoPoint point);
}

/// [AddressLocator] on the platform's location service and geocoder
/// (Android's `Geocoder`: no API key, no extra account).
class PlatformAddressLocator implements AddressLocator {
  const new();

  static const _timeout = Duration(seconds: 20);

  @override
  Future<LocateResult> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const NotLocated(LocateFailure.serviceOff);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          return const NotLocated(LocateFailure.denied);
        case LocationPermission.deniedForever:
          return const NotLocated(LocateFailure.deniedForever);
        case LocationPermission.whileInUse ||
            LocationPermission.always ||
            LocationPermission.unableToDetermine:
          break;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeout),
      );
      return Located(GeoPoint(position.latitude, position.longitude));
    } on Exception {
      return const NotLocated(LocateFailure.unavailable);
    }
  }

  @override
  Future<void> openSettings({required bool app}) async {
    await (app
        ? Geolocator.openAppSettings()
        : Geolocator.openLocationSettings());
  }

  @override
  Future<FoundAddress?> addressAt(GeoPoint point) async {
    try {
      // Ukrainian names match the supplier directory and are what
      // official bills use.
      final geocoder = geo.Geocoding(locale: const Locale('uk', 'UA'));
      final placemarks = await geocoder
          .placemarkFromCoordinates(point.latitude, point.longitude)
          .timeout(_timeout);
      for (final p in placemarks) {
        final found = foundAddressFrom(
          country: p.isoCountryCode,
          adminArea: p.administrativeArea,
          locality: p.locality,
          thoroughfare: p.thoroughfare,
          subThoroughfare: p.subThoroughfare,
        );
        if (!found.isEmpty) return found;
      }
      return null;
    } on Exception {
      // Includes the timeout.
      return null;
    }
  }
}

/// Reads a geocoder's answer. Regions are recognised only in Ukraine.
FoundAddress foundAddressFrom({
  required String? country,
  required String? adminArea,
  required String? locality,
  required String? thoroughfare,
  required String? subThoroughfare,
}) {
  final inUkraine = country == null || country.toUpperCase() == 'UA';
  var region = inUkraine ? UaRegion.fromName(adminArea) : null;
  // Kyiv and Sevastopol are regions of their own; some geocoders leave the
  // administrative area empty for them.
  if (inUkraine && region == null) {
    final cityRegion = UaRegion.fromName(locality);
    if (cityRegion == UaRegion.kyivCity || cityRegion == UaRegion.sevastopol) {
      region = cityRegion;
    }
  }
  String? clean(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  final city = clean(locality) ?? (region == UaRegion.kyivCity ? 'Київ' : null);
  return FoundAddress(
    street: clean(thoroughfare),
    house: clean(subThoroughfare),
    city: city,
    region: region,
  );
}

@Riverpod(keepAlive: true)
AddressLocator addressLocator(Ref ref) => const PlatformAddressLocator();
