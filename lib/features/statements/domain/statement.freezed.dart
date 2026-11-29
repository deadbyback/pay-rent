// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'statement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StatementLine {

 String get chargeId; String get title; ChargeKind get kind;/// A meter unit such as `kWh`, or one of [QuantityUnits].
 String get unit; String? get meterId; Decimal? get quantity; Decimal? get unitPrice;/// quantity × price rounded to kopiykas; null while [issue] is set.
 Money? get amount;/// The meter values the consumption was taken from, when it came from
/// one meter and one zone.
 Decimal? get prevValue; Decimal? get currValue; String? get prevReadingId; String? get currReadingId; Money get adjustment; String? get comment; LineIssue? get issue;
/// Create a copy of StatementLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatementLineCopyWith<StatementLine> get copyWith => _$StatementLineCopyWithImpl<StatementLine>(this as StatementLine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StatementLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatementLine&&(identical(other.chargeId, _this.chargeId) || other.chargeId == _this.chargeId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.meterId, _this.meterId) || other.meterId == _this.meterId)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.prevValue, _this.prevValue) || other.prevValue == _this.prevValue)&&(identical(other.currValue, _this.currValue) || other.currValue == _this.currValue)&&(identical(other.prevReadingId, _this.prevReadingId) || other.prevReadingId == _this.prevReadingId)&&(identical(other.currReadingId, _this.currReadingId) || other.currReadingId == _this.currReadingId)&&(identical(other.adjustment, _this.adjustment) || other.adjustment == _this.adjustment)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.issue, _this.issue) || other.issue == _this.issue));
}


@override
int get hashCode {
  final _this = this as StatementLine;
  return Object.hash(runtimeType,_this.chargeId,_this.title,_this.kind,_this.unit,_this.meterId,_this.quantity,_this.unitPrice,_this.amount,_this.prevValue,_this.currValue,_this.prevReadingId,_this.currReadingId,_this.adjustment,_this.comment,_this.issue);
}

@override
String toString() {
  final _this = this as StatementLine;
  return 'StatementLine(chargeId: ${_this.chargeId}, title: ${_this.title}, kind: ${_this.kind}, unit: ${_this.unit}, meterId: ${_this.meterId}, quantity: ${_this.quantity}, unitPrice: ${_this.unitPrice}, amount: ${_this.amount}, prevValue: ${_this.prevValue}, currValue: ${_this.currValue}, prevReadingId: ${_this.prevReadingId}, currReadingId: ${_this.currReadingId}, adjustment: ${_this.adjustment}, comment: ${_this.comment}, issue: ${_this.issue})';
}


}

/// @nodoc
abstract mixin class $StatementLineCopyWith<$Res>  {
  factory $StatementLineCopyWith(StatementLine value, $Res Function(StatementLine) _then) = _$StatementLineCopyWithImpl;
@useResult
$Res call({
 String chargeId, String title, ChargeKind kind, String unit, String? meterId, Decimal? quantity, Decimal? unitPrice, Money? amount, Decimal? prevValue, Decimal? currValue, String? prevReadingId, String? currReadingId, Money adjustment, String? comment, LineIssue? issue
});




}
/// @nodoc
class _$StatementLineCopyWithImpl<$Res>
    implements $StatementLineCopyWith<$Res> {
  _$StatementLineCopyWithImpl(this._self, this._then);

  final StatementLine _self;
  final $Res Function(StatementLine) _then;

/// Create a copy of StatementLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? chargeId = null,Object? title = null,Object? kind = null,Object? unit = null,Object? meterId = freezed,Object? quantity = freezed,Object? unitPrice = freezed,Object? amount = freezed,Object? prevValue = freezed,Object? currValue = freezed,Object? prevReadingId = freezed,Object? currReadingId = freezed,Object? adjustment = null,Object? comment = freezed,Object? issue = freezed,}) {
  return _then(StatementLine(
chargeId: null == chargeId ? _self.chargeId : chargeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChargeKind,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,meterId: freezed == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Decimal?,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Decimal?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Money?,prevValue: freezed == prevValue ? _self.prevValue : prevValue // ignore: cast_nullable_to_non_nullable
as Decimal?,currValue: freezed == currValue ? _self.currValue : currValue // ignore: cast_nullable_to_non_nullable
as Decimal?,prevReadingId: freezed == prevReadingId ? _self.prevReadingId : prevReadingId // ignore: cast_nullable_to_non_nullable
as String?,currReadingId: freezed == currReadingId ? _self.currReadingId : currReadingId // ignore: cast_nullable_to_non_nullable
as String?,adjustment: null == adjustment ? _self.adjustment : adjustment // ignore: cast_nullable_to_non_nullable
as Money,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,issue: freezed == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as LineIssue?,
  ));
}

}


