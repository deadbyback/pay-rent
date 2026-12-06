// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Meter {

 String get id; String get propertyId; MeterType get type; String get unit; int get digits; int get fractionDigits; DateTime get installedAt; Decimal get initialValue; Decimal? get initialValueNight;/// A photo showing [initialValue] on the meter, as proof.
 String? get initialPhotoId; String? get serial; String? get replacedById;/// Who takes this meter's readings, if the user set it up.
 MeterSupplier? get supplier;/// Zone scheme history, oldest first. Empty for meters without zones.
 List<MeterSchemeChange> get schemes;
/// Create a copy of Meter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeterCopyWith<Meter> get copyWith => _$MeterCopyWithImpl<Meter>(this as Meter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Meter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Meter&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.propertyId, _this.propertyId) || other.propertyId == _this.propertyId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.digits, _this.digits) || other.digits == _this.digits)&&(identical(other.fractionDigits, _this.fractionDigits) || other.fractionDigits == _this.fractionDigits)&&(identical(other.installedAt, _this.installedAt) || other.installedAt == _this.installedAt)&&(identical(other.initialValue, _this.initialValue) || other.initialValue == _this.initialValue)&&(identical(other.initialValueNight, _this.initialValueNight) || other.initialValueNight == _this.initialValueNight)&&(identical(other.initialPhotoId, _this.initialPhotoId) || other.initialPhotoId == _this.initialPhotoId)&&(identical(other.serial, _this.serial) || other.serial == _this.serial)&&(identical(other.replacedById, _this.replacedById) || other.replacedById == _this.replacedById)&&(identical(other.supplier, _this.supplier) || other.supplier == _this.supplier)&&const DeepCollectionEquality().equals(other.schemes, _this.schemes));
}


@override
int get hashCode {
  final _this = this as Meter;
  return Object.hash(runtimeType,_this.id,_this.propertyId,_this.type,_this.unit,_this.digits,_this.fractionDigits,_this.installedAt,_this.initialValue,_this.initialValueNight,_this.initialPhotoId,_this.serial,_this.replacedById,_this.supplier,const DeepCollectionEquality().hash(_this.schemes));
}

@override
String toString() {
  final _this = this as Meter;
  return 'Meter(id: ${_this.id}, propertyId: ${_this.propertyId}, type: ${_this.type}, unit: ${_this.unit}, digits: ${_this.digits}, fractionDigits: ${_this.fractionDigits}, installedAt: ${_this.installedAt}, initialValue: ${_this.initialValue}, initialValueNight: ${_this.initialValueNight}, initialPhotoId: ${_this.initialPhotoId}, serial: ${_this.serial}, replacedById: ${_this.replacedById}, supplier: ${_this.supplier}, schemes: ${_this.schemes})';
}


}

