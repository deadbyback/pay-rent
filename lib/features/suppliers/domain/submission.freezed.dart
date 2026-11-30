// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'submission.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Submission {

 String get id; String get meterId; String get readingId; DateTime get submittedAt; ChannelKind? get channel;/// Request number or the bot's reply.
 String? get confirmation;/// Screenshot of the reply.
 String? get photoId;
/// Create a copy of Submission
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmissionCopyWith<Submission> get copyWith => _$SubmissionCopyWithImpl<Submission>(this as Submission, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Submission;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Submission&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.meterId, _this.meterId) || other.meterId == _this.meterId)&&(identical(other.readingId, _this.readingId) || other.readingId == _this.readingId)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.channel, _this.channel) || other.channel == _this.channel)&&(identical(other.confirmation, _this.confirmation) || other.confirmation == _this.confirmation)&&(identical(other.photoId, _this.photoId) || other.photoId == _this.photoId));
}


@override
int get hashCode {
  final _this = this as Submission;
  return Object.hash(runtimeType,_this.id,_this.meterId,_this.readingId,_this.submittedAt,_this.channel,_this.confirmation,_this.photoId);
}

@override
String toString() {
  final _this = this as Submission;
  return 'Submission(id: ${_this.id}, meterId: ${_this.meterId}, readingId: ${_this.readingId}, submittedAt: ${_this.submittedAt}, channel: ${_this.channel}, confirmation: ${_this.confirmation}, photoId: ${_this.photoId})';
}


}

/// @nodoc
abstract mixin class $SubmissionCopyWith<$Res>  {
  factory $SubmissionCopyWith(Submission value, $Res Function(Submission) _then) = _$SubmissionCopyWithImpl;
@useResult
$Res call({
 String id, String meterId, String readingId, DateTime submittedAt, ChannelKind? channel, String? confirmation, String? photoId
});




}
/// @nodoc
class _$SubmissionCopyWithImpl<$Res>
    implements $SubmissionCopyWith<$Res> {
  _$SubmissionCopyWithImpl(this._self, this._then);

  final Submission _self;
  final $Res Function(Submission) _then;

/// Create a copy of Submission
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? meterId = null,Object? readingId = null,Object? submittedAt = null,Object? channel = freezed,Object? confirmation = freezed,Object? photoId = freezed,}) {
  return _then(Submission(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,meterId: null == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String,readingId: null == readingId ? _self.readingId : readingId // ignore: cast_nullable_to_non_nullable
as String,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,channel: freezed == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as ChannelKind?,confirmation: freezed == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as String?,photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Submission].
extension SubmissionPatterns on Submission {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Submission value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Submission() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Submission value)  $default,){
final _that = this;
switch (_that) {
case _Submission():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Submission value)?  $default,){
final _that = this;
switch (_that) {
case _Submission() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String meterId,  String readingId,  DateTime submittedAt,  ChannelKind? channel,  String? confirmation,  String? photoId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Submission() when $default != null:
return $default(_that.id,_that.meterId,_that.readingId,_that.submittedAt,_that.channel,_that.confirmation,_that.photoId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String meterId,  String readingId,  DateTime submittedAt,  ChannelKind? channel,  String? confirmation,  String? photoId)  $default,) {final _that = this;
switch (_that) {
case _Submission():
return $default(_that.id,_that.meterId,_that.readingId,_that.submittedAt,_that.channel,_that.confirmation,_that.photoId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String meterId,  String readingId,  DateTime submittedAt,  ChannelKind? channel,  String? confirmation,  String? photoId)?  $default,) {final _that = this;
switch (_that) {
case _Submission() when $default != null:
return $default(_that.id,_that.meterId,_that.readingId,_that.submittedAt,_that.channel,_that.confirmation,_that.photoId);case _:
  return null;

}
}

}

/// @nodoc


class _Submission implements Submission {
  const _Submission({required this.id, required this.meterId, required this.readingId, required this.submittedAt, this.channel, this.confirmation, this.photoId});
  

@override final  String id;
@override final  String meterId;
@override final  String readingId;
@override final  DateTime submittedAt;
@override final  ChannelKind? channel;
/// Request number or the bot's reply.
@override final  String? confirmation;
/// Screenshot of the reply.
@override final  String? photoId;

/// Create a copy of Submission
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmissionCopyWith<_Submission> get copyWith => __$SubmissionCopyWithImpl<_Submission>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Submission&&(identical(other.id, id) || other.id == id)&&(identical(other.meterId, meterId) || other.meterId == meterId)&&(identical(other.readingId, readingId) || other.readingId == readingId)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.channel, channel) || other.channel == channel)&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&(identical(other.photoId, photoId) || other.photoId == photoId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,meterId,readingId,submittedAt,channel,confirmation,photoId);
}

