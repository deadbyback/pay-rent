// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'charge.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TariffRate {

 Decimal get price; DateTime get validFrom;
/// Create a copy of TariffRate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TariffRateCopyWith<TariffRate> get copyWith => _$TariffRateCopyWithImpl<TariffRate>(this as TariffRate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TariffRate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TariffRate&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.validFrom, _this.validFrom) || other.validFrom == _this.validFrom));
}


@override
int get hashCode {
  final _this = this as TariffRate;
  return Object.hash(runtimeType,_this.price,_this.validFrom);
}

@override
String toString() {
  final _this = this as TariffRate;
  return 'TariffRate(price: ${_this.price}, validFrom: ${_this.validFrom})';
}


}

/// @nodoc
abstract mixin class $TariffRateCopyWith<$Res>  {
  factory $TariffRateCopyWith(TariffRate value, $Res Function(TariffRate) _then) = _$TariffRateCopyWithImpl;
@useResult
$Res call({
 Decimal price, DateTime validFrom
});




}
/// @nodoc
class _$TariffRateCopyWithImpl<$Res>
    implements $TariffRateCopyWith<$Res> {
  _$TariffRateCopyWithImpl(this._self, this._then);

  final TariffRate _self;
  final $Res Function(TariffRate) _then;

/// Create a copy of TariffRate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? price = null,Object? validFrom = null,}) {
  return _then(TariffRate(
price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Decimal,validFrom: null == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TariffRate].
extension TariffRatePatterns on TariffRate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TariffRate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TariffRate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TariffRate value)  $default,){
final _that = this;
switch (_that) {
case _TariffRate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TariffRate value)?  $default,){
final _that = this;
switch (_that) {
case _TariffRate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Decimal price,  DateTime validFrom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TariffRate() when $default != null:
return $default(_that.price,_that.validFrom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Decimal price,  DateTime validFrom)  $default,) {final _that = this;
switch (_that) {
case _TariffRate():
return $default(_that.price,_that.validFrom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Decimal price,  DateTime validFrom)?  $default,) {final _that = this;
switch (_that) {
case _TariffRate() when $default != null:
return $default(_that.price,_that.validFrom);case _:
  return null;

}
}

}

/// @nodoc


class _TariffRate implements TariffRate {
  const _TariffRate({required this.price, required this.validFrom});
  

@override final  Decimal price;
@override final  DateTime validFrom;

/// Create a copy of TariffRate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TariffRateCopyWith<_TariffRate> get copyWith => __$TariffRateCopyWithImpl<_TariffRate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TariffRate&&(identical(other.price, price) || other.price == price)&&(identical(other.validFrom, validFrom) || other.validFrom == validFrom));
}


@override
int get hashCode {
    return Object.hash(runtimeType,price,validFrom);
}

@override
String toString() {
    return 'TariffRate(price: $price, validFrom: $validFrom)';
}


}

/// @nodoc
abstract mixin class _$TariffRateCopyWith<$Res> implements $TariffRateCopyWith<$Res> {
  factory _$TariffRateCopyWith(_TariffRate value, $Res Function(_TariffRate) _then) = __$TariffRateCopyWithImpl;
@override @useResult
$Res call({
 Decimal price, DateTime validFrom
});




}
/// @nodoc
class __$TariffRateCopyWithImpl<$Res>
    implements _$TariffRateCopyWith<$Res> {
  __$TariffRateCopyWithImpl(this._self, this._then);

  final _TariffRate _self;
  final $Res Function(_TariffRate) _then;

/// Create a copy of TariffRate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? price = null,Object? validFrom = null,}) {
  return _then(_TariffRate(
price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Decimal,validFrom: null == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$Charge {

 String get id; String get propertyId; ChargeKind get kind; String get title; String? get meterId; TariffZone get zone; ActiveMonths get activeMonths;/// m³ a year a [ChargeKind.perCapacity] charge is billed by; `null`
/// until the user enters it.
 Decimal? get annualCapacity;/// Oldest first; never empty for a saved charge.
 List<TariffRate> get rates;
/// Create a copy of Charge
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChargeCopyWith<Charge> get copyWith => _$ChargeCopyWithImpl<Charge>(this as Charge, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Charge;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Charge&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.propertyId, _this.propertyId) || other.propertyId == _this.propertyId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.meterId, _this.meterId) || other.meterId == _this.meterId)&&(identical(other.zone, _this.zone) || other.zone == _this.zone)&&(identical(other.activeMonths, _this.activeMonths) || other.activeMonths == _this.activeMonths)&&(identical(other.annualCapacity, _this.annualCapacity) || other.annualCapacity == _this.annualCapacity)&&const DeepCollectionEquality().equals(other.rates, _this.rates));
}


