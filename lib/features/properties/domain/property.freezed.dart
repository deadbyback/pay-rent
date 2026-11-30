// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'property.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Property {

 String get id; String get name; PropertyRole get role; String? get address;/// Region and settlement, set when the address is found on the map or
/// the region is picked; used to suggest suppliers.
 UaRegion? get region; String? get city; Decimal? get areaM2; int get residents; String get currency;
/// Create a copy of Property
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PropertyCopyWith<Property> get copyWith => _$PropertyCopyWithImpl<Property>(this as Property, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Property;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Property&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.areaM2, _this.areaM2) || other.areaM2 == _this.areaM2)&&(identical(other.residents, _this.residents) || other.residents == _this.residents)&&(identical(other.currency, _this.currency) || other.currency == _this.currency));
}


@override
int get hashCode {
  final _this = this as Property;
  return Object.hash(runtimeType,_this.id,_this.name,_this.role,_this.address,_this.region,_this.city,_this.areaM2,_this.residents,_this.currency);
}

@override
String toString() {
  final _this = this as Property;
  return 'Property(id: ${_this.id}, name: ${_this.name}, role: ${_this.role}, address: ${_this.address}, region: ${_this.region}, city: ${_this.city}, areaM2: ${_this.areaM2}, residents: ${_this.residents}, currency: ${_this.currency})';
}


}

/// @nodoc
abstract mixin class $PropertyCopyWith<$Res>  {
  factory $PropertyCopyWith(Property value, $Res Function(Property) _then) = _$PropertyCopyWithImpl;
@useResult
$Res call({
 String id, String name, PropertyRole role, String? address, UaRegion? region, String? city, Decimal? areaM2, int residents, String currency
});




}
/// @nodoc
class _$PropertyCopyWithImpl<$Res>
    implements $PropertyCopyWith<$Res> {
  _$PropertyCopyWithImpl(this._self, this._then);

  final Property _self;
  final $Res Function(Property) _then;

/// Create a copy of Property
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? role = null,Object? address = freezed,Object? region = freezed,Object? city = freezed,Object? areaM2 = freezed,Object? residents = null,Object? currency = null,}) {
  return _then(Property(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as PropertyRole,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as UaRegion?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,areaM2: freezed == areaM2 ? _self.areaM2 : areaM2 // ignore: cast_nullable_to_non_nullable
as Decimal?,residents: null == residents ? _self.residents : residents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Property].
extension PropertyPatterns on Property {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Property value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Property() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Property value)  $default,){
final _that = this;
switch (_that) {
case _Property():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Property value)?  $default,){
final _that = this;
switch (_that) {
case _Property() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  PropertyRole role,  String? address,  UaRegion? region,  String? city,  Decimal? areaM2,  int residents,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Property() when $default != null:
return $default(_that.id,_that.name,_that.role,_that.address,_that.region,_that.city,_that.areaM2,_that.residents,_that.currency);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  PropertyRole role,  String? address,  UaRegion? region,  String? city,  Decimal? areaM2,  int residents,  String currency)  $default,) {final _that = this;
switch (_that) {
case _Property():
return $default(_that.id,_that.name,_that.role,_that.address,_that.region,_that.city,_that.areaM2,_that.residents,_that.currency);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  PropertyRole role,  String? address,  UaRegion? region,  String? city,  Decimal? areaM2,  int residents,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _Property() when $default != null:
return $default(_that.id,_that.name,_that.role,_that.address,_that.region,_that.city,_that.areaM2,_that.residents,_that.currency);case _:
  return null;

}
}

}

/// @nodoc


class _Property implements Property {
  const _Property({required this.id, required this.name, required this.role, this.address, this.region, this.city, this.areaM2, this.residents = 1, this.currency = 'UAH'});
  

@override final  String id;
@override final  String name;
@override final  PropertyRole role;
@override final  String? address;
/// Region and settlement, set when the address is found on the map or
/// the region is picked; used to suggest suppliers.
@override final  UaRegion? region;
@override final  String? city;
@override final  Decimal? areaM2;
@override@JsonKey() final  int residents;
@override@JsonKey() final  String currency;

/// Create a copy of Property
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PropertyCopyWith<_Property> get copyWith => __$PropertyCopyWithImpl<_Property>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Property&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.role, role) || other.role == role)&&(identical(other.address, address) || other.address == address)&&(identical(other.region, region) || other.region == region)&&(identical(other.city, city) || other.city == city)&&(identical(other.areaM2, areaM2) || other.areaM2 == areaM2)&&(identical(other.residents, residents) || other.residents == residents)&&(identical(other.currency, currency) || other.currency == currency));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,role,address,region,city,areaM2,residents,currency);
}