@override
String toString() {
    return 'Submission(id: $id, meterId: $meterId, readingId: $readingId, submittedAt: $submittedAt, channel: $channel, confirmation: $confirmation, photoId: $photoId)';
}


}

/// @nodoc
abstract mixin class _$SubmissionCopyWith<$Res> implements $SubmissionCopyWith<$Res> {
  factory _$SubmissionCopyWith(_Submission value, $Res Function(_Submission) _then) = __$SubmissionCopyWithImpl;
@override @useResult
$Res call({
 String id, String meterId, String readingId, DateTime submittedAt, ChannelKind? channel, String? confirmation, String? photoId
});




}
/// @nodoc
class __$SubmissionCopyWithImpl<$Res>
    implements _$SubmissionCopyWith<$Res> {
  __$SubmissionCopyWithImpl(this._self, this._then);

  final _Submission _self;
  final $Res Function(_Submission) _then;

/// Create a copy of Submission
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? meterId = null,Object? readingId = null,Object? submittedAt = null,Object? channel = freezed,Object? confirmation = freezed,Object? photoId = freezed,}) {
  return _then(_Submission(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,meterId: null == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String,readingId: null == readingId ? _self.readingId : readingId // ignore: cast_nullable_to_non_nullable
as String,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,channel: freezed == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as ChannelKind?,confirmation: freezed == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as String?,photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SubmissionDraft {

 String get meterId; String get readingId; DateTime get submittedAt; ChannelKind? get channel; String? get confirmation; String? get photoId;
/// Create a copy of SubmissionDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmissionDraftCopyWith<SubmissionDraft> get copyWith => _$SubmissionDraftCopyWithImpl<SubmissionDraft>(this as SubmissionDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubmissionDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmissionDraft&&(identical(other.meterId, _this.meterId) || other.meterId == _this.meterId)&&(identical(other.readingId, _this.readingId) || other.readingId == _this.readingId)&&(identical(other.submittedAt, _this.submittedAt) || other.submittedAt == _this.submittedAt)&&(identical(other.channel, _this.channel) || other.channel == _this.channel)&&(identical(other.confirmation, _this.confirmation) || other.confirmation == _this.confirmation)&&(identical(other.photoId, _this.photoId) || other.photoId == _this.photoId));
}


@override
int get hashCode {
  final _this = this as SubmissionDraft;
  return Object.hash(runtimeType,_this.meterId,_this.readingId,_this.submittedAt,_this.channel,_this.confirmation,_this.photoId);
}

@override
String toString() {
  final _this = this as SubmissionDraft;
  return 'SubmissionDraft(meterId: ${_this.meterId}, readingId: ${_this.readingId}, submittedAt: ${_this.submittedAt}, channel: ${_this.channel}, confirmation: ${_this.confirmation}, photoId: ${_this.photoId})';
}


}

/// @nodoc
abstract mixin class $SubmissionDraftCopyWith<$Res>  {
  factory $SubmissionDraftCopyWith(SubmissionDraft value, $Res Function(SubmissionDraft) _then) = _$SubmissionDraftCopyWithImpl;
@useResult
$Res call({
 String meterId, String readingId, DateTime submittedAt, ChannelKind? channel, String? confirmation, String? photoId
});




}
/// @nodoc
class _$SubmissionDraftCopyWithImpl<$Res>
    implements $SubmissionDraftCopyWith<$Res> {
  _$SubmissionDraftCopyWithImpl(this._self, this._then);

  final SubmissionDraft _self;
  final $Res Function(SubmissionDraft) _then;

/// Create a copy of SubmissionDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meterId = null,Object? readingId = null,Object? submittedAt = null,Object? channel = freezed,Object? confirmation = freezed,Object? photoId = freezed,}) {
  return _then(SubmissionDraft(
meterId: null == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String,readingId: null == readingId ? _self.readingId : readingId // ignore: cast_nullable_to_non_nullable
as String,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,channel: freezed == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as ChannelKind?,confirmation: freezed == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as String?,photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SubmissionDraft].
extension SubmissionDraftPatterns on SubmissionDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubmissionDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmissionDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubmissionDraft value)  $default,){
final _that = this;
switch (_that) {
case _SubmissionDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubmissionDraft value)?  $default,){
final _that = this;
switch (_that) {
case _SubmissionDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String meterId,  String readingId,  DateTime submittedAt,  ChannelKind? channel,  String? confirmation,  String? photoId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubmissionDraft() when $default != null:
return $default(_that.meterId,_that.readingId,_that.submittedAt,_that.channel,_that.confirmation,_that.photoId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String meterId,  String readingId,  DateTime submittedAt,  ChannelKind? channel,  String? confirmation,  String? photoId)  $default,) {final _that = this;
switch (_that) {
case _SubmissionDraft():
return $default(_that.meterId,_that.readingId,_that.submittedAt,_that.channel,_that.confirmation,_that.photoId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String meterId,  String readingId,  DateTime submittedAt,  ChannelKind? channel,  String? confirmation,  String? photoId)?  $default,) {final _that = this;
switch (_that) {
case _SubmissionDraft() when $default != null:
return $default(_that.meterId,_that.readingId,_that.submittedAt,_that.channel,_that.confirmation,_that.photoId);case _:
  return null;

}
}

}

/// @nodoc


class _SubmissionDraft implements SubmissionDraft {
  const _SubmissionDraft({required this.meterId, required this.readingId, required this.submittedAt, this.channel, this.confirmation, this.photoId});
  

@override final  String meterId;
@override final  String readingId;
@override final  DateTime submittedAt;
@override final  ChannelKind? channel;
@override final  String? confirmation;
@override final  String? photoId;

/// Create a copy of SubmissionDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmissionDraftCopyWith<_SubmissionDraft> get copyWith => __$SubmissionDraftCopyWithImpl<_SubmissionDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmissionDraft&&(identical(other.meterId, meterId) || other.meterId == meterId)&&(identical(other.readingId, readingId) || other.readingId == readingId)&&(identical(other.submittedAt, submittedAt) || other.submittedAt == submittedAt)&&(identical(other.channel, channel) || other.channel == channel)&&(identical(other.confirmation, confirmation) || other.confirmation == confirmation)&&(identical(other.photoId, photoId) || other.photoId == photoId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,meterId,readingId,submittedAt,channel,confirmation,photoId);
}

@override
String toString() {
    return 'SubmissionDraft(meterId: $meterId, readingId: $readingId, submittedAt: $submittedAt, channel: $channel, confirmation: $confirmation, photoId: $photoId)';
}


}

/// @nodoc
abstract mixin class _$SubmissionDraftCopyWith<$Res> implements $SubmissionDraftCopyWith<$Res> {
  factory _$SubmissionDraftCopyWith(_SubmissionDraft value, $Res Function(_SubmissionDraft) _then) = __$SubmissionDraftCopyWithImpl;
@override @useResult
$Res call({
 String meterId, String readingId, DateTime submittedAt, ChannelKind? channel, String? confirmation, String? photoId
});




}
/// @nodoc
class __$SubmissionDraftCopyWithImpl<$Res>
    implements _$SubmissionDraftCopyWith<$Res> {
  __$SubmissionDraftCopyWithImpl(this._self, this._then);

  final _SubmissionDraft _self;
  final $Res Function(_SubmissionDraft) _then;

/// Create a copy of SubmissionDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meterId = null,Object? readingId = null,Object? submittedAt = null,Object? channel = freezed,Object? confirmation = freezed,Object? photoId = freezed,}) {
  return _then(_SubmissionDraft(
meterId: null == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String,readingId: null == readingId ? _self.readingId : readingId // ignore: cast_nullable_to_non_nullable
as String,submittedAt: null == submittedAt ? _self.submittedAt : submittedAt // ignore: cast_nullable_to_non_nullable
as DateTime,channel: freezed == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as ChannelKind?,confirmation: freezed == confirmation ? _self.confirmation : confirmation // ignore: cast_nullable_to_non_nullable
as String?,photoId: freezed == photoId ? _self.photoId : photoId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