@override
int get hashCode {
  final _this = this as Charge;
  return Object.hash(runtimeType,_this.id,_this.propertyId,_this.kind,_this.title,_this.meterId,_this.zone,_this.activeMonths,_this.annualCapacity,const DeepCollectionEquality().hash(_this.rates));
}

@override
String toString() {
  final _this = this as Charge;
  return 'Charge(id: ${_this.id}, propertyId: ${_this.propertyId}, kind: ${_this.kind}, title: ${_this.title}, meterId: ${_this.meterId}, zone: ${_this.zone}, activeMonths: ${_this.activeMonths}, annualCapacity: ${_this.annualCapacity}, rates: ${_this.rates})';
}


}

/// @nodoc
abstract mixin class $ChargeCopyWith<$Res>  {
  factory $ChargeCopyWith(Charge value, $Res Function(Charge) _then) = _$ChargeCopyWithImpl;
@useResult
$Res call({
 String id, String propertyId, ChargeKind kind, String title, String? meterId, TariffZone zone, ActiveMonths activeMonths, Decimal? annualCapacity, List<TariffRate> rates
});




}
/// @nodoc
class _$ChargeCopyWithImpl<$Res>
    implements $ChargeCopyWith<$Res> {
  _$ChargeCopyWithImpl(this._self, this._then);

  final Charge _self;
  final $Res Function(Charge) _then;

/// Create a copy of Charge
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? propertyId = null,Object? kind = null,Object? title = null,Object? meterId = freezed,Object? zone = null,Object? activeMonths = null,Object? annualCapacity = freezed,Object? rates = null,}) {
  return _then(Charge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChargeKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,meterId: freezed == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String?,zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as TariffZone,activeMonths: null == activeMonths ? _self.activeMonths : activeMonths // ignore: cast_nullable_to_non_nullable
as ActiveMonths,annualCapacity: freezed == annualCapacity ? _self.annualCapacity : annualCapacity // ignore: cast_nullable_to_non_nullable
as Decimal?,rates: null == rates ? _self.rates : rates // ignore: cast_nullable_to_non_nullable
as List<TariffRate>,
  ));
}

}