/// Adds pattern-matching-related methods to [StatementLine].
extension StatementLinePatterns on StatementLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StatementLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StatementLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StatementLine value)  $default,){
final _that = this;
switch (_that) {
case _StatementLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StatementLine value)?  $default,){
final _that = this;
switch (_that) {
case _StatementLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String chargeId,  String title,  ChargeKind kind,  String unit,  String? meterId,  Decimal? quantity,  Decimal? unitPrice,  Money? amount,  Decimal? prevValue,  Decimal? currValue,  String? prevReadingId,  String? currReadingId,  Money adjustment,  String? comment,  LineIssue? issue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StatementLine() when $default != null:
return $default(_that.chargeId,_that.title,_that.kind,_that.unit,_that.meterId,_that.quantity,_that.unitPrice,_that.amount,_that.prevValue,_that.currValue,_that.prevReadingId,_that.currReadingId,_that.adjustment,_that.comment,_that.issue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String chargeId,  String title,  ChargeKind kind,  String unit,  String? meterId,  Decimal? quantity,  Decimal? unitPrice,  Money? amount,  Decimal? prevValue,  Decimal? currValue,  String? prevReadingId,  String? currReadingId,  Money adjustment,  String? comment,  LineIssue? issue)  $default,) {final _that = this;
switch (_that) {
case _StatementLine():
return $default(_that.chargeId,_that.title,_that.kind,_that.unit,_that.meterId,_that.quantity,_that.unitPrice,_that.amount,_that.prevValue,_that.currValue,_that.prevReadingId,_that.currReadingId,_that.adjustment,_that.comment,_that.issue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String chargeId,  String title,  ChargeKind kind,  String unit,  String? meterId,  Decimal? quantity,  Decimal? unitPrice,  Money? amount,  Decimal? prevValue,  Decimal? currValue,  String? prevReadingId,  String? currReadingId,  Money adjustment,  String? comment,  LineIssue? issue)?  $default,) {final _that = this;
switch (_that) {
case _StatementLine() when $default != null:
return $default(_that.chargeId,_that.title,_that.kind,_that.unit,_that.meterId,_that.quantity,_that.unitPrice,_that.amount,_that.prevValue,_that.currValue,_that.prevReadingId,_that.currReadingId,_that.adjustment,_that.comment,_that.issue);case _:
  return null;

}
}

}

/// @nodoc


class _StatementLine extends StatementLine {
  const _StatementLine({required this.chargeId, required this.title, required this.kind, required this.unit, this.meterId, this.quantity, this.unitPrice, this.amount, this.prevValue, this.currValue, this.prevReadingId, this.currReadingId, this.adjustment = Money.zero, this.comment, this.issue}): super._();
  

@override final  String chargeId;
@override final  String title;
@override final  ChargeKind kind;
/// A meter unit such as `kWh`, or one of [QuantityUnits].
@override final  String unit;
@override final  String? meterId;
@override final  Decimal? quantity;
@override final  Decimal? unitPrice;
/// quantity × price rounded to kopiykas; null while [issue] is set.
@override final  Money? amount;
/// The meter values the consumption was taken from, when it came from
/// one meter and one zone.
@override final  Decimal? prevValue;
@override final  Decimal? currValue;
@override final  String? prevReadingId;
@override final  String? currReadingId;
@override@JsonKey() final  Money adjustment;
@override final  String? comment;
@override final  LineIssue? issue;

/// Create a copy of StatementLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StatementLineCopyWith<_StatementLine> get copyWith => __$StatementLineCopyWithImpl<_StatementLine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StatementLine&&(identical(other.chargeId, chargeId) || other.chargeId == chargeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.meterId, meterId) || other.meterId == meterId)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.prevValue, prevValue) || other.prevValue == prevValue)&&(identical(other.currValue, currValue) || other.currValue == currValue)&&(identical(other.prevReadingId, prevReadingId) || other.prevReadingId == prevReadingId)&&(identical(other.currReadingId, currReadingId) || other.currReadingId == currReadingId)&&(identical(other.adjustment, adjustment) || other.adjustment == adjustment)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.issue, issue) || other.issue == issue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,chargeId,title,kind,unit,meterId,quantity,unitPrice,amount,prevValue,currValue,prevReadingId,currReadingId,adjustment,comment,issue);
}

@override
String toString() {
    return 'StatementLine(chargeId: $chargeId, title: $title, kind: $kind, unit: $unit, meterId: $meterId, quantity: $quantity, unitPrice: $unitPrice, amount: $amount, prevValue: $prevValue, currValue: $currValue, prevReadingId: $prevReadingId, currReadingId: $currReadingId, adjustment: $adjustment, comment: $comment, issue: $issue)';
}


}

