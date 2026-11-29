import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'property.freezed.dart';

/// How the user relates to a property.
enum PropertyRole {
  /// Lives in their own home.
  own,

  /// Rents it and reports bills to a landlord.
  tenant,

  /// Rents it out.
  landlord,
}

/// A place the user pays for.
@freezed
abstract class Property with _$Property {
  const factory({
    required String id,
    required String name,
    required PropertyRole role,
    String? address,
    Decimal? areaM2,
    @Default(1) int residents,
    @Default('UAH') String currency,
  }) = _Property;
}

/// Fields needed to create a [Property]; the repository assigns the id.
@freezed
abstract class PropertyDraft with _$PropertyDraft {
  const factory({
    required String name,
    required PropertyRole role,
    String? address,
    Decimal? areaM2,
    @Default(1) int residents,
    @Default('UAH') String currency,
  }) = _PropertyDraft;
}