/// Adds pattern-matching-related methods to [Charge].
extension ChargePatterns on Charge {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Charge value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Charge() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Charge value)  $default,){
final _that = this;
switch (_that) {
case _Charge():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Charge value)?  $default,){
final _that = this;
switch (_that) {
case _Charge() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String propertyId,  ChargeKind kind,  String title,  String? meterId,  TariffZone zone,  ActiveMonths activeMonths,  Decimal? annualCapacity,  List<TariffRate> rates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Charge() when $default != null:
return $default(_that.id,_that.propertyId,_that.kind,_that.title,_that.meterId,_that.zone,_that.activeMonths,_that.annualCapacity,_that.rates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String propertyId,  ChargeKind kind,  String title,  String? meterId,  TariffZone zone,  ActiveMonths activeMonths,  Decimal? annualCapacity,  List<TariffRate> rates)  $default,) {final _that = this;
switch (_that) {
case _Charge():
return $default(_that.id,_that.propertyId,_that.kind,_that.title,_that.meterId,_that.zone,_that.activeMonths,_that.annualCapacity,_that.rates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String propertyId,  ChargeKind kind,  String title,  String? meterId,  TariffZone zone,  ActiveMonths activeMonths,  Decimal? annualCapacity,  List<TariffRate> rates)?  $default,) {final _that = this;
switch (_that) {
case _Charge() when $default != null:
return $default(_that.id,_that.propertyId,_that.kind,_that.title,_that.meterId,_that.zone,_that.activeMonths,_that.annualCapacity,_that.rates);case _:
  return null;

}
}

}

/// @nodoc


class _Charge extends Charge {
  const _Charge({required this.id, required this.propertyId, required this.kind, required this.title, this.meterId, this.zone = TariffZone.any, this.activeMonths = ActiveMonths.all, this.annualCapacity,  List<TariffRate> rates = const <TariffRate>[]}): _rates = rates,super._();
  

@override final  String id;
@override final  String propertyId;
@override final  ChargeKind kind;
@override final  String title;
@override final  String? meterId;
@override@JsonKey() final  TariffZone zone;
@override@JsonKey() final  ActiveMonths activeMonths;
/// m³ a year a [ChargeKind.perCapacity] charge is billed by; `null`
/// until the user enters it.
@override final  Decimal? annualCapacity;
/// Oldest first; never empty for a saved charge.
 final  List<TariffRate> _rates;
/// Oldest first; never empty for a saved charge.
@override@JsonKey() List<TariffRate> get rates {
  if (_rates is EqualUnmodifiableListView) return _rates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rates);
}


/// Create a copy of Charge
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChargeCopyWith<_Charge> get copyWith => __$ChargeCopyWithImpl<_Charge>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Charge&&(identical(other.id, id) || other.id == id)&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.meterId, meterId) || other.meterId == meterId)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.activeMonths, activeMonths) || other.activeMonths == activeMonths)&&(identical(other.annualCapacity, annualCapacity) || other.annualCapacity == annualCapacity)&&const DeepCollectionEquality().equals(other.rates, _rates));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,propertyId,kind,title,meterId,zone,activeMonths,annualCapacity,const DeepCollectionEquality().hash(_rates));
}

@override
String toString() {
    return 'Charge(id: $id, propertyId: $propertyId, kind: $kind, title: $title, meterId: $meterId, zone: $zone, activeMonths: $activeMonths, annualCapacity: $annualCapacity, rates: $rates)';
}


}

/// @nodoc
abstract mixin class _$ChargeCopyWith<$Res> implements $ChargeCopyWith<$Res> {
  factory _$ChargeCopyWith(_Charge value, $Res Function(_Charge) _then) = __$ChargeCopyWithImpl;
@override @useResult
$Res call({
 String id, String propertyId, ChargeKind kind, String title, String? meterId, TariffZone zone, ActiveMonths activeMonths, Decimal? annualCapacity, List<TariffRate> rates
});




}
/// @nodoc
class __$ChargeCopyWithImpl<$Res>
    implements _$ChargeCopyWith<$Res> {
  __$ChargeCopyWithImpl(this._self, this._then);

  final _Charge _self;
  final $Res Function(_Charge) _then;

/// Create a copy of Charge
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? propertyId = null,Object? kind = null,Object? title = null,Object? meterId = freezed,Object? zone = null,Object? activeMonths = null,Object? annualCapacity = freezed,Object? rates = null,}) {
  return _then(_Charge(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChargeKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,meterId: freezed == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String?,zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as TariffZone,activeMonths: null == activeMonths ? _self.activeMonths : activeMonths // ignore: cast_nullable_to_non_nullable
as ActiveMonths,annualCapacity: freezed == annualCapacity ? _self.annualCapacity : annualCapacity // ignore: cast_nullable_to_non_nullable
as Decimal?,rates: null == rates ? _self._rates : rates // ignore: cast_nullable_to_non_nullable
as List<TariffRate>,
  ));
}


}