/// @nodoc
abstract mixin class _$StatementLineCopyWith<$Res> implements $StatementLineCopyWith<$Res> {
  factory _$StatementLineCopyWith(_StatementLine value, $Res Function(_StatementLine) _then) = __$StatementLineCopyWithImpl;
@override @useResult
$Res call({
 String chargeId, String title, ChargeKind kind, String unit, String? meterId, Decimal? quantity, Decimal? unitPrice, Money? amount, Decimal? prevValue, Decimal? currValue, String? prevReadingId, String? currReadingId, Money adjustment, String? comment, LineIssue? issue
});




}
/// @nodoc
class __$StatementLineCopyWithImpl<$Res>
    implements _$StatementLineCopyWith<$Res> {
  __$StatementLineCopyWithImpl(this._self, this._then);

  final _StatementLine _self;
  final $Res Function(_StatementLine) _then;

/// Create a copy of StatementLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? chargeId = null,Object? title = null,Object? kind = null,Object? unit = null,Object? meterId = freezed,Object? quantity = freezed,Object? unitPrice = freezed,Object? amount = freezed,Object? prevValue = freezed,Object? currValue = freezed,Object? prevReadingId = freezed,Object? currReadingId = freezed,Object? adjustment = null,Object? comment = freezed,Object? issue = freezed,}) {
  return _then(_StatementLine(
chargeId: null == chargeId ? _self.chargeId : chargeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChargeKind,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,meterId: freezed == meterId ? _self.meterId : meterId // ignore: cast_nullable_to_non_nullable
as String?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as Decimal?,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Decimal?,amount: freezed == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as Money?,prevValue: freezed == prevValue ? _self.prevValue : prevValue // ignore: cast_nullable_to_non_nullable
as Decimal?,currValue: freezed == currValue ? _self.currValue : currValue // ignore: cast_nullable_to_non_nullable
as Decimal?,prevReadingId: freezed == prevReadingId ? _self.prevReadingId : prevReadingId // ignore: cast_nullable_to_non_nullable
as String?,currReadingId: freezed == currReadingId ? _self.currReadingId : currReadingId // ignore: cast_nullable_to_non_nullable
as String?,adjustment: null == adjustment ? _self.adjustment : adjustment // ignore: cast_nullable_to_non_nullable
as Money,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,issue: freezed == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as LineIssue?,
  ));
}


}

/// @nodoc
mixin _$Statement {

 String get propertyId; BillingPeriod get period; StatementStatus get status; List<StatementLine> get lines;/// The stored row; `null` for a draft nobody has adjusted yet.
 String? get id; DateTime? get closedAt;/// The day of the latest payment.
 DateTime? get paidAt;/// Sum of all payments.
 Money? get paid;
/// Create a copy of Statement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatementCopyWith<Statement> get copyWith => _$StatementCopyWithImpl<Statement>(this as Statement, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Statement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Statement&&(identical(other.propertyId, _this.propertyId) || other.propertyId == _this.propertyId)&&(identical(other.period, _this.period) || other.period == _this.period)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.paid, _this.paid) || other.paid == _this.paid));
}


@override
int get hashCode {
  final _this = this as Statement;
  return Object.hash(runtimeType,_this.propertyId,_this.period,_this.status,const DeepCollectionEquality().hash(_this.lines),_this.id,_this.closedAt,_this.paidAt,_this.paid);
}

@override
String toString() {
  final _this = this as Statement;
  return 'Statement(propertyId: ${_this.propertyId}, period: ${_this.period}, status: ${_this.status}, lines: ${_this.lines}, id: ${_this.id}, closedAt: ${_this.closedAt}, paidAt: ${_this.paidAt}, paid: ${_this.paid})';
}


}

/// @nodoc
abstract mixin class $StatementCopyWith<$Res>  {
  factory $StatementCopyWith(Statement value, $Res Function(Statement) _then) = _$StatementCopyWithImpl;
@useResult
$Res call({
 String propertyId, BillingPeriod period, StatementStatus status, List<StatementLine> lines, String? id, DateTime? closedAt, DateTime? paidAt, Money? paid
});




}
/// @nodoc
class _$StatementCopyWithImpl<$Res>
    implements $StatementCopyWith<$Res> {
  _$StatementCopyWithImpl(this._self, this._then);

  final Statement _self;
  final $Res Function(Statement) _then;

/// Create a copy of Statement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? propertyId = null,Object? period = null,Object? status = null,Object? lines = null,Object? id = freezed,Object? closedAt = freezed,Object? paidAt = freezed,Object? paid = freezed,}) {
  return _then(Statement(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as BillingPeriod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StatementStatus,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<StatementLine>,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paid: freezed == paid ? _self.paid : paid // ignore: cast_nullable_to_non_nullable
as Money?,
  ));
}

}


