// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reading.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Reading {

 String get id; String get meterId;/// Calendar day (UTC midnight). A meter has at most one reading a day.
 DateTime get takenAt;/// The day zone for day/night meters.
 Decimal get value; ReadingSource get source; Decimal? get valueNight; String? get photoId; String? get note;
/// Create a copy of Reading
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReadingCopyWith<Reading> get copyWith => _$ReadingCopyWithImpl<Reading>(this as Reading, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Reading;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Reading&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.meterId, _this.meterId) || other.meterId == _this.meterId)&&(identical(other.takenAt, _this.takenAt) || other.takenAt == _this.takenAt)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.valueNight, _this.valueNight) || other.valueNight == _this.valueNight)&&(identical(other.photoId, _this.photoId) || other.photoId == _this.photoId)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as Reading;
  return Object.hash(runtimeType,_this.id,_this.meterId,_this.takenAt,_this.value,_this.source,_this.valueNight,_this.photoId,_this.note);
}

@override
String toString() {
  final _this = this as Reading;
  return 'Reading(id: ${_this.id}, meterId: ${_this.meterId}, takenAt: ${_this.takenAt}, value: ${_this.value}, source: ${_this.source}, valueNight: ${_this.valueNight}, photoId: ${_this.photoId}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $ReadingCopyWith<$Res>  {
  factory $ReadingCopyWith(Reading value, $Res Function(Reading) _then) = _$ReadingCopyWithImpl;
@useResult
$Res call({
 String id, String meterId, DateTime takenAt, Decimal value, ReadingSource source, Decimal? valueNight, String? photoId, String? note
});




}
/// @nodoc
class _$ReadingCopyWithImpl<$Res>
    implements $ReadingCopyWith<$Res> {
  _$ReadingCopyWithImpl(this._self, this._then);

  final Reading _self;
  final $Res Function(Reading) _then;

/// Create a copy of Reading
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? meterId = null,Object? takenAt = null,Object? value = null,Object? source = null,Object? valueNight = freezed,Object? photoId = freezed,Object? note = freezed,}) {
  return _then(Reading(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,meterId: null == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String,takenAt: null == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as Decimal,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ReadingSource,valueNight: freezed == valueNight ? _self.valueNight : valueNight // ignore: cast_nullable_to_non_nullable
as Decimal?,photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Reading].
extension ReadingPatterns on Reading {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Reading value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Reading() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Reading value)  $default,){
final _that = this;
switch (_that) {
case _Reading():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Reading value)?  $default,){
final _that = this;
switch (_that) {
case _Reading() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String meterId,  DateTime takenAt,  Decimal value,  ReadingSource source,  Decimal? valueNight,  String? photoId,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Reading() when $default != null:
return $default(_that.id,_that.meterId,_that.takenAt,_that.value,_that.source,_that.valueNight,_that.photoId,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String meterId,  DateTime takenAt,  Decimal value,  ReadingSource source,  Decimal? valueNight,  String? photoId,  String? note)  $default,) {final _that = this;
switch (_that) {
case _Reading():
return $default(_that.id,_that.meterId,_that.takenAt,_that.value,_that.source,_that.valueNight,_that.photoId,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String meterId,  DateTime takenAt,  Decimal value,  ReadingSource source,  Decimal? valueNight,  String? photoId,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _Reading() when $default != null:
return $default(_that.id,_that.meterId,_that.takenAt,_that.value,_that.source,_that.valueNight,_that.photoId,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _Reading implements Reading {
  const _Reading({required this.id, required this.meterId, required this.takenAt, required this.value, required this.source, this.valueNight, this.photoId, this.note});
  

@override final  String id;
@override final  String meterId;
/// Calendar day (UTC midnight). A meter has at most one reading a day.
@override final  DateTime takenAt;
/// The day zone for day/night meters.
@override final  Decimal value;
@override final  ReadingSource source;
@override final  Decimal? valueNight;
@override final  String? photoId;
@override final  String? note;

/// Create a copy of Reading
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReadingCopyWith<_Reading> get copyWith => __$ReadingCopyWithImpl<_Reading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Reading&&(identical(other.id, id) || other.id == id)&&(identical(other.meterId, meterId) || other.meterId == meterId)&&(identical(other.takenAt, takenAt) || other.takenAt == takenAt)&&(identical(other.value, value) || other.value == value)&&(identical(other.source, source) || other.source == source)&&(identical(other.valueNight, valueNight) || other.valueNight == valueNight)&&(identical(other.photoId, photoId) || other.photoId == photoId)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,meterId,takenAt,value,source,valueNight,photoId,note);
}

@override
String toString() {
    return 'Reading(id: $id, meterId: $meterId, takenAt: $takenAt, value: $value, source: $source, valueNight: $valueNight, photoId: $photoId, note: $note)';
}


}

/// @nodoc
abstract mixin class _$ReadingCopyWith<$Res> implements $ReadingCopyWith<$Res> {
  factory _$ReadingCopyWith(_Reading value, $Res Function(_Reading) _then) = __$ReadingCopyWithImpl;
@override @useResult
$Res call({
 String id, String meterId, DateTime takenAt, Decimal value, ReadingSource source, Decimal? valueNight, String? photoId, String? note
});




}
/// @nodoc
class __$ReadingCopyWithImpl<$Res>
    implements _$ReadingCopyWith<$Res> {
  __$ReadingCopyWithImpl(this._self, this._then);

  final _Reading _self;
  final $Res Function(_Reading) _then;

/// Create a copy of Reading
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? meterId = null,Object? takenAt = null,Object? value = null,Object? source = null,Object? valueNight = freezed,Object? photoId = freezed,Object? note = freezed,}) {
  return _then(_Reading(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,meterId: null == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String,takenAt: null == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as Decimal,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ReadingSource,valueNight: freezed == valueNight ? _self.valueNight : valueNight // ignore: cast_nullable_to_non_nullable
as Decimal?,photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ReadingDraft {

 String get meterId; DateTime get takenAt; Decimal get value; ReadingSource get source; Decimal? get valueNight; String? get photoId; String? get note;
/// Create a copy of ReadingDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReadingDraftCopyWith<ReadingDraft> get copyWith => _$ReadingDraftCopyWithImpl<ReadingDraft>(this as ReadingDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReadingDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReadingDraft&&(identical(other.meterId, _this.meterId) || other.meterId == _this.meterId)&&(identical(other.takenAt, _this.takenAt) || other.takenAt == _this.takenAt)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.valueNight, _this.valueNight) || other.valueNight == _this.valueNight)&&(identical(other.photoId, _this.photoId) || other.photoId == _this.photoId)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as ReadingDraft;
  return Object.hash(runtimeType,_this.meterId,_this.takenAt,_this.value,_this.source,_this.valueNight,_this.photoId,_this.note);
}

@override
String toString() {
  final _this = this as ReadingDraft;
  return 'ReadingDraft(meterId: ${_this.meterId}, takenAt: ${_this.takenAt}, value: ${_this.value}, source: ${_this.source}, valueNight: ${_this.valueNight}, photoId: ${_this.photoId}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $ReadingDraftCopyWith<$Res>  {
  factory $ReadingDraftCopyWith(ReadingDraft value, $Res Function(ReadingDraft) _then) = _$ReadingDraftCopyWithImpl;
@useResult
$Res call({
 String meterId, DateTime takenAt, Decimal value, ReadingSource source, Decimal? valueNight, String? photoId, String? note
});




}
/// @nodoc
class _$ReadingDraftCopyWithImpl<$Res>
    implements $ReadingDraftCopyWith<$Res> {
  _$ReadingDraftCopyWithImpl(this._self, this._then);

  final ReadingDraft _self;
  final $Res Function(ReadingDraft) _then;

/// Create a copy of ReadingDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meterId = null,Object? takenAt = null,Object? value = null,Object? source = null,Object? valueNight = freezed,Object? photoId = freezed,Object? note = freezed,}) {
  return _then(ReadingDraft(
meterId: null == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String,takenAt: null == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as Decimal,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ReadingSource,valueNight: freezed == valueNight ? _self.valueNight : valueNight // ignore: cast_nullable_to_non_nullable
as Decimal?,photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReadingDraft].
extension ReadingDraftPatterns on ReadingDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReadingDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReadingDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReadingDraft value)  $default,){
final _that = this;
switch (_that) {
case _ReadingDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReadingDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ReadingDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String meterId,  DateTime takenAt,  Decimal value,  ReadingSource source,  Decimal? valueNight,  String? photoId,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReadingDraft() when $default != null:
return $default(_that.meterId,_that.takenAt,_that.value,_that.source,_that.valueNight,_that.photoId,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String meterId,  DateTime takenAt,  Decimal value,  ReadingSource source,  Decimal? valueNight,  String? photoId,  String? note)  $default,) {final _that = this;
switch (_that) {
case _ReadingDraft():
return $default(_that.meterId,_that.takenAt,_that.value,_that.source,_that.valueNight,_that.photoId,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String meterId,  DateTime takenAt,  Decimal value,  ReadingSource source,  Decimal? valueNight,  String? photoId,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _ReadingDraft() when $default != null:
return $default(_that.meterId,_that.takenAt,_that.value,_that.source,_that.valueNight,_that.photoId,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _ReadingDraft implements ReadingDraft {
  const _ReadingDraft({required this.meterId, required this.takenAt, required this.value, this.source = ReadingSource.manual, this.valueNight, this.photoId, this.note});
  

@override final  String meterId;
@override final  DateTime takenAt;
@override final  Decimal value;
@override@JsonKey() final  ReadingSource source;
@override final  Decimal? valueNight;
@override final  String? photoId;
@override final  String? note;

/// Create a copy of ReadingDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReadingDraftCopyWith<_ReadingDraft> get copyWith => __$ReadingDraftCopyWithImpl<_ReadingDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReadingDraft&&(identical(other.meterId, meterId) || other.meterId == meterId)&&(identical(other.takenAt, takenAt) || other.takenAt == takenAt)&&(identical(other.value, value) || other.value == value)&&(identical(other.source, source) || other.source == source)&&(identical(other.valueNight, valueNight) || other.valueNight == valueNight)&&(identical(other.photoId, photoId) || other.photoId == photoId)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,meterId,takenAt,value,source,valueNight,photoId,note);
}

@override
String toString() {
    return 'ReadingDraft(meterId: $meterId, takenAt: $takenAt, value: $value, source: $source, valueNight: $valueNight, photoId: $photoId, note: $note)';
}


}

/// @nodoc
abstract mixin class _$ReadingDraftCopyWith<$Res> implements $ReadingDraftCopyWith<$Res> {
  factory _$ReadingDraftCopyWith(_ReadingDraft value, $Res Function(_ReadingDraft) _then) = __$ReadingDraftCopyWithImpl;
@override @useResult
$Res call({
 String meterId, DateTime takenAt, Decimal value, ReadingSource source, Decimal? valueNight, String? photoId, String? note
});




}
/// @nodoc
class __$ReadingDraftCopyWithImpl<$Res>
    implements _$ReadingDraftCopyWith<$Res> {
  __$ReadingDraftCopyWithImpl(this._self, this._then);

  final _ReadingDraft _self;
  final $Res Function(_ReadingDraft) _then;

/// Create a copy of ReadingDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meterId = null,Object? takenAt = null,Object? value = null,Object? source = null,Object? valueNight = freezed,Object? photoId = freezed,Object? note = freezed,}) {
  return _then(_ReadingDraft(
meterId: null == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String,takenAt: null == takenAt ? _self.takenAt : takenAt // ignore: cast_nullable_to_non_nullable
as DateTime,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as Decimal,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ReadingSource,valueNight: freezed == valueNight ? _self.valueNight : valueNight // ignore: cast_nullable_to_non_nullable
as Decimal?,photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
