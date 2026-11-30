// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'meter_supplier.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MeterSupplier {

 SubmissionWindow get window; String? get supplierId;/// The user's name for a supplier not in the directory.
 String? get name;/// Personal account number, as on the bill.
 String? get account;/// A bot, form or phone number the user added: an `https://` link or
/// a phone number.
 String? get link;
/// Create a copy of MeterSupplier
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeterSupplierCopyWith<MeterSupplier> get copyWith => _$MeterSupplierCopyWithImpl<MeterSupplier>(this as MeterSupplier, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MeterSupplier;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MeterSupplier&&(identical(other.window, _this.window) || other.window == _this.window)&&(identical(other.supplierId, _this.supplierId) || other.supplierId == _this.supplierId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.link, _this.link) || other.link == _this.link));
}


@override
int get hashCode {
  final _this = this as MeterSupplier;
  return Object.hash(runtimeType,_this.window,_this.supplierId,_this.name,_this.account,_this.link);
}

@override
String toString() {
  final _this = this as MeterSupplier;
  return 'MeterSupplier(window: ${_this.window}, supplierId: ${_this.supplierId}, name: ${_this.name}, account: ${_this.account}, link: ${_this.link})';
}


}

/// @nodoc
abstract mixin class $MeterSupplierCopyWith<$Res>  {
  factory $MeterSupplierCopyWith(MeterSupplier value, $Res Function(MeterSupplier) _then) = _$MeterSupplierCopyWithImpl;
@useResult
$Res call({
 SubmissionWindow window, String? supplierId, String? name, String? account, String? link
});


$SubmissionWindowCopyWith<$Res> get window;

}
/// @nodoc
class _$MeterSupplierCopyWithImpl<$Res>
    implements $MeterSupplierCopyWith<$Res> {
  _$MeterSupplierCopyWithImpl(this._self, this._then);

  final MeterSupplier _self;
  final $Res Function(MeterSupplier) _then;

/// Create a copy of MeterSupplier
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? window = null,Object? supplierId = freezed,Object? name = freezed,Object? account = freezed,Object? link = freezed,}) {
  return _then(MeterSupplier(
window: null == window ? _self.window : window // ignore: cast_nullable_to_non_nullable
as SubmissionWindow,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String?,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of MeterSupplier
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubmissionWindowCopyWith<$Res> get window {
  
  return $SubmissionWindowCopyWith<$Res>(_self.window, (value) {
    return _then(_self.copyWith(window: value));
  });
}
}


/// Adds pattern-matching-related methods to [MeterSupplier].
extension MeterSupplierPatterns on MeterSupplier {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MeterSupplier value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MeterSupplier() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MeterSupplier value)  $default,){
final _that = this;
switch (_that) {
case _MeterSupplier():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MeterSupplier value)?  $default,){
final _that = this;
switch (_that) {
case _MeterSupplier() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SubmissionWindow window,  String? supplierId,  String? name,  String? account,  String? link)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MeterSupplier() when $default != null:
return $default(_that.window,_that.supplierId,_that.name,_that.account,_that.link);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SubmissionWindow window,  String? supplierId,  String? name,  String? account,  String? link)  $default,) {final _that = this;
switch (_that) {
case _MeterSupplier():
return $default(_that.window,_that.supplierId,_that.name,_that.account,_that.link);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SubmissionWindow window,  String? supplierId,  String? name,  String? account,  String? link)?  $default,) {final _that = this;
switch (_that) {
case _MeterSupplier() when $default != null:
return $default(_that.window,_that.supplierId,_that.name,_that.account,_that.link);case _:
  return null;

}
}

}

/// @nodoc


class _MeterSupplier extends MeterSupplier {
  const _MeterSupplier({required this.window, this.supplierId, this.name, this.account, this.link}): super._();
  

@override final  SubmissionWindow window;
@override final  String? supplierId;
/// The user's name for a supplier not in the directory.
@override final  String? name;
/// Personal account number, as on the bill.
@override final  String? account;
/// A bot, form or phone number the user added: an `https://` link or
/// a phone number.
@override final  String? link;

/// Create a copy of MeterSupplier
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MeterSupplierCopyWith<_MeterSupplier> get copyWith => __$MeterSupplierCopyWithImpl<_MeterSupplier>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MeterSupplier&&(identical(other.window, window) || other.window == window)&&(identical(other.supplierId, supplierId) || other.supplierId == supplierId)&&(identical(other.name, name) || other.name == name)&&(identical(other.account, account) || other.account == account)&&(identical(other.link, link) || other.link == link));
}


@override
int get hashCode {
    return Object.hash(runtimeType,window,supplierId,name,account,link);
}

@override
String toString() {
    return 'MeterSupplier(window: $window, supplierId: $supplierId, name: $name, account: $account, link: $link)';
}


}

/// @nodoc
abstract mixin class _$MeterSupplierCopyWith<$Res> implements $MeterSupplierCopyWith<$Res> {
  factory _$MeterSupplierCopyWith(_MeterSupplier value, $Res Function(_MeterSupplier) _then) = __$MeterSupplierCopyWithImpl;
@override @useResult
$Res call({
 SubmissionWindow window, String? supplierId, String? name, String? account, String? link
});


@override $SubmissionWindowCopyWith<$Res> get window;

}
/// @nodoc
class __$MeterSupplierCopyWithImpl<$Res>
    implements _$MeterSupplierCopyWith<$Res> {
  __$MeterSupplierCopyWithImpl(this._self, this._then);

  final _MeterSupplier _self;
  final $Res Function(_MeterSupplier) _then;

/// Create a copy of MeterSupplier
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? window = null,Object? supplierId = freezed,Object? name = freezed,Object? account = freezed,Object? link = freezed,}) {
  return _then(_MeterSupplier(
window: null == window ? _self.window : window // ignore: cast_nullable_to_non_nullable
as SubmissionWindow,supplierId: freezed == supplierId ? _self.supplierId : supplierId // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,account: freezed == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String?,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of MeterSupplier
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SubmissionWindowCopyWith<$Res> get window {
  
  return $SubmissionWindowCopyWith<$Res>(_self.window, (value) {
    return _then(_self.copyWith(window: value));
  });
}
}

// dart format on