/// @nodoc
abstract mixin class $MeterCopyWith<$Res>  {
  factory $MeterCopyWith(Meter value, $Res Function(Meter) _then) = _$MeterCopyWithImpl;
@useResult
$Res call({
 String id, String propertyId, MeterType type, String unit, int digits, int fractionDigits, DateTime installedAt, Decimal initialValue, Decimal? initialValueNight, String? initialPhotoId, String? serial, String? replacedById, MeterSupplier? supplier, List<MeterSchemeChange> schemes
});


$MeterSupplierCopyWith<$Res>? get supplier;

}
/// @nodoc
class _$MeterCopyWithImpl<$Res>
    implements $MeterCopyWith<$Res> {
  _$MeterCopyWithImpl(this._self, this._then);

  final Meter _self;
  final $Res Function(Meter) _then;

/// Create a copy of Meter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? propertyId = null,Object? type = null,Object? unit = null,Object? digits = null,Object? fractionDigits = null,Object? installedAt = null,Object? initialValue = null,Object? initialValueNight = freezed,Object? initialPhotoId = freezed,Object? serial = freezed,Object? replacedById = freezed,Object? supplier = freezed,Object? schemes = null,}) {
  return _then(Meter(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MeterType,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,fractionDigits: null == fractionDigits ? _self.fractionDigits : fractionDigits // ignore: cast_nullable_to_non_nullable
as int,installedAt: null == installedAt ? _self.installedAt : installedAt // ignore: cast_nullable_to_non_nullable
as DateTime,initialValue: null == initialValue ? _self.initialValue : initialValue // ignore: cast_nullable_to_non_nullable
as Decimal,initialValueNight: freezed == initialValueNight ? _self.initialValueNight : initialValueNight // ignore: cast_nullable_to_non_nullable
as Decimal?,initialPhotoId: freezed == initialPhotoId ? _self.initialPhotoId : initialPhotoId // ignore: cast_nullable_to_non_nullable
as String?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as String?,replacedById: freezed == replacedById ? _self.replacedById : replacedById // ignore: cast_nullable_to_non_nullable
as String?,supplier: freezed == supplier ? _self.supplier : supplier // ignore: cast_nullable_to_non_nullable
as MeterSupplier?,schemes: null == schemes ? _self.schemes : schemes // ignore: cast_nullable_to_non_nullable
as List<MeterSchemeChange>,
  ));
}
/// Create a copy of Meter
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MeterSupplierCopyWith<$Res>? get supplier {
    if (_self.supplier == null) {
    return null;
  }

  return $MeterSupplierCopyWith<$Res>(_self.supplier!, (value) {
    return _then(_self.copyWith(supplier: value));
  });
}
}


/// Adds pattern-matching-related methods to [Meter].
extension MeterPatterns on Meter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Meter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Meter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Meter value)  $default,){
final _that = this;
switch (_that) {
case _Meter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Meter value)?  $default,){
final _that = this;
switch (_that) {
case _Meter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String propertyId,  MeterType type,  String unit,  int digits,  int fractionDigits,  DateTime installedAt,  Decimal initialValue,  Decimal? initialValueNight,  String? initialPhotoId,  String? serial,  String? replacedById,  MeterSupplier? supplier,  List<MeterSchemeChange> schemes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Meter() when $default != null:
return $default(_that.id,_that.propertyId,_that.type,_that.unit,_that.digits,_that.fractionDigits,_that.installedAt,_that.initialValue,_that.initialValueNight,_that.initialPhotoId,_that.serial,_that.replacedById,_that.supplier,_that.schemes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String propertyId,  MeterType type,  String unit,  int digits,  int fractionDigits,  DateTime installedAt,  Decimal initialValue,  Decimal? initialValueNight,  String? initialPhotoId,  String? serial,  String? replacedById,  MeterSupplier? supplier,  List<MeterSchemeChange> schemes)  $default,) {final _that = this;
switch (_that) {
case _Meter():
return $default(_that.id,_that.propertyId,_that.type,_that.unit,_that.digits,_that.fractionDigits,_that.installedAt,_that.initialValue,_that.initialValueNight,_that.initialPhotoId,_that.serial,_that.replacedById,_that.supplier,_that.schemes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String propertyId,  MeterType type,  String unit,  int digits,  int fractionDigits,  DateTime installedAt,  Decimal initialValue,  Decimal? initialValueNight,  String? initialPhotoId,  String? serial,  String? replacedById,  MeterSupplier? supplier,  List<MeterSchemeChange> schemes)?  $default,) {final _that = this;
switch (_that) {
case _Meter() when $default != null:
return $default(_that.id,_that.propertyId,_that.type,_that.unit,_that.digits,_that.fractionDigits,_that.installedAt,_that.initialValue,_that.initialValueNight,_that.initialPhotoId,_that.serial,_that.replacedById,_that.supplier,_that.schemes);case _:
  return null;

}
}

}

/// @nodoc


class _Meter extends Meter {
  const _Meter({required this.id, required this.propertyId, required this.type, required this.unit, required this.digits, required this.fractionDigits, required this.installedAt, required this.initialValue, this.initialValueNight, this.initialPhotoId, this.serial, this.replacedById, this.supplier,  List<MeterSchemeChange> schemes = const <MeterSchemeChange>[]}): _schemes = schemes,super._();
  

@override final  String id;
@override final  String propertyId;
@override final  MeterType type;
@override final  String unit;
@override final  int digits;
@override final  int fractionDigits;
@override final  DateTime installedAt;
@override final  Decimal initialValue;
@override final  Decimal? initialValueNight;
/// A photo showing [initialValue] on the meter, as proof.
@override final  String? initialPhotoId;
@override final  String? serial;
@override final  String? replacedById;
/// Who takes this meter's readings, if the user set it up.
@override final  MeterSupplier? supplier;
/// Zone scheme history, oldest first. Empty for meters without zones.
 final  List<MeterSchemeChange> _schemes;
/// Zone scheme history, oldest first. Empty for meters without zones.
@override@JsonKey() List<MeterSchemeChange> get schemes {
  if (_schemes is EqualUnmodifiableListView) return _schemes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_schemes);
}


/// Create a copy of Meter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeterCopyWith<_Meter> get copyWith => __$MeterCopyWithImpl<_Meter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Meter&&(identical(other.id, id) || other.id == id)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.type, type) || other.type == type)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.fractionDigits, fractionDigits) || other.fractionDigits == fractionDigits)&&(identical(other.installedAt, installedAt) || other.installedAt == installedAt)&&(identical(other.initialValue, initialValue) || other.initialValue == initialValue)&&(identical(other.initialValueNight, initialValueNight) || other.initialValueNight == initialValueNight)&&(identical(other.initialPhotoId, initialPhotoId) || other.initialPhotoId == initialPhotoId)&&(identical(other.serial, serial) || other.serial == serial)&&(identical(other.replacedById, replacedById) || other.replacedById == replacedById)&&(identical(other.supplier, supplier) || other.supplier == supplier)&&const DeepCollectionEquality().equals(other.schemes, _schemes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,propertyId,type,unit,digits,fractionDigits,installedAt,initialValue,initialValueNight,initialPhotoId,serial,replacedById,supplier,const DeepCollectionEquality().hash(_schemes));
}