/// Adds pattern-matching-related methods to [Statement].
extension StatementPatterns on Statement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Statement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Statement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Statement value)  $default,){
final _that = this;
switch (_that) {
case _Statement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Statement value)?  $default,){
final _that = this;
switch (_that) {
case _Statement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String propertyId,  BillingPeriod period,  StatementStatus status,  List<StatementLine> lines,  String? id,  DateTime? closedAt,  DateTime? paidAt,  Money? paid)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Statement() when $default != null:
return $default(_that.propertyId,_that.period,_that.status,_that.lines,_that.id,_that.closedAt,_that.paidAt,_that.paid);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String propertyId,  BillingPeriod period,  StatementStatus status,  List<StatementLine> lines,  String? id,  DateTime? closedAt,  DateTime? paidAt,  Money? paid)  $default,) {final _that = this;
switch (_that) {
case _Statement():
return $default(_that.propertyId,_that.period,_that.status,_that.lines,_that.id,_that.closedAt,_that.paidAt,_that.paid);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String propertyId,  BillingPeriod period,  StatementStatus status,  List<StatementLine> lines,  String? id,  DateTime? closedAt,  DateTime? paidAt,  Money? paid)?  $default,) {final _that = this;
switch (_that) {
case _Statement() when $default != null:
return $default(_that.propertyId,_that.period,_that.status,_that.lines,_that.id,_that.closedAt,_that.paidAt,_that.paid);case _:
  return null;

}
}

}

/// @nodoc


class _Statement extends Statement {
  const _Statement({required this.propertyId, required this.period, required this.status, required  List<StatementLine> lines, this.id, this.closedAt, this.paidAt, this.paid}): _lines = lines,super._();
  

@override final  String propertyId;
@override final  BillingPeriod period;
@override final  StatementStatus status;
 final  List<StatementLine> _lines;
@override List<StatementLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// The stored row; `null` for a draft nobody has adjusted yet.
@override final  String? id;
@override final  DateTime? closedAt;
/// The day of the latest payment.
@override final  DateTime? paidAt;
/// Sum of all payments.
@override final  Money? paid;

/// Create a copy of Statement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StatementCopyWith<_Statement> get copyWith => __$StatementCopyWithImpl<_Statement>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Statement&&(identical(other.propertyId, propertyId) || other.propertyId == propertyId)&&(identical(other.period, period) || other.period == period)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.id, id) || other.id == id)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.paid, paid) || other.paid == paid));
}


@override
int get hashCode {
    return Object.hash(runtimeType,propertyId,period,status,const DeepCollectionEquality().hash(_lines),id,closedAt,paidAt,paid);
}

@override
String toString() {
    return 'Statement(propertyId: $propertyId, period: $period, status: $status, lines: $lines, id: $id, closedAt: $closedAt, paidAt: $paidAt, paid: $paid)';
}


}

/// @nodoc
abstract mixin class _$StatementCopyWith<$Res> implements $StatementCopyWith<$Res> {
  factory _$StatementCopyWith(_Statement value, $Res Function(_Statement) _then) = __$StatementCopyWithImpl;
@override @useResult
$Res call({
 String propertyId, BillingPeriod period, StatementStatus status, List<StatementLine> lines, String? id, DateTime? closedAt, DateTime? paidAt, Money? paid
});




}
/// @nodoc
class __$StatementCopyWithImpl<$Res>
    implements _$StatementCopyWith<$Res> {
  __$StatementCopyWithImpl(this._self, this._then);

  final _Statement _self;
  final $Res Function(_Statement) _then;

/// Create a copy of Statement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? propertyId = null,Object? period = null,Object? status = null,Object? lines = null,Object? id = freezed,Object? closedAt = freezed,Object? paidAt = freezed,Object? paid = freezed,}) {
  return _then(_Statement(
propertyId: null == propertyId ? _self.propertyId : propertyId // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as BillingPeriod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StatementStatus,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<StatementLine>,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,paid: freezed == paid ? _self.paid : paid // ignore: cast_nullable_to_non_nullable
as Money?,
  ));
}


}

// dart format on