@override
String toString() {
    return 'Property(id: $id, name: $name, role: $role, address: $address, region: $region, city: $city, areaM2: $areaM2, residents: $residents, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$PropertyCopyWith<$Res> implements $PropertyCopyWith<$Res> {
  factory _$PropertyCopyWith(_Property value, $Res Function(_Property) _then) = __$PropertyCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, PropertyRole role, String? address, UaRegion? region, String? city, Decimal? areaM2, int residents, String currency
});




}
/// @nodoc
class __$PropertyCopyWithImpl<$Res>
    implements _$PropertyCopyWith<$Res> {
  __$PropertyCopyWithImpl(this._self, this._then);

  final _Property _self;
  final $Res Function(_Property) _then;

/// Create a copy of Property
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? role = null,Object? address = freezed,Object? region = freezed,Object? city = freezed,Object? areaM2 = freezed,Object? residents = null,Object? currency = null,}) {
  return _then(_Property(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as PropertyRole,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as UaRegion?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,areaM2: freezed == areaM2 ? _self.areaM2 : areaM2 // ignore: cast_nullable_to_non_nullable
as Decimal?,residents: null == residents ? _self.residents : residents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PropertyDraft {

 String get name; PropertyRole get role; String? get address;/// Region and settlement, set when the address is found on the map or
/// the region is picked; used to suggest suppliers.
 UaRegion? get region; String? get city; Decimal? get areaM2; int get residents; String get currency;
/// Create a copy of PropertyDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PropertyDraftCopyWith<PropertyDraft> get copyWith => _$PropertyDraftCopyWithImpl<PropertyDraft>(this as PropertyDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PropertyDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PropertyDraft&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.areaM2, _this.areaM2) || other.areaM2 == _this.areaM2)&&(identical(other.residents, _this.residents) || other.residents == _this.residents)&&(identical(other.currency, _this.currency) || other.currency == _this.currency));
}


@override
int get hashCode {
  final _this = this as PropertyDraft;
  return Object.hash(runtimeType,_this.name,_this.role,_this.address,_this.region,_this.city,_this.areaM2,_this.residents,_this.currency);
}

@override
String toString() {
  final _this = this as PropertyDraft;
  return 'PropertyDraft(name: ${_this.name}, role: ${_this.role}, address: ${_this.address}, region: ${_this.region}, city: ${_this.city}, areaM2: ${_this.areaM2}, residents: ${_this.residents}, currency: ${_this.currency})';
}


}

/// @nodoc
abstract mixin class $PropertyDraftCopyWith<$Res>  {
  factory $PropertyDraftCopyWith(PropertyDraft value, $Res Function(PropertyDraft) _then) = _$PropertyDraftCopyWithImpl;
@useResult
$Res call({
 String name, PropertyRole role, String? address, UaRegion? region, String? city, Decimal? areaM2, int residents, String currency
});




}
/// @nodoc
class _$PropertyDraftCopyWithImpl<$Res>
    implements $PropertyDraftCopyWith<$Res> {
  _$PropertyDraftCopyWithImpl(this._self, this._then);

  final PropertyDraft _self;
  final $Res Function(PropertyDraft) _then;

/// Create a copy of PropertyDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? role = null,Object? address = freezed,Object? region = freezed,Object? city = freezed,Object? areaM2 = freezed,Object? residents = null,Object? currency = null,}) {
  return _then(PropertyDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as PropertyRole,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as UaRegion?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,areaM2: freezed == areaM2 ? _self.areaM2 : areaM2 // ignore: cast_nullable_to_non_nullable
as Decimal?,residents: null == residents ? _self.residents : residents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PropertyDraft].
extension PropertyDraftPatterns on PropertyDraft {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PropertyDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PropertyDraft() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PropertyDraft value)  $default,){
final _that = this;
switch (_that) {
case _PropertyDraft():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PropertyDraft value)?  $default,){
final _that = this;
switch (_that) {
case _PropertyDraft() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  PropertyRole role,  String? address,  UaRegion? region,  String? city,  Decimal? areaM2,  int residents,  String currency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PropertyDraft() when $default != null:
return $default(_that.name,_that.role,_that.address,_that.region,_that.city,_that.areaM2,_that.residents,_that.currency);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  PropertyRole role,  String? address,  UaRegion? region,  String? city,  Decimal? areaM2,  int residents,  String currency)  $default,) {final _that = this;
switch (_that) {
case _PropertyDraft():
return $default(_that.name,_that.role,_that.address,_that.region,_that.city,_that.areaM2,_that.residents,_that.currency);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  PropertyRole role,  String? address,  UaRegion? region,  String? city,  Decimal? areaM2,  int residents,  String currency)?  $default,) {final _that = this;
switch (_that) {
case _PropertyDraft() when $default != null:
return $default(_that.name,_that.role,_that.address,_that.region,_that.city,_that.areaM2,_that.residents,_that.currency);case _:
  return null;

}
}

}

/// @nodoc


class _PropertyDraft implements PropertyDraft {
  const _PropertyDraft({required this.name, required this.role, this.address, this.region, this.city, this.areaM2, this.residents = 1, this.currency = 'UAH'});
  

@override final  String name;
@override final  PropertyRole role;
@override final  String? address;
/// Region and settlement, set when the address is found on the map or
/// the region is picked; used to suggest suppliers.
@override final  UaRegion? region;
@override final  String? city;
@override final  Decimal? areaM2;
@override@JsonKey() final  int residents;
@override@JsonKey() final  String currency;

/// Create a copy of PropertyDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PropertyDraftCopyWith<_PropertyDraft> get copyWith => __$PropertyDraftCopyWithImpl<_PropertyDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PropertyDraft&&(identical(other.name, name) || other.name == name)&&(identical(other.role, role) || other.role == role)&&(identical(other.address, address) || other.address == address)&&(identical(other.region, region) || other.region == region)&&(identical(other.city, city) || other.city == city)&&(identical(other.areaM2, areaM2) || other.areaM2 == areaM2)&&(identical(other.residents, residents) || other.residents == residents)&&(identical(other.currency, currency) || other.currency == currency));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,role,address,region,city,areaM2,residents,currency);
}

@override
String toString() {
    return 'PropertyDraft(name: $name, role: $role, address: $address, region: $region, city: $city, areaM2: $areaM2, residents: $residents, currency: $currency)';
}


}