@override
String toString() {
    return 'Meter(id: $id, propertyId: $propertyId, type: $type, unit: $unit, digits: $digits, fractionDigits: $fractionDigits, installedAt: $installedAt, initialValue: $initialValue, initialValueNight: $initialValueNight, initialPhotoId: $initialPhotoId, serial: $serial, replacedById: $replacedById, supplier: $supplier, schemes: $schemes)';
}


}

/// @nodoc
abstract mixin class _$MeterCopyWith<$Res> implements $MeterCopyWith<$Res> {
  factory _$MeterCopyWith(_Meter value, $Res Function(_Meter) _then) = __$MeterCopyWithImpl;
@override @useResult
$Res call({
 String id, String propertyId, MeterType type, String unit, int digits, int fractionDigits, DateTime installedAt, Decimal initialValue, Decimal? initialValueNight, String? initialPhotoId, String? serial, String? replacedById, MeterSupplier? supplier, List<MeterSchemeChange> schemes
});


@override $MeterSupplierCopyWith<$Res>? get supplier;

}
/// @nodoc
class __$MeterCopyWithImpl<$Res>
    implements _$MeterCopyWith<$Res> {
  __$MeterCopyWithImpl(this._self, this._then);

  final _Meter _self;
  final $Res Function(_Meter) _then;

/// Create a copy of Meter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? propertyId = null,Object? type = null,Object? unit = null,Object? digits = null,Object? fractionDigits = null,Object? installedAt = null,Object? initialValue = null,Object? initialValueNight = freezed,Object? initialPhotoId = freezed,Object? serial = freezed,Object? replacedById = freezed,Object? supplier = freezed,Object? schemes = null,}) {
  return _then(_Meter(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MeterType,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,fractionDigits: null == fractionDigits ? _self.fractionDigits : fractionDigits // ignore: cast_nullable_to_non_nullable
as int,installedAt: null == installedAt ? _self.installedAt : installedAt // ignore: cast_nullable_to_non_nullable
as DateTime,initialValue: null == initialValue ? _self.initialValue : initialValue // ignore: cast_nullable_to_non_nullable
as Decimal,initialValueNight: freezed == initialValueNight ? _self.initialValueNight : initialValueNight // ignore: cast_nullable_to_non_nullable
as Decimal?,initialPhotoId: freezed == initialPhotoId ? _self.initialPhotoId : initialPhotoId // ignore: cast_nullable_to_non_nullable
as String?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as String?,replacedById: freezed == replacedById ? _self.replacedById : replacedById // ignore: cast_nullable_to_non_nullable
as String?,supplier: freezed == supplier ? _self.supplier : supplier // ignore: cast_nullable_to_non_nullable
as MeterSupplier?,schemes: null == schemes ? _self._schemes : schemes // ignore: cast_nullable_to_non_nullable
as List<MeterSchemeChange>,
  ));
}

