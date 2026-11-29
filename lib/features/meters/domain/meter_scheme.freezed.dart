// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meter_scheme.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MeterSchemeChange {

 MeterScheme get scheme; DateTime get validFrom;
/// Create a copy of MeterSchemeChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeterSchemeChangeCopyWith<MeterSchemeChange> get copyWith => _$MeterSchemeChangeCopyWithImpl<MeterSchemeChange>(this as MeterSchemeChange, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MeterSchemeChange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeterSchemeChange&&(identical(other.scheme, _this.scheme) || other.scheme == _this.scheme)&&(identical(other.validFrom, _this.validFrom) || other.validFrom == _this.validFrom));
}


@override
int get hashCode {
  final _this = this as MeterSchemeChange;
  return Object.hash(runtimeType,_this.scheme,_this.validFrom);
}

@override
String toString() {
  final _this = this as MeterSchemeChange;
  return 'MeterSchemeChange(scheme: ${_this.scheme}, validFrom: ${_this.validFrom})';
}


}

/// @nodoc
abstract mixin class $MeterSchemeChangeCopyWith<$Res>  {
  factory $MeterSchemeChangeCopyWith(MeterSchemeChange value, $Res Function(MeterSchemeChange) _then) = _$MeterSchemeChangeCopyWithImpl;
@useResult
$Res call({
 MeterScheme scheme, DateTime validFrom
});




}
/// @nodoc
class _$MeterSchemeChangeCopyWithImpl<$Res>
    implements $MeterSchemeChangeCopyWith<$Res> {
  _$MeterSchemeChangeCopyWithImpl(this._self, this._then);

  final MeterSchemeChange _self;
  final $Res Function(MeterSchemeChange) _then;

/// Create a copy of MeterSchemeChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? scheme = null,Object? validFrom = null,}) {
  return _then(MeterSchemeChange(
scheme: null == scheme ? _self.scheme : scheme // ignore: cast_nullable_to_non_nullable
as MeterScheme,validFrom: null == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [MeterSchemeChange].
extension MeterSchemeChangePatterns on MeterSchemeChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeterSchemeChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeterSchemeChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeterSchemeChange value)  $default,){
final _that = this;
switch (_that) {
case _MeterSchemeChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeterSchemeChange value)?  $default,){
final _that = this;
switch (_that) {
case _MeterSchemeChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MeterScheme scheme,  DateTime validFrom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeterSchemeChange() when $default != null:
return $default(_that.scheme,_that.validFrom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MeterScheme scheme,  DateTime validFrom)  $default,) {final _that = this;
switch (_that) {
case _MeterSchemeChange():
return $default(_that.scheme,_that.validFrom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MeterScheme scheme,  DateTime validFrom)?  $default,) {final _that = this;
switch (_that) {
case _MeterSchemeChange() when $default != null:
return $default(_that.scheme,_that.validFrom);case _:
  return null;

}
}

}

/// @nodoc


class _MeterSchemeChange implements MeterSchemeChange {
  const _MeterSchemeChange({required this.scheme, required this.validFrom});
  

@override final  MeterScheme scheme;
@override final  DateTime validFrom;

/// Create a copy of MeterSchemeChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeterSchemeChangeCopyWith<_MeterSchemeChange> get copyWith => __$MeterSchemeChangeCopyWithImpl<_MeterSchemeChange>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeterSchemeChange&&(identical(other.scheme, scheme) || other.scheme == scheme)&&(identical(other.validFrom, validFrom) || other.validFrom == validFrom));
}


@override
int get hashCode {
    return Object.hash(runtimeType,scheme,validFrom);
}

@override
String toString() {
    return 'MeterSchemeChange(scheme: $scheme, validFrom: $validFrom)';
}


}

/// @nodoc
abstract mixin class _$MeterSchemeChangeCopyWith<$Res> implements $MeterSchemeChangeCopyWith<$Res> {
  factory _$MeterSchemeChangeCopyWith(_MeterSchemeChange value, $Res Function(_MeterSchemeChange) _then) = __$MeterSchemeChangeCopyWithImpl;
@override @useResult
$Res call({
 MeterScheme scheme, DateTime validFrom
});




}
/// @nodoc
class __$MeterSchemeChangeCopyWithImpl<$Res>
    implements _$MeterSchemeChangeCopyWith<$Res> {
  __$MeterSchemeChangeCopyWithImpl(this._self, this._then);

  final _MeterSchemeChange _self;
  final $Res Function(_MeterSchemeChange) _then;

/// Create a copy of MeterSchemeChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? scheme = null,Object? validFrom = null,}) {
  return _then(_MeterSchemeChange(
scheme: null == scheme ? _self.scheme : scheme // ignore: cast_nullable_to_non_nullable
as MeterScheme,validFrom: null == validFrom ? _self.validFrom : validFrom // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