/// @nodoc
abstract mixin class _$PropertyDraftCopyWith<$Res> implements $PropertyDraftCopyWith<$Res> {
  factory _$PropertyDraftCopyWith(_PropertyDraft value, $Res Function(_PropertyDraft) _then) = __$PropertyDraftCopyWithImpl;
@override @useResult
$Res call({
 String name, PropertyRole role, String? address, UaRegion? region, String? city, Decimal? areaM2, int residents, String currency
});




}
/// @nodoc
class __$PropertyDraftCopyWithImpl<$Res>
    implements _$PropertyDraftCopyWith<$Res> {
  __$PropertyDraftCopyWithImpl(this._self, this._then);

  final _PropertyDraft _self;
  final $Res Function(_PropertyDraft) _then;

/// Create a copy of PropertyDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? role = null,Object? address = freezed,Object? region = freezed,Object? city = freezed,Object? areaM2 = freezed,Object? residents = null,Object? currency = null,}) {
  return _then(_PropertyDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as PropertyRole,address: freezed == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String?,region: freezed == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as UaRegion?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,areaM2: freezed == areaM2 ? _self.areaM2 : areaM2 // ignore: cast_nullable_to_non_nullable
as Decimal?,residents: null == residents ? _self.residents : residents // ignore: cast_nullable_to_non_nullable
as int,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