/// Create a copy of Meter
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MeterSupplierCopyWith<$Res>? get supplier {
    if (_self.supplier == null) {
    return null;
  }

  return $MeterSupplierCopyWith<$Res>(_self.supplier!, (value) {
    return _then(_self.copyWith(supplier: value));
  });
}
}

/// @nodoc
mixin _$MeterDraft {

 String get propertyId; MeterType get type; String get unit; int get digits; int get fractionDigits; DateTime get installedAt; Decimal get initialValue; Decimal? get initialValueNight; String? get initialPhotoId; String? get serial; MeterScheme get scheme;
/// Create a copy of MeterDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeterDraftCopyWith<MeterDraft> get copyWith => _$MeterDraftCopyWithImpl<MeterDraft>(this as MeterDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MeterDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeterDraft&&(identical(other.propertyId, _this.propertyId) || other.propertyId == _this.propertyId)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.digits, _this.digits) || other.digits == _this.digits)&&(identical(other.fractionDigits, _this.fractionDigits) || other.fractionDigits == _this.fractionDigits)&&(identical(other.installedAt, _this.installedAt) || other.installedAt == _this.installedAt)&&(identical(other.initialValue, _this.initialValue) || other.initialValue == _this.initialValue)&&(identical(other.initialValueNight, _this.initialValueNight) || other.initialValueNight == _this.initialValueNight)&&(identical(other.initialPhotoId, _this.initialPhotoId) || other.initialPhotoId == _this.initialPhotoId)&&(identical(other.serial, _this.serial) || other.serial == _this.serial)&&(identical(other.scheme, _this.scheme) || other.scheme == _this.scheme));
}


@override
int get hashCode {
  final _this = this as MeterDraft;
  return Object.hash(runtimeType,_this.propertyId,_this.type,_this.unit,_this.digits,_this.fractionDigits,_this.installedAt,_this.initialValue,_this.initialValueNight,_this.initialPhotoId,_this.serial,_this.scheme);
}

@override
String toString() {
  final _this = this as MeterDraft;
  return 'MeterDraft(propertyId: ${_this.propertyId}, type: ${_this.type}, unit: ${_this.unit}, digits: ${_this.digits}, fractionDigits: ${_this.fractionDigits}, installedAt: ${_this.installedAt}, initialValue: ${_this.initialValue}, initialValueNight: ${_this.initialValueNight}, initialPhotoId: ${_this.initialPhotoId}, serial: ${_this.serial}, scheme: ${_this.scheme})';
}


}