/// @nodoc
mixin _$ChargeDraft {

 String get propertyId; ChargeKind get kind; String get title; Decimal get price; DateTime get validFrom; String? get meterId; TariffZone get zone; ActiveMonths get activeMonths; Decimal? get annualCapacity;
/// Create a copy of ChargeDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChargeDraftCopyWith<ChargeDraft> get copyWith => _$ChargeDraftCopyWithImpl<ChargeDraft>(this as ChargeDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChargeDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChargeDraft&&(identical(other.propertyId, _this.propertyId) || other.propertyId == _this.propertyId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.price, _this.price) || other.price == _this.price)&&(identical(other.validFrom, _this.validFrom) || other.validFrom == _this.validFrom)&&(identical(other.meterId, _this.meterId) || other.meterId == _this.meterId)&&(identical(other.zone, _this.zone) || other.zone == _this.zone)&&(identical(other.activeMonths, _this.activeMonths) || other.activeMonths == _this.activeMonths)&&(identical(other.annualCapacity, _this.annualCapacity) || other.annualCapacity == _this.annualCapacity));
}


@override
int get hashCode {
  final _this = this as ChargeDraft;
  return Object.hash(runtimeType,_this.propertyId,_this.kind,_this.title,_this.price,_this.validFrom,_this.meterId,_this.zone,_this.activeMonths,_this.annualCapacity);
}

@override
String toString() {
  final _this = this as ChargeDraft;
  return 'ChargeDraft(propertyId: ${_this.propertyId}, kind: ${_this.kind}, title: ${_this.title}, price: ${_this.price}, validFrom: ${_this.validFrom}, meterId: ${_this.meterId}, zone: ${_this.zone}, activeMonths: ${_this.activeMonths}, annualCapacity: ${_this.annualCapacity})';
}


}

/// @nodoc
abstract mixin class $ChargeDraftCopyWith<$Res>  {
  factory $ChargeDraftCopyWith(ChargeDraft value, $Res Function(ChargeDraft) _then) = _$ChargeDraftCopyWithImpl;
@useResult
$Res call({
 String propertyId, ChargeKind kind, String title, Decimal price, DateTime validFrom, String? meterId, TariffZone zone, ActiveMonths activeMonths, Decimal? annualCapacity
});




}
/// @nodoc
class _$ChargeDraftCopyWithImpl<$Res>
    implements $ChargeDraftCopyWith<$Res> {
  _$ChargeDraftCopyWithImpl(this._self, this._then);

  final ChargeDraft _self;
  final $Res Function(ChargeDraft) _then;

/// Create a copy of ChargeDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? propertyId = null,Object? kind = null,Object? title = null,Object? price = null,Object? validFrom = null,Object? meterId = freezed,Object? zone = null,Object? activeMonths = null,Object? annualCapacity = freezed,}) {
  return _then(ChargeDraft(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChargeKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Decimal,validFrom: null == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime,meterId: freezed == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String?,zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as TariffZone,activeMonths: null == activeMonths ? _self.activeMonths : activeMonths // ignore: cast_nullable_to_non_nullable
as ActiveMonths,annualCapacity: freezed == annualCapacity ? _self.annualCapacity : annualCapacity // ignore: cast_nullable_to_non_nullable
as Decimal?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChargeDraft].
extension ChargeDraftPatterns on ChargeDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChargeDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChargeDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChargeDraft value)  $default,){
final _that = this;
switch (_that) {
case _ChargeDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChargeDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ChargeDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String propertyId,  ChargeKind kind,  String title,  Decimal price,  DateTime validFrom,  String? meterId,  TariffZone zone,  ActiveMonths activeMonths,  Decimal? annualCapacity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChargeDraft() when $default != null:
return $default(_that.propertyId,_that.kind,_that.title,_that.price,_that.validFrom,_that.meterId,_that.zone,_that.activeMonths,_that.annualCapacity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String propertyId,  ChargeKind kind,  String title,  Decimal price,  DateTime validFrom,  String? meterId,  TariffZone zone,  ActiveMonths activeMonths,  Decimal? annualCapacity)  $default,) {final _that = this;
switch (_that) {
case _ChargeDraft():
return $default(_that.propertyId,_that.kind,_that.title,_that.price,_that.validFrom,_that.meterId,_that.zone,_that.activeMonths,_that.annualCapacity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String propertyId,  ChargeKind kind,  String title,  Decimal price,  DateTime validFrom,  String? meterId,  TariffZone zone,  ActiveMonths activeMonths,  Decimal? annualCapacity)?  $default,) {final _that = this;
switch (_that) {
case _ChargeDraft() when $default != null:
return $default(_that.propertyId,_that.kind,_that.title,_that.price,_that.validFrom,_that.meterId,_that.zone,_that.activeMonths,_that.annualCapacity);case _:
  return null;

}
}

}

/// @nodoc


class _ChargeDraft implements ChargeDraft {
  const _ChargeDraft({required this.propertyId, required this.kind, required this.title, required this.price, required this.validFrom, this.meterId, this.zone = TariffZone.any, this.activeMonths = ActiveMonths.all, this.annualCapacity});
  

@override final  String propertyId;
@override final  ChargeKind kind;
@override final  String title;
@override final  Decimal price;
@override final  DateTime validFrom;
@override final  String? meterId;
@override@JsonKey() final  TariffZone zone;
@override@JsonKey() final  ActiveMonths activeMonths;
@override final  Decimal? annualCapacity;

/// Create a copy of ChargeDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChargeDraftCopyWith<_ChargeDraft> get copyWith => __$ChargeDraftCopyWithImpl<_ChargeDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChargeDraft&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.title, title) || other.title == title)&&(identical(other.price, price) || other.price == price)&&(identical(other.validFrom, validFrom) || other.validFrom == validFrom)&&(identical(other.meterId, meterId) || other.meterId == meterId)&&(identical(other.zone, zone) || other.zone == zone)&&(identical(other.activeMonths, activeMonths) || other.activeMonths == activeMonths)&&(identical(other.annualCapacity, annualCapacity) || other.annualCapacity == annualCapacity));
}


@override
int get hashCode {
    return Object.hash(runtimeType,propertyId,kind,title,price,validFrom,meterId,zone,activeMonths,annualCapacity);
}

@override
String toString() {
    return 'ChargeDraft(propertyId: $propertyId, kind: $kind, title: $title, price: $price, validFrom: $validFrom, meterId: $meterId, zone: $zone, activeMonths: $activeMonths, annualCapacity: $annualCapacity)';
}


}

