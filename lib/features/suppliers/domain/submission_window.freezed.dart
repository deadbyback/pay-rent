// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'submission_window.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SubmissionWindow {

 int get fromDay; int get toDay;
/// Create a copy of SubmissionWindow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmissionWindowCopyWith<SubmissionWindow> get copyWith => _$SubmissionWindowCopyWithImpl<SubmissionWindow>(this as SubmissionWindow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubmissionWindow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmissionWindow&&(identical(other.fromDay, _this.fromDay) || other.fromDay == _this.fromDay)&&(identical(other.toDay, _this.toDay) || other.toDay == _this.toDay));
}


@override
int get hashCode {
  final _this = this as SubmissionWindow;
  return Object.hash(runtimeType,_this.fromDay,_this.toDay);
}

@override
String toString() {
  final _this = this as SubmissionWindow;
  return 'SubmissionWindow(fromDay: ${_this.fromDay}, toDay: ${_this.toDay})';
}


}

/// @nodoc
abstract mixin class $SubmissionWindowCopyWith<$Res>  {
  factory $SubmissionWindowCopyWith(SubmissionWindow value, $Res Function(SubmissionWindow) _then) = _$SubmissionWindowCopyWithImpl;
@useResult
$Res call({
 int fromDay, int toDay
});




}
/// @nodoc
class _$SubmissionWindowCopyWithImpl<$Res>
    implements $SubmissionWindowCopyWith<$Res> {
  _$SubmissionWindowCopyWithImpl(this._self, this._then);

  final SubmissionWindow _self;
  final $Res Function(SubmissionWindow) _then;

/// Create a copy of SubmissionWindow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromDay = null,Object? toDay = null,}) {
  return _then(SubmissionWindow(
fromDay: null == fromDay ? _self.fromDay : fromDay // ignore: cast_nullable_to_non_nullable
as int,toDay: null == toDay ? _self.toDay : toDay // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SubmissionWindow].
extension SubmissionWindowPatterns on SubmissionWindow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubmissionWindow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmissionWindow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubmissionWindow value)  $default,){
final _that = this;
switch (_that) {
case _SubmissionWindow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubmissionWindow value)?  $default,){
final _that = this;
switch (_that) {
case _SubmissionWindow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int fromDay,  int toDay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmissionWindow() when $default != null:
return $default(_that.fromDay,_that.toDay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int fromDay,  int toDay)  $default,) {final _that = this;
switch (_that) {
case _SubmissionWindow():
return $default(_that.fromDay,_that.toDay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int fromDay,  int toDay)?  $default,) {final _that = this;
switch (_that) {
case _SubmissionWindow() when $default != null:
return $default(_that.fromDay,_that.toDay);case _:
  return null;

}
}

}

/// @nodoc


class _SubmissionWindow extends SubmissionWindow {
  const _SubmissionWindow({required this.fromDay, required this.toDay}): super._();
  

@override final  int fromDay;
@override final  int toDay;

/// Create a copy of SubmissionWindow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmissionWindowCopyWith<_SubmissionWindow> get copyWith => __$SubmissionWindowCopyWithImpl<_SubmissionWindow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmissionWindow&&(identical(other.fromDay, fromDay) || other.fromDay == fromDay)&&(identical(other.toDay, toDay) || other.toDay == toDay));
}


@override
int get hashCode {
    return Object.hash(runtimeType,fromDay,toDay);
}

@override
String toString() {
    return 'SubmissionWindow(fromDay: $fromDay, toDay: $toDay)';
}


}

/// @nodoc
abstract mixin class _$SubmissionWindowCopyWith<$Res> implements $SubmissionWindowCopyWith<$Res> {
  factory _$SubmissionWindowCopyWith(_SubmissionWindow value, $Res Function(_SubmissionWindow) _then) = __$SubmissionWindowCopyWithImpl;
@override @useResult
$Res call({
 int fromDay, int toDay
});




}
/// @nodoc
class __$SubmissionWindowCopyWithImpl<$Res>
    implements _$SubmissionWindowCopyWith<$Res> {
  __$SubmissionWindowCopyWithImpl(this._self, this._then);

  final _SubmissionWindow _self;
  final $Res Function(_SubmissionWindow) _then;

/// Create a copy of SubmissionWindow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromDay = null,Object? toDay = null,}) {
  return _then(_SubmissionWindow(
fromDay: null == fromDay ? _self.fromDay : fromDay // ignore: cast_nullable_to_non_nullable
as int,toDay: null == toDay ? _self.toDay : toDay // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