/// @nodoc
abstract mixin class $MeterDraftCopyWith<$Res>  {
  factory $MeterDraftCopyWith(MeterDraft value, $Res Function(MeterDraft) _then) = _$MeterDraftCopyWithImpl;
@useResult
$Res call({
 String propertyId, MeterType type, String unit, int digits, int fractionDigits, DateTime installedAt, Decimal initialValue, Decimal? initialValueNight, String? initialPhotoId, String? serial, MeterScheme scheme
});




}
/// @nodoc
class _$MeterDraftCopyWithImpl<$Res>
    implements $MeterDraftCopyWith<$Res> {
  _$MeterDraftCopyWithImpl(this._self, this._then);

  final MeterDraft _self;
  final $Res Function(MeterDraft) _then;

/// Create a copy of MeterDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? propertyId = null,Object? type = null,Object? unit = null,Object? digits = null,Object? fractionDigits = null,Object? installedAt = null,Object? initialValue = null,Object? initialValueNight = freezed,Object? initialPhotoId = freezed,Object? serial = freezed,Object? scheme = null,}) {
  return _then(MeterDraft(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MeterType,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,fractionDigits: null == fractionDigits ? _self.fractionDigits : fractionDigits // ignore: cast_nullable_to_non_nullable
as int,installedAt: null == installedAt ? _self.installedAt : installedAt // ignore: cast_nullable_to_non_nullable
as DateTime,initialValue: null == initialValue ? _self.initialValue : initialValue // ignore: cast_nullable_to_non_nullable
as Decimal,initialValueNight: freezed == initialValueNight ? _self.initialValueNight : initialValueNight // ignore: cast_nullable_to_non_nullable
as Decimal?,initialPhotoId: freezed == initialPhotoId ? _self.initialPhotoId : initialPhotoId // ignore: cast_nullable_to_non_nullable
as String?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as String?,scheme: null == scheme ? _self.scheme : scheme // ignore: cast_nullable_to_non_nullable
as MeterScheme,
  ));
}

}


/// Adds pattern-matching-related methods to [MeterDraft].
extension MeterDraftPatterns on MeterDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeterDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeterDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeterDraft value)  $default,){
final _that = this;
switch (_that) {
case _MeterDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeterDraft value)?  $default,){
final _that = this;
switch (_that) {
case _MeterDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String propertyId,  MeterType type,  String unit,  int digits,  int fractionDigits,  DateTime installedAt,  Decimal initialValue,  Decimal? initialValueNight,  String? initialPhotoId,  String? serial,  MeterScheme scheme)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeterDraft() when $default != null:
return $default(_that.propertyId,_that.type,_that.unit,_that.digits,_that.fractionDigits,_that.installedAt,_that.initialValue,_that.initialValueNight,_that.initialPhotoId,_that.serial,_that.scheme);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String propertyId,  MeterType type,  String unit,  int digits,  int fractionDigits,  DateTime installedAt,  Decimal initialValue,  Decimal? initialValueNight,  String? initialPhotoId,  String? serial,  MeterScheme scheme)  $default,) {final _that = this;
switch (_that) {
case _MeterDraft():
return $default(_that.propertyId,_that.type,_that.unit,_that.digits,_that.fractionDigits,_that.installedAt,_that.initialValue,_that.initialValueNight,_that.initialPhotoId,_that.serial,_that.scheme);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String propertyId,  MeterType type,  String unit,  int digits,  int fractionDigits,  DateTime installedAt,  Decimal initialValue,  Decimal? initialValueNight,  String? initialPhotoId,  String? serial,  MeterScheme scheme)?  $default,) {final _that = this;
switch (_that) {
case _MeterDraft() when $default != null:
return $default(_that.propertyId,_that.type,_that.unit,_that.digits,_that.fractionDigits,_that.installedAt,_that.initialValue,_that.initialValueNight,_that.initialPhotoId,_that.serial,_that.scheme);case _:
  return null;

}
}

}

/// @nodoc