/// @nodoc
abstract mixin class _$ChargeDraftCopyWith<$Res> implements $ChargeDraftCopyWith<$Res> {
  factory _$ChargeDraftCopyWith(_ChargeDraft value, $Res Function(_ChargeDraft) _then) = __$ChargeDraftCopyWithImpl;
@override @useResult
$Res call({
 String propertyId, ChargeKind kind, String title, Decimal price, DateTime validFrom, String? meterId, TariffZone zone, ActiveMonths activeMonths, Decimal? annualCapacity
});




}
/// @nodoc
class __$ChargeDraftCopyWithImpl<$Res>
    implements _$ChargeDraftCopyWith<$Res> {
  __$ChargeDraftCopyWithImpl(this._self, this._then);

  final _ChargeDraft _self;
  final $Res Function(_ChargeDraft) _then;

/// Create a copy of ChargeDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? propertyId = null,Object? kind = null,Object? title = null,Object? price = null,Object? validFrom = null,Object? meterId = freezed,Object? zone = null,Object? activeMonths = null,Object? annualCapacity = freezed,}) {
  return _then(_ChargeDraft(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChargeKind,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Decimal,validFrom: null == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime,meterId: freezed == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String?,zone: null == zone ? _self.zone : zone // ignore: cast_nullable_to_non_nullable
as TariffZone,activeMonths: null == activeMonths ? _self.activeMonths : activeMonths // ignore: cast_nullable_to_non_nullable
as ActiveMonths,annualCapacity: freezed == annualCapacity ? _self.annualCapacity : annualCapacity // ignore: cast_nullable_to_non_nullable
as Decimal?,
  ));
}


}

// dart format on