class _MeterDraft implements MeterDraft {
  const _MeterDraft({required this.propertyId, required this.type, required this.unit, required this.digits, required this.fractionDigits, required this.installedAt, required this.initialValue, this.initialValueNight, this.initialPhotoId, this.serial, this.scheme = MeterScheme.single});
  

@override final  String propertyId;
@override final  MeterType type;
@override final  String unit;
@override final  int digits;
@override final  int fractionDigits;
@override final  DateTime installedAt;
@override final  Decimal initialValue;
@override final  Decimal? initialValueNight;
@override final  String? initialPhotoId;
@override final  String? serial;
@override@JsonKey() final  MeterScheme scheme;

/// Create a copy of MeterDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeterDraftCopyWith<_MeterDraft> get copyWith => __$MeterDraftCopyWithImpl<_MeterDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeterDraft&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.type, type) || other.type == type)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.digits, digits) || other.digits == digits)&&(identical(other.fractionDigits, fractionDigits) || other.fractionDigits == fractionDigits)&&(identical(other.installedAt, installedAt) || other.installedAt == installedAt)&&(identical(other.initialValue, initialValue) || other.initialValue == initialValue)&&(identical(other.initialValueNight, initialValueNight) || other.initialValueNight == initialValueNight)&&(identical(other.initialPhotoId, initialPhotoId) || other.initialPhotoId == initialPhotoId)&&(identical(other.serial, serial) || other.serial == serial)&&(identical(other.scheme, scheme) || other.scheme == scheme));
}


@override
int get hashCode {
    return Object.hash(runtimeType,propertyId,type,unit,digits,fractionDigits,installedAt,initialValue,initialValueNight,initialPhotoId,serial,scheme);
}

@override
String toString() {
    return 'MeterDraft(propertyId: $propertyId, type: $type, unit: $unit, digits: $digits, fractionDigits: $fractionDigits, installedAt: $installedAt, initialValue: $initialValue, initialValueNight: $initialValueNight, initialPhotoId: $initialPhotoId, serial: $serial, scheme: $scheme)';
}


}

/// @nodoc
abstract mixin class _$MeterDraftCopyWith<$Res> implements $MeterDraftCopyWith<$Res> {
  factory _$MeterDraftCopyWith(_MeterDraft value, $Res Function(_MeterDraft) _then) = __$MeterDraftCopyWithImpl;
@override @useResult
$Res call({
 String propertyId, MeterType type, String unit, int digits, int fractionDigits, DateTime installedAt, Decimal initialValue, Decimal? initialValueNight, String? initialPhotoId, String? serial, MeterScheme scheme
});




}
/// @nodoc
class __$MeterDraftCopyWithImpl<$Res>
    implements _$MeterDraftCopyWith<$Res> {
  __$MeterDraftCopyWithImpl(this._self, this._then);

  final _MeterDraft _self;
  final $Res Function(_MeterDraft) _then;

/// Create a copy of MeterDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? propertyId = null,Object? type = null,Object? unit = null,Object? digits = null,Object? fractionDigits = null,Object? installedAt = null,Object? initialValue = null,Object? initialValueNight = freezed,Object? initialPhotoId = freezed,Object? serial = freezed,Object? scheme = null,}) {
  return _then(_MeterDraft(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MeterType,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,digits: null == digits ? _self.digits : digits // ignore: cast_nullable_to_non_nullable
as int,fractionDigits: null == fractionDigits ? _self.fractionDigits : fractionDigits // ignore: cast_nullable_to_non_nullable
as int,installedAt: null == installedAt ? _self.installedAt : installedAt // ignore: cast_nullable_to_non_nullable
as DateTime,initialValue: null == initialValue ? _self.initialValue : initialValue // ignore: cast_nullable_to_non_nullable
as Decimal,initialValueNight: freezed == initialValueNight ? _self.initialValueNight : initialValueNight // ignore: cast_nullable_to_non_nullable
as Decimal?,initialPhotoId: freezed == initialPhotoId ? _self.initialPhotoId : initialPhotoId // ignore: cast_nullable_to_non_nullable
as String?,serial: freezed == serial ? _self.serial : serial // ignore: cast_nullable_to_non_nullable
as String?,scheme: null == scheme ? _self.scheme : scheme // ignore: cast_nullable_to_non_nullable
as MeterScheme,
  ));
}


}

// dart format on
