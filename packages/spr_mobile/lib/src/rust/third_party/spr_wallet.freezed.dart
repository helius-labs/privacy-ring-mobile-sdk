// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'spr_wallet.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ActivityEntry {

 ActivityKind get kind; String? get mint; BigInt get amount; String get signature; BigInt get slot; PlatformInt64? get blockTime; List<String> get recipients; BigInt get index;
/// Create a copy of ActivityEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityEntryCopyWith<ActivityEntry> get copyWith => _$ActivityEntryCopyWithImpl<ActivityEntry>(this as ActivityEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ActivityEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivityEntry&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.mint, _this.mint) || other.mint == _this.mint)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.signature, _this.signature) || other.signature == _this.signature)&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.blockTime, _this.blockTime) || other.blockTime == _this.blockTime)&&const DeepCollectionEquality().equals(other.recipients, _this.recipients)&&(identical(other.index, _this.index) || other.index == _this.index));
}


@override
int get hashCode {
  final _this = this as ActivityEntry;
  return Object.hash(runtimeType,_this.kind,_this.mint,_this.amount,_this.signature,_this.slot,_this.blockTime,const DeepCollectionEquality().hash(_this.recipients),_this.index);
}

@override
String toString() {
  final _this = this as ActivityEntry;
  return 'ActivityEntry(kind: ${_this.kind}, mint: ${_this.mint}, amount: ${_this.amount}, signature: ${_this.signature}, slot: ${_this.slot}, blockTime: ${_this.blockTime}, recipients: ${_this.recipients}, index: ${_this.index})';
}


}

/// @nodoc
abstract mixin class $ActivityEntryCopyWith<$Res>  {
  factory $ActivityEntryCopyWith(ActivityEntry value, $Res Function(ActivityEntry) _then) = _$ActivityEntryCopyWithImpl;
@useResult
$Res call({
 ActivityKind kind, String? mint, BigInt amount, String signature, BigInt slot, PlatformInt64? blockTime, List<String> recipients, BigInt index
});




}
/// @nodoc
class _$ActivityEntryCopyWithImpl<$Res>
    implements $ActivityEntryCopyWith<$Res> {
  _$ActivityEntryCopyWithImpl(this._self, this._then);

  final ActivityEntry _self;
  final $Res Function(ActivityEntry) _then;

/// Create a copy of ActivityEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? mint = freezed,Object? amount = null,Object? signature = null,Object? slot = null,Object? blockTime = freezed,Object? recipients = null,Object? index = null,}) {
  return _then(ActivityEntry(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ActivityKind,mint: freezed == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as BigInt,signature: null == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as BigInt,blockTime: freezed == blockTime ? _self.blockTime : blockTime // ignore: cast_nullable_to_non_nullable
as PlatformInt64?,recipients: null == recipients ? _self.recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}

}


/// Adds pattern-matching-related methods to [ActivityEntry].
extension ActivityEntryPatterns on ActivityEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivityEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivityEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivityEntry value)  $default,){
final _that = this;
switch (_that) {
case _ActivityEntry():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivityEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ActivityEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ActivityKind kind,  String? mint,  BigInt amount,  String signature,  BigInt slot,  PlatformInt64? blockTime,  List<String> recipients,  BigInt index)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivityEntry() when $default != null:
return $default(_that.kind,_that.mint,_that.amount,_that.signature,_that.slot,_that.blockTime,_that.recipients,_that.index);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ActivityKind kind,  String? mint,  BigInt amount,  String signature,  BigInt slot,  PlatformInt64? blockTime,  List<String> recipients,  BigInt index)  $default,) {final _that = this;
switch (_that) {
case _ActivityEntry():
return $default(_that.kind,_that.mint,_that.amount,_that.signature,_that.slot,_that.blockTime,_that.recipients,_that.index);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ActivityKind kind,  String? mint,  BigInt amount,  String signature,  BigInt slot,  PlatformInt64? blockTime,  List<String> recipients,  BigInt index)?  $default,) {final _that = this;
switch (_that) {
case _ActivityEntry() when $default != null:
return $default(_that.kind,_that.mint,_that.amount,_that.signature,_that.slot,_that.blockTime,_that.recipients,_that.index);case _:
  return null;

}
}

}

/// @nodoc


class _ActivityEntry implements ActivityEntry {
  const _ActivityEntry({required this.kind, this.mint, required this.amount, required this.signature, required this.slot, this.blockTime, required  List<String> recipients, required this.index}): _recipients = recipients;
  

@override final  ActivityKind kind;
@override final  String? mint;
@override final  BigInt amount;
@override final  String signature;
@override final  BigInt slot;
@override final  PlatformInt64? blockTime;
 final  List<String> _recipients;
@override List<String> get recipients {
  if (_recipients is EqualUnmodifiableListView) return _recipients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recipients);
}

@override final  BigInt index;

/// Create a copy of ActivityEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityEntryCopyWith<_ActivityEntry> get copyWith => __$ActivityEntryCopyWithImpl<_ActivityEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivityEntry&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.mint, mint) || other.mint == mint)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.signature, signature) || other.signature == signature)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.blockTime, blockTime) || other.blockTime == blockTime)&&const DeepCollectionEquality().equals(other.recipients, _recipients)&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,mint,amount,signature,slot,blockTime,const DeepCollectionEquality().hash(_recipients),index);
}

@override
String toString() {
    return 'ActivityEntry(kind: $kind, mint: $mint, amount: $amount, signature: $signature, slot: $slot, blockTime: $blockTime, recipients: $recipients, index: $index)';
}


}

/// @nodoc
abstract mixin class _$ActivityEntryCopyWith<$Res> implements $ActivityEntryCopyWith<$Res> {
  factory _$ActivityEntryCopyWith(_ActivityEntry value, $Res Function(_ActivityEntry) _then) = __$ActivityEntryCopyWithImpl;
@override @useResult
$Res call({
 ActivityKind kind, String? mint, BigInt amount, String signature, BigInt slot, PlatformInt64? blockTime, List<String> recipients, BigInt index
});




}
/// @nodoc
class __$ActivityEntryCopyWithImpl<$Res>
    implements _$ActivityEntryCopyWith<$Res> {
  __$ActivityEntryCopyWithImpl(this._self, this._then);

  final _ActivityEntry _self;
  final $Res Function(_ActivityEntry) _then;

/// Create a copy of ActivityEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? mint = freezed,Object? amount = null,Object? signature = null,Object? slot = null,Object? blockTime = freezed,Object? recipients = null,Object? index = null,}) {
  return _then(_ActivityEntry(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ActivityKind,mint: freezed == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as BigInt,signature: null == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as String,slot: null == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as BigInt,blockTime: freezed == blockTime ? _self.blockTime : blockTime // ignore: cast_nullable_to_non_nullable
as PlatformInt64?,recipients: null == recipients ? _self._recipients : recipients // ignore: cast_nullable_to_non_nullable
as List<String>,index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc
mixin _$MergeInputs {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeInputs);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MergeInputs()';
}


}

/// @nodoc
class $MergeInputsCopyWith<$Res>  {
$MergeInputsCopyWith(MergeInputs _, $Res Function(MergeInputs) __);
}


/// Adds pattern-matching-related methods to [MergeInputs].
extension MergeInputsPatterns on MergeInputs {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MergeInputs_Smallest value)?  smallest,TResult Function( MergeInputs_Exact value)?  exact,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MergeInputs_Smallest() when smallest != null:
return smallest(_that);case MergeInputs_Exact() when exact != null:
return exact(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MergeInputs_Smallest value)  smallest,required TResult Function( MergeInputs_Exact value)  exact,}){
final _that = this;
switch (_that) {
case MergeInputs_Smallest():
return smallest(_that);case MergeInputs_Exact():
return exact(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MergeInputs_Smallest value)?  smallest,TResult? Function( MergeInputs_Exact value)?  exact,}){
final _that = this;
switch (_that) {
case MergeInputs_Smallest() when smallest != null:
return smallest(_that);case MergeInputs_Exact() when exact != null:
return exact(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? mint,  int? max)?  smallest,TResult Function( List<String> ids)?  exact,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MergeInputs_Smallest() when smallest != null:
return smallest(_that.mint,_that.max);case MergeInputs_Exact() when exact != null:
return exact(_that.ids);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? mint,  int? max)  smallest,required TResult Function( List<String> ids)  exact,}) {final _that = this;
switch (_that) {
case MergeInputs_Smallest():
return smallest(_that.mint,_that.max);case MergeInputs_Exact():
return exact(_that.ids);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? mint,  int? max)?  smallest,TResult? Function( List<String> ids)?  exact,}) {final _that = this;
switch (_that) {
case MergeInputs_Smallest() when smallest != null:
return smallest(_that.mint,_that.max);case MergeInputs_Exact() when exact != null:
return exact(_that.ids);case _:
  return null;

}
}

}

/// @nodoc


class MergeInputs_Smallest extends MergeInputs {
  const MergeInputs_Smallest({this.mint, this.max}): super._();
  

 final  String? mint;
 final  int? max;

/// Create a copy of MergeInputs
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeInputs_SmallestCopyWith<MergeInputs_Smallest> get copyWith => _$MergeInputs_SmallestCopyWithImpl<MergeInputs_Smallest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeInputs_Smallest&&(identical(other.mint, mint) || other.mint == mint)&&(identical(other.max, max) || other.max == max));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mint,max);
}

@override
String toString() {
    return 'MergeInputs.smallest(mint: $mint, max: $max)';
}


}

/// @nodoc
abstract mixin class $MergeInputs_SmallestCopyWith<$Res> implements $MergeInputsCopyWith<$Res> {
  factory $MergeInputs_SmallestCopyWith(MergeInputs_Smallest value, $Res Function(MergeInputs_Smallest) _then) = _$MergeInputs_SmallestCopyWithImpl;
@useResult
$Res call({
 String? mint, int? max
});




}
/// @nodoc
class _$MergeInputs_SmallestCopyWithImpl<$Res>
    implements $MergeInputs_SmallestCopyWith<$Res> {
  _$MergeInputs_SmallestCopyWithImpl(this._self, this._then);

  final MergeInputs_Smallest _self;
  final $Res Function(MergeInputs_Smallest) _then;

/// Create a copy of MergeInputs
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mint = freezed,Object? max = freezed,}) {
  return _then(MergeInputs_Smallest(
mint: freezed == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class MergeInputs_Exact extends MergeInputs {
  const MergeInputs_Exact({required  List<String> ids}): _ids = ids,super._();
  

 final  List<String> _ids;
 List<String> get ids {
  if (_ids is EqualUnmodifiableListView) return _ids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ids);
}


/// Create a copy of MergeInputs
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MergeInputs_ExactCopyWith<MergeInputs_Exact> get copyWith => _$MergeInputs_ExactCopyWithImpl<MergeInputs_Exact>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MergeInputs_Exact&&const DeepCollectionEquality().equals(other.ids, _ids));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_ids));
}

@override
String toString() {
    return 'MergeInputs.exact(ids: $ids)';
}


}

/// @nodoc
abstract mixin class $MergeInputs_ExactCopyWith<$Res> implements $MergeInputsCopyWith<$Res> {
  factory $MergeInputs_ExactCopyWith(MergeInputs_Exact value, $Res Function(MergeInputs_Exact) _then) = _$MergeInputs_ExactCopyWithImpl;
@useResult
$Res call({
 List<String> ids
});




}
/// @nodoc
class _$MergeInputs_ExactCopyWithImpl<$Res>
    implements $MergeInputs_ExactCopyWith<$Res> {
  _$MergeInputs_ExactCopyWithImpl(this._self, this._then);

  final MergeInputs_Exact _self;
  final $Res Function(MergeInputs_Exact) _then;

/// Create a copy of MergeInputs
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ids = null,}) {
  return _then(MergeInputs_Exact(
ids: null == ids ? _self._ids : ids // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$Operation {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Operation);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Operation()';
}


}

/// @nodoc
class $OperationCopyWith<$Res>  {
$OperationCopyWith(Operation _, $Res Function(Operation) __);
}


/// Adds pattern-matching-related methods to [Operation].
extension OperationPatterns on Operation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Operation_Registration value)?  registration,TResult Function( Operation_Deposit value)?  deposit,TResult Function( Operation_Spend value)?  spend,TResult Function( Operation_Merging value)?  merging,TResult Function( Operation_Merge value)?  merge,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Operation_Registration() when registration != null:
return registration(_that);case Operation_Deposit() when deposit != null:
return deposit(_that);case Operation_Spend() when spend != null:
return spend(_that);case Operation_Merging() when merging != null:
return merging(_that);case Operation_Merge() when merge != null:
return merge(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Operation_Registration value)  registration,required TResult Function( Operation_Deposit value)  deposit,required TResult Function( Operation_Spend value)  spend,required TResult Function( Operation_Merging value)  merging,required TResult Function( Operation_Merge value)  merge,}){
final _that = this;
switch (_that) {
case Operation_Registration():
return registration(_that);case Operation_Deposit():
return deposit(_that);case Operation_Spend():
return spend(_that);case Operation_Merging():
return merging(_that);case Operation_Merge():
return merge(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Operation_Registration value)?  registration,TResult? Function( Operation_Deposit value)?  deposit,TResult? Function( Operation_Spend value)?  spend,TResult? Function( Operation_Merging value)?  merging,TResult? Function( Operation_Merge value)?  merge,}){
final _that = this;
switch (_that) {
case Operation_Registration() when registration != null:
return registration(_that);case Operation_Deposit() when deposit != null:
return deposit(_that);case Operation_Spend() when spend != null:
return spend(_that);case Operation_Merging() when merging != null:
return merging(_that);case Operation_Merge() when merge != null:
return merge(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  registration,TResult Function( String? mint,  BigInt amount,  bool createsSplInterface)?  deposit,TResult Function( String? mint,  List<Payment> payments,  List<String> createdTokenAccounts)?  spend,TResult Function( bool enabled)?  merging,TResult Function( String? mint,  BigInt amount)?  merge,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Operation_Registration() when registration != null:
return registration();case Operation_Deposit() when deposit != null:
return deposit(_that.mint,_that.amount,_that.createsSplInterface);case Operation_Spend() when spend != null:
return spend(_that.mint,_that.payments,_that.createdTokenAccounts);case Operation_Merging() when merging != null:
return merging(_that.enabled);case Operation_Merge() when merge != null:
return merge(_that.mint,_that.amount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  registration,required TResult Function( String? mint,  BigInt amount,  bool createsSplInterface)  deposit,required TResult Function( String? mint,  List<Payment> payments,  List<String> createdTokenAccounts)  spend,required TResult Function( bool enabled)  merging,required TResult Function( String? mint,  BigInt amount)  merge,}) {final _that = this;
switch (_that) {
case Operation_Registration():
return registration();case Operation_Deposit():
return deposit(_that.mint,_that.amount,_that.createsSplInterface);case Operation_Spend():
return spend(_that.mint,_that.payments,_that.createdTokenAccounts);case Operation_Merging():
return merging(_that.enabled);case Operation_Merge():
return merge(_that.mint,_that.amount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  registration,TResult? Function( String? mint,  BigInt amount,  bool createsSplInterface)?  deposit,TResult? Function( String? mint,  List<Payment> payments,  List<String> createdTokenAccounts)?  spend,TResult? Function( bool enabled)?  merging,TResult? Function( String? mint,  BigInt amount)?  merge,}) {final _that = this;
switch (_that) {
case Operation_Registration() when registration != null:
return registration();case Operation_Deposit() when deposit != null:
return deposit(_that.mint,_that.amount,_that.createsSplInterface);case Operation_Spend() when spend != null:
return spend(_that.mint,_that.payments,_that.createdTokenAccounts);case Operation_Merging() when merging != null:
return merging(_that.enabled);case Operation_Merge() when merge != null:
return merge(_that.mint,_that.amount);case _:
  return null;

}
}

}

/// @nodoc


class Operation_Registration extends Operation {
  const Operation_Registration(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Operation_Registration);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Operation.registration()';
}


}




/// @nodoc


class Operation_Deposit extends Operation {
  const Operation_Deposit({this.mint, required this.amount, required this.createsSplInterface}): super._();
  

 final  String? mint;
 final  BigInt amount;
 final  bool createsSplInterface;

/// Create a copy of Operation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Operation_DepositCopyWith<Operation_Deposit> get copyWith => _$Operation_DepositCopyWithImpl<Operation_Deposit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Operation_Deposit&&(identical(other.mint, mint) || other.mint == mint)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.createsSplInterface, createsSplInterface) || other.createsSplInterface == createsSplInterface));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mint,amount,createsSplInterface);
}

@override
String toString() {
    return 'Operation.deposit(mint: $mint, amount: $amount, createsSplInterface: $createsSplInterface)';
}


}

/// @nodoc
abstract mixin class $Operation_DepositCopyWith<$Res> implements $OperationCopyWith<$Res> {
  factory $Operation_DepositCopyWith(Operation_Deposit value, $Res Function(Operation_Deposit) _then) = _$Operation_DepositCopyWithImpl;
@useResult
$Res call({
 String? mint, BigInt amount, bool createsSplInterface
});




}
/// @nodoc
class _$Operation_DepositCopyWithImpl<$Res>
    implements $Operation_DepositCopyWith<$Res> {
  _$Operation_DepositCopyWithImpl(this._self, this._then);

  final Operation_Deposit _self;
  final $Res Function(Operation_Deposit) _then;

/// Create a copy of Operation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mint = freezed,Object? amount = null,Object? createsSplInterface = null,}) {
  return _then(Operation_Deposit(
mint: freezed == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as BigInt,createsSplInterface: null == createsSplInterface ? _self.createsSplInterface : createsSplInterface // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class Operation_Spend extends Operation {
  const Operation_Spend({this.mint, required  List<Payment> payments, required  List<String> createdTokenAccounts}): _payments = payments,_createdTokenAccounts = createdTokenAccounts,super._();
  

 final  String? mint;
 final  List<Payment> _payments;
 List<Payment> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}

 final  List<String> _createdTokenAccounts;
 List<String> get createdTokenAccounts {
  if (_createdTokenAccounts is EqualUnmodifiableListView) return _createdTokenAccounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_createdTokenAccounts);
}


/// Create a copy of Operation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Operation_SpendCopyWith<Operation_Spend> get copyWith => _$Operation_SpendCopyWithImpl<Operation_Spend>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Operation_Spend&&(identical(other.mint, mint) || other.mint == mint)&&const DeepCollectionEquality().equals(other.payments, _payments)&&const DeepCollectionEquality().equals(other.createdTokenAccounts, _createdTokenAccounts));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mint,const DeepCollectionEquality().hash(_payments),const DeepCollectionEquality().hash(_createdTokenAccounts));
}

@override
String toString() {
    return 'Operation.spend(mint: $mint, payments: $payments, createdTokenAccounts: $createdTokenAccounts)';
}


}

/// @nodoc
abstract mixin class $Operation_SpendCopyWith<$Res> implements $OperationCopyWith<$Res> {
  factory $Operation_SpendCopyWith(Operation_Spend value, $Res Function(Operation_Spend) _then) = _$Operation_SpendCopyWithImpl;
@useResult
$Res call({
 String? mint, List<Payment> payments, List<String> createdTokenAccounts
});




}
/// @nodoc
class _$Operation_SpendCopyWithImpl<$Res>
    implements $Operation_SpendCopyWith<$Res> {
  _$Operation_SpendCopyWithImpl(this._self, this._then);

  final Operation_Spend _self;
  final $Res Function(Operation_Spend) _then;

/// Create a copy of Operation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mint = freezed,Object? payments = null,Object? createdTokenAccounts = null,}) {
  return _then(Operation_Spend(
mint: freezed == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String?,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<Payment>,createdTokenAccounts: null == createdTokenAccounts ? _self._createdTokenAccounts : createdTokenAccounts // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc


class Operation_Merging extends Operation {
  const Operation_Merging({required this.enabled}): super._();
  

 final  bool enabled;

/// Create a copy of Operation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Operation_MergingCopyWith<Operation_Merging> get copyWith => _$Operation_MergingCopyWithImpl<Operation_Merging>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Operation_Merging&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,enabled);
}

@override
String toString() {
    return 'Operation.merging(enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class $Operation_MergingCopyWith<$Res> implements $OperationCopyWith<$Res> {
  factory $Operation_MergingCopyWith(Operation_Merging value, $Res Function(Operation_Merging) _then) = _$Operation_MergingCopyWithImpl;
@useResult
$Res call({
 bool enabled
});




}
/// @nodoc
class _$Operation_MergingCopyWithImpl<$Res>
    implements $Operation_MergingCopyWith<$Res> {
  _$Operation_MergingCopyWithImpl(this._self, this._then);

  final Operation_Merging _self;
  final $Res Function(Operation_Merging) _then;

/// Create a copy of Operation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? enabled = null,}) {
  return _then(Operation_Merging(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class Operation_Merge extends Operation {
  const Operation_Merge({this.mint, required this.amount}): super._();
  

 final  String? mint;
 final  BigInt amount;

/// Create a copy of Operation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Operation_MergeCopyWith<Operation_Merge> get copyWith => _$Operation_MergeCopyWithImpl<Operation_Merge>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Operation_Merge&&(identical(other.mint, mint) || other.mint == mint)&&(identical(other.amount, amount) || other.amount == amount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mint,amount);
}

@override
String toString() {
    return 'Operation.merge(mint: $mint, amount: $amount)';
}


}

/// @nodoc
abstract mixin class $Operation_MergeCopyWith<$Res> implements $OperationCopyWith<$Res> {
  factory $Operation_MergeCopyWith(Operation_Merge value, $Res Function(Operation_Merge) _then) = _$Operation_MergeCopyWithImpl;
@useResult
$Res call({
 String? mint, BigInt amount
});




}
/// @nodoc
class _$Operation_MergeCopyWithImpl<$Res>
    implements $Operation_MergeCopyWith<$Res> {
  _$Operation_MergeCopyWithImpl(this._self, this._then);

  final Operation_Merge _self;
  final $Res Function(Operation_Merge) _then;

/// Create a copy of Operation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mint = freezed,Object? amount = null,}) {
  return _then(Operation_Merge(
mint: freezed == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc
mixin _$Payment {

 String get recipient; BigInt get amount;
/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentCopyWith<Payment> get copyWith => _$PaymentCopyWithImpl<Payment>(this as Payment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Payment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Payment&&(identical(other.recipient, _this.recipient) || other.recipient == _this.recipient)&&(identical(other.amount, _this.amount) || other.amount == _this.amount));
}


@override
int get hashCode {
  final _this = this as Payment;
  return Object.hash(runtimeType,_this.recipient,_this.amount);
}

@override
String toString() {
  final _this = this as Payment;
  return 'Payment(recipient: ${_this.recipient}, amount: ${_this.amount})';
}


}

/// @nodoc
abstract mixin class $PaymentCopyWith<$Res>  {
  factory $PaymentCopyWith(Payment value, $Res Function(Payment) _then) = _$PaymentCopyWithImpl;
@useResult
$Res call({
 String recipient, BigInt amount
});




}
/// @nodoc
class _$PaymentCopyWithImpl<$Res>
    implements $PaymentCopyWith<$Res> {
  _$PaymentCopyWithImpl(this._self, this._then);

  final Payment _self;
  final $Res Function(Payment) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recipient = null,Object? amount = null,}) {
  return _then(_self.copyWith(
recipient: null == recipient ? _self.recipient : recipient // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}

}


/// Adds pattern-matching-related methods to [Payment].
extension PaymentPatterns on Payment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Payment_Private value)?  private,TResult Function( Payment_Public value)?  public,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Payment_Private() when private != null:
return private(_that);case Payment_Public() when public != null:
return public(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Payment_Private value)  private,required TResult Function( Payment_Public value)  public,}){
final _that = this;
switch (_that) {
case Payment_Private():
return private(_that);case Payment_Public():
return public(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Payment_Private value)?  private,TResult? Function( Payment_Public value)?  public,}){
final _that = this;
switch (_that) {
case Payment_Private() when private != null:
return private(_that);case Payment_Public() when public != null:
return public(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String recipient,  BigInt amount)?  private,TResult Function( String recipient,  BigInt amount)?  public,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Payment_Private() when private != null:
return private(_that.recipient,_that.amount);case Payment_Public() when public != null:
return public(_that.recipient,_that.amount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String recipient,  BigInt amount)  private,required TResult Function( String recipient,  BigInt amount)  public,}) {final _that = this;
switch (_that) {
case Payment_Private():
return private(_that.recipient,_that.amount);case Payment_Public():
return public(_that.recipient,_that.amount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String recipient,  BigInt amount)?  private,TResult? Function( String recipient,  BigInt amount)?  public,}) {final _that = this;
switch (_that) {
case Payment_Private() when private != null:
return private(_that.recipient,_that.amount);case Payment_Public() when public != null:
return public(_that.recipient,_that.amount);case _:
  return null;

}
}

}

/// @nodoc


class Payment_Private extends Payment {
  const Payment_Private({required this.recipient, required this.amount}): super._();
  

@override final  String recipient;
@override final  BigInt amount;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Payment_PrivateCopyWith<Payment_Private> get copyWith => _$Payment_PrivateCopyWithImpl<Payment_Private>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Payment_Private&&(identical(other.recipient, recipient) || other.recipient == recipient)&&(identical(other.amount, amount) || other.amount == amount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,recipient,amount);
}

@override
String toString() {
    return 'Payment.private(recipient: $recipient, amount: $amount)';
}


}

/// @nodoc
abstract mixin class $Payment_PrivateCopyWith<$Res> implements $PaymentCopyWith<$Res> {
  factory $Payment_PrivateCopyWith(Payment_Private value, $Res Function(Payment_Private) _then) = _$Payment_PrivateCopyWithImpl;
@override @useResult
$Res call({
 String recipient, BigInt amount
});




}
/// @nodoc
class _$Payment_PrivateCopyWithImpl<$Res>
    implements $Payment_PrivateCopyWith<$Res> {
  _$Payment_PrivateCopyWithImpl(this._self, this._then);

  final Payment_Private _self;
  final $Res Function(Payment_Private) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recipient = null,Object? amount = null,}) {
  return _then(Payment_Private(
recipient: null == recipient ? _self.recipient : recipient // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class Payment_Public extends Payment {
  const Payment_Public({required this.recipient, required this.amount}): super._();
  

@override final  String recipient;
@override final  BigInt amount;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Payment_PublicCopyWith<Payment_Public> get copyWith => _$Payment_PublicCopyWithImpl<Payment_Public>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Payment_Public&&(identical(other.recipient, recipient) || other.recipient == recipient)&&(identical(other.amount, amount) || other.amount == amount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,recipient,amount);
}

@override
String toString() {
    return 'Payment.public(recipient: $recipient, amount: $amount)';
}


}

/// @nodoc
abstract mixin class $Payment_PublicCopyWith<$Res> implements $PaymentCopyWith<$Res> {
  factory $Payment_PublicCopyWith(Payment_Public value, $Res Function(Payment_Public) _then) = _$Payment_PublicCopyWithImpl;
@override @useResult
$Res call({
 String recipient, BigInt amount
});




}
/// @nodoc
class _$Payment_PublicCopyWithImpl<$Res>
    implements $Payment_PublicCopyWith<$Res> {
  _$Payment_PublicCopyWithImpl(this._self, this._then);

  final Payment_Public _self;
  final $Res Function(Payment_Public) _then;

/// Create a copy of Payment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recipient = null,Object? amount = null,}) {
  return _then(Payment_Public(
recipient: null == recipient ? _self.recipient : recipient // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc
mixin _$TransactionLookup {

 TransactionLookupStatus get status; List<ActivityEntry> get entries; List<TransactionPayment> get payments; BigInt? get slot; PlatformInt64? get blockTime; BigInt? get fee; BigInt get indexedSlot;
/// Create a copy of TransactionLookup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionLookupCopyWith<TransactionLookup> get copyWith => _$TransactionLookupCopyWithImpl<TransactionLookup>(this as TransactionLookup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TransactionLookup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionLookup&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&const DeepCollectionEquality().equals(other.payments, _this.payments)&&(identical(other.slot, _this.slot) || other.slot == _this.slot)&&(identical(other.blockTime, _this.blockTime) || other.blockTime == _this.blockTime)&&(identical(other.fee, _this.fee) || other.fee == _this.fee)&&(identical(other.indexedSlot, _this.indexedSlot) || other.indexedSlot == _this.indexedSlot));
}


@override
int get hashCode {
  final _this = this as TransactionLookup;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.entries),const DeepCollectionEquality().hash(_this.payments),_this.slot,_this.blockTime,_this.fee,_this.indexedSlot);
}

@override
String toString() {
  final _this = this as TransactionLookup;
  return 'TransactionLookup(status: ${_this.status}, entries: ${_this.entries}, payments: ${_this.payments}, slot: ${_this.slot}, blockTime: ${_this.blockTime}, fee: ${_this.fee}, indexedSlot: ${_this.indexedSlot})';
}


}

/// @nodoc
abstract mixin class $TransactionLookupCopyWith<$Res>  {
  factory $TransactionLookupCopyWith(TransactionLookup value, $Res Function(TransactionLookup) _then) = _$TransactionLookupCopyWithImpl;
@useResult
$Res call({
 TransactionLookupStatus status, List<ActivityEntry> entries, List<TransactionPayment> payments, BigInt? slot, PlatformInt64? blockTime, BigInt? fee, BigInt indexedSlot
});




}
/// @nodoc
class _$TransactionLookupCopyWithImpl<$Res>
    implements $TransactionLookupCopyWith<$Res> {
  _$TransactionLookupCopyWithImpl(this._self, this._then);

  final TransactionLookup _self;
  final $Res Function(TransactionLookup) _then;

/// Create a copy of TransactionLookup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? entries = null,Object? payments = null,Object? slot = freezed,Object? blockTime = freezed,Object? fee = freezed,Object? indexedSlot = null,}) {
  return _then(TransactionLookup(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TransactionLookupStatus,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<ActivityEntry>,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<TransactionPayment>,slot: freezed == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as BigInt?,blockTime: freezed == blockTime ? _self.blockTime : blockTime // ignore: cast_nullable_to_non_nullable
as PlatformInt64?,fee: freezed == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as BigInt?,indexedSlot: null == indexedSlot ? _self.indexedSlot : indexedSlot // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionLookup].
extension TransactionLookupPatterns on TransactionLookup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionLookup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionLookup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionLookup value)  $default,){
final _that = this;
switch (_that) {
case _TransactionLookup():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionLookup value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionLookup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TransactionLookupStatus status,  List<ActivityEntry> entries,  List<TransactionPayment> payments,  BigInt? slot,  PlatformInt64? blockTime,  BigInt? fee,  BigInt indexedSlot)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionLookup() when $default != null:
return $default(_that.status,_that.entries,_that.payments,_that.slot,_that.blockTime,_that.fee,_that.indexedSlot);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TransactionLookupStatus status,  List<ActivityEntry> entries,  List<TransactionPayment> payments,  BigInt? slot,  PlatformInt64? blockTime,  BigInt? fee,  BigInt indexedSlot)  $default,) {final _that = this;
switch (_that) {
case _TransactionLookup():
return $default(_that.status,_that.entries,_that.payments,_that.slot,_that.blockTime,_that.fee,_that.indexedSlot);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TransactionLookupStatus status,  List<ActivityEntry> entries,  List<TransactionPayment> payments,  BigInt? slot,  PlatformInt64? blockTime,  BigInt? fee,  BigInt indexedSlot)?  $default,) {final _that = this;
switch (_that) {
case _TransactionLookup() when $default != null:
return $default(_that.status,_that.entries,_that.payments,_that.slot,_that.blockTime,_that.fee,_that.indexedSlot);case _:
  return null;

}
}

}

/// @nodoc


class _TransactionLookup implements TransactionLookup {
  const _TransactionLookup({required this.status, required  List<ActivityEntry> entries, required  List<TransactionPayment> payments, this.slot, this.blockTime, this.fee, required this.indexedSlot}): _entries = entries,_payments = payments;
  

@override final  TransactionLookupStatus status;
 final  List<ActivityEntry> _entries;
@override List<ActivityEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

 final  List<TransactionPayment> _payments;
@override List<TransactionPayment> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}

@override final  BigInt? slot;
@override final  PlatformInt64? blockTime;
@override final  BigInt? fee;
@override final  BigInt indexedSlot;

/// Create a copy of TransactionLookup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionLookupCopyWith<_TransactionLookup> get copyWith => __$TransactionLookupCopyWithImpl<_TransactionLookup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionLookup&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.entries, _entries)&&const DeepCollectionEquality().equals(other.payments, _payments)&&(identical(other.slot, slot) || other.slot == slot)&&(identical(other.blockTime, blockTime) || other.blockTime == blockTime)&&(identical(other.fee, fee) || other.fee == fee)&&(identical(other.indexedSlot, indexedSlot) || other.indexedSlot == indexedSlot));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_entries),const DeepCollectionEquality().hash(_payments),slot,blockTime,fee,indexedSlot);
}

@override
String toString() {
    return 'TransactionLookup(status: $status, entries: $entries, payments: $payments, slot: $slot, blockTime: $blockTime, fee: $fee, indexedSlot: $indexedSlot)';
}


}

/// @nodoc
abstract mixin class _$TransactionLookupCopyWith<$Res> implements $TransactionLookupCopyWith<$Res> {
  factory _$TransactionLookupCopyWith(_TransactionLookup value, $Res Function(_TransactionLookup) _then) = __$TransactionLookupCopyWithImpl;
@override @useResult
$Res call({
 TransactionLookupStatus status, List<ActivityEntry> entries, List<TransactionPayment> payments, BigInt? slot, PlatformInt64? blockTime, BigInt? fee, BigInt indexedSlot
});




}
/// @nodoc
class __$TransactionLookupCopyWithImpl<$Res>
    implements _$TransactionLookupCopyWith<$Res> {
  __$TransactionLookupCopyWithImpl(this._self, this._then);

  final _TransactionLookup _self;
  final $Res Function(_TransactionLookup) _then;

/// Create a copy of TransactionLookup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? entries = null,Object? payments = null,Object? slot = freezed,Object? blockTime = freezed,Object? fee = freezed,Object? indexedSlot = null,}) {
  return _then(_TransactionLookup(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TransactionLookupStatus,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<ActivityEntry>,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<TransactionPayment>,slot: freezed == slot ? _self.slot : slot // ignore: cast_nullable_to_non_nullable
as BigInt?,blockTime: freezed == blockTime ? _self.blockTime : blockTime // ignore: cast_nullable_to_non_nullable
as PlatformInt64?,fee: freezed == fee ? _self.fee : fee // ignore: cast_nullable_to_non_nullable
as BigInt?,indexedSlot: null == indexedSlot ? _self.indexedSlot : indexedSlot // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc
mixin _$WalletError {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError()';
}


}

/// @nodoc
class $WalletErrorCopyWith<$Res>  {
$WalletErrorCopyWith(WalletError _, $Res Function(WalletError) __);
}


/// Adds pattern-matching-related methods to [WalletError].
extension WalletErrorPatterns on WalletError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WalletError_InsufficientPrivateBalance value)?  insufficientPrivateBalance,TResult Function( WalletError_MergeRequired value)?  mergeRequired,TResult Function( WalletError_TooManyInputTrees value)?  tooManyInputTrees,TResult Function( WalletError_AmountZero value)?  amountZero,TResult Function( WalletError_NoPayments value)?  noPayments,TResult Function( WalletError_NothingToMerge value)?  nothingToMerge,TResult Function( WalletError_MergingDisabled value)?  mergingDisabled,TResult Function( WalletError_IndexerBehind value)?  indexerBehind,TResult Function( WalletError_UtxosAlreadySpent value)?  utxosAlreadySpent,TResult Function( WalletError_UtxosReserved value)?  utxosReserved,TResult Function( WalletError_RecipientNotRegistered value)?  recipientNotRegistered,TResult Function( WalletError_RecipientKeysMismatch value)?  recipientKeysMismatch,TResult Function( WalletError_RegistrationConflict value)?  registrationConflict,TResult Function( WalletError_AssetNotSupported value)?  assetNotSupported,TResult Function( WalletError_MintNotConfigured value)?  mintNotConfigured,TResult Function( WalletError_InvalidMint value)?  invalidMint,TResult Function( WalletError_InvalidTokenProgram value)?  invalidTokenProgram,TResult Function( WalletError_InvalidPubkey value)?  invalidPubkey,TResult Function( WalletError_InvalidMaxSpendInputs value)?  invalidMaxSpendInputs,TResult Function( WalletError_InvalidDerivationSignature value)?  invalidDerivationSignature,TResult Function( WalletError_InvalidWalletKeys value)?  invalidWalletKeys,TResult Function( WalletError_SignatureInvalid value)?  signatureInvalid,TResult Function( WalletError_SignatureCountMismatch value)?  signatureCountMismatch,TResult Function( WalletError_TransactionOutcomeUnknown value)?  transactionOutcomeUnknown,TResult Function( WalletError_TransactionNotIndexed value)?  transactionNotIndexed,TResult Function( WalletError_ProverPolicyMissing value)?  proverPolicyMissing,TResult Function( WalletError_ProofMalformed value)?  proofMalformed,TResult Function( WalletError_ProofInvalid value)?  proofInvalid,TResult Function( WalletError_WalletClosed value)?  walletClosed,TResult Function( WalletError_Client value)?  client,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WalletError_InsufficientPrivateBalance() when insufficientPrivateBalance != null:
return insufficientPrivateBalance(_that);case WalletError_MergeRequired() when mergeRequired != null:
return mergeRequired(_that);case WalletError_TooManyInputTrees() when tooManyInputTrees != null:
return tooManyInputTrees(_that);case WalletError_AmountZero() when amountZero != null:
return amountZero(_that);case WalletError_NoPayments() when noPayments != null:
return noPayments(_that);case WalletError_NothingToMerge() when nothingToMerge != null:
return nothingToMerge(_that);case WalletError_MergingDisabled() when mergingDisabled != null:
return mergingDisabled(_that);case WalletError_IndexerBehind() when indexerBehind != null:
return indexerBehind(_that);case WalletError_UtxosAlreadySpent() when utxosAlreadySpent != null:
return utxosAlreadySpent(_that);case WalletError_UtxosReserved() when utxosReserved != null:
return utxosReserved(_that);case WalletError_RecipientNotRegistered() when recipientNotRegistered != null:
return recipientNotRegistered(_that);case WalletError_RecipientKeysMismatch() when recipientKeysMismatch != null:
return recipientKeysMismatch(_that);case WalletError_RegistrationConflict() when registrationConflict != null:
return registrationConflict(_that);case WalletError_AssetNotSupported() when assetNotSupported != null:
return assetNotSupported(_that);case WalletError_MintNotConfigured() when mintNotConfigured != null:
return mintNotConfigured(_that);case WalletError_InvalidMint() when invalidMint != null:
return invalidMint(_that);case WalletError_InvalidTokenProgram() when invalidTokenProgram != null:
return invalidTokenProgram(_that);case WalletError_InvalidPubkey() when invalidPubkey != null:
return invalidPubkey(_that);case WalletError_InvalidMaxSpendInputs() when invalidMaxSpendInputs != null:
return invalidMaxSpendInputs(_that);case WalletError_InvalidDerivationSignature() when invalidDerivationSignature != null:
return invalidDerivationSignature(_that);case WalletError_InvalidWalletKeys() when invalidWalletKeys != null:
return invalidWalletKeys(_that);case WalletError_SignatureInvalid() when signatureInvalid != null:
return signatureInvalid(_that);case WalletError_SignatureCountMismatch() when signatureCountMismatch != null:
return signatureCountMismatch(_that);case WalletError_TransactionOutcomeUnknown() when transactionOutcomeUnknown != null:
return transactionOutcomeUnknown(_that);case WalletError_TransactionNotIndexed() when transactionNotIndexed != null:
return transactionNotIndexed(_that);case WalletError_ProverPolicyMissing() when proverPolicyMissing != null:
return proverPolicyMissing(_that);case WalletError_ProofMalformed() when proofMalformed != null:
return proofMalformed(_that);case WalletError_ProofInvalid() when proofInvalid != null:
return proofInvalid(_that);case WalletError_WalletClosed() when walletClosed != null:
return walletClosed(_that);case WalletError_Client() when client != null:
return client(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WalletError_InsufficientPrivateBalance value)  insufficientPrivateBalance,required TResult Function( WalletError_MergeRequired value)  mergeRequired,required TResult Function( WalletError_TooManyInputTrees value)  tooManyInputTrees,required TResult Function( WalletError_AmountZero value)  amountZero,required TResult Function( WalletError_NoPayments value)  noPayments,required TResult Function( WalletError_NothingToMerge value)  nothingToMerge,required TResult Function( WalletError_MergingDisabled value)  mergingDisabled,required TResult Function( WalletError_IndexerBehind value)  indexerBehind,required TResult Function( WalletError_UtxosAlreadySpent value)  utxosAlreadySpent,required TResult Function( WalletError_UtxosReserved value)  utxosReserved,required TResult Function( WalletError_RecipientNotRegistered value)  recipientNotRegistered,required TResult Function( WalletError_RecipientKeysMismatch value)  recipientKeysMismatch,required TResult Function( WalletError_RegistrationConflict value)  registrationConflict,required TResult Function( WalletError_AssetNotSupported value)  assetNotSupported,required TResult Function( WalletError_MintNotConfigured value)  mintNotConfigured,required TResult Function( WalletError_InvalidMint value)  invalidMint,required TResult Function( WalletError_InvalidTokenProgram value)  invalidTokenProgram,required TResult Function( WalletError_InvalidPubkey value)  invalidPubkey,required TResult Function( WalletError_InvalidMaxSpendInputs value)  invalidMaxSpendInputs,required TResult Function( WalletError_InvalidDerivationSignature value)  invalidDerivationSignature,required TResult Function( WalletError_InvalidWalletKeys value)  invalidWalletKeys,required TResult Function( WalletError_SignatureInvalid value)  signatureInvalid,required TResult Function( WalletError_SignatureCountMismatch value)  signatureCountMismatch,required TResult Function( WalletError_TransactionOutcomeUnknown value)  transactionOutcomeUnknown,required TResult Function( WalletError_TransactionNotIndexed value)  transactionNotIndexed,required TResult Function( WalletError_ProverPolicyMissing value)  proverPolicyMissing,required TResult Function( WalletError_ProofMalformed value)  proofMalformed,required TResult Function( WalletError_ProofInvalid value)  proofInvalid,required TResult Function( WalletError_WalletClosed value)  walletClosed,required TResult Function( WalletError_Client value)  client,}){
final _that = this;
switch (_that) {
case WalletError_InsufficientPrivateBalance():
return insufficientPrivateBalance(_that);case WalletError_MergeRequired():
return mergeRequired(_that);case WalletError_TooManyInputTrees():
return tooManyInputTrees(_that);case WalletError_AmountZero():
return amountZero(_that);case WalletError_NoPayments():
return noPayments(_that);case WalletError_NothingToMerge():
return nothingToMerge(_that);case WalletError_MergingDisabled():
return mergingDisabled(_that);case WalletError_IndexerBehind():
return indexerBehind(_that);case WalletError_UtxosAlreadySpent():
return utxosAlreadySpent(_that);case WalletError_UtxosReserved():
return utxosReserved(_that);case WalletError_RecipientNotRegistered():
return recipientNotRegistered(_that);case WalletError_RecipientKeysMismatch():
return recipientKeysMismatch(_that);case WalletError_RegistrationConflict():
return registrationConflict(_that);case WalletError_AssetNotSupported():
return assetNotSupported(_that);case WalletError_MintNotConfigured():
return mintNotConfigured(_that);case WalletError_InvalidMint():
return invalidMint(_that);case WalletError_InvalidTokenProgram():
return invalidTokenProgram(_that);case WalletError_InvalidPubkey():
return invalidPubkey(_that);case WalletError_InvalidMaxSpendInputs():
return invalidMaxSpendInputs(_that);case WalletError_InvalidDerivationSignature():
return invalidDerivationSignature(_that);case WalletError_InvalidWalletKeys():
return invalidWalletKeys(_that);case WalletError_SignatureInvalid():
return signatureInvalid(_that);case WalletError_SignatureCountMismatch():
return signatureCountMismatch(_that);case WalletError_TransactionOutcomeUnknown():
return transactionOutcomeUnknown(_that);case WalletError_TransactionNotIndexed():
return transactionNotIndexed(_that);case WalletError_ProverPolicyMissing():
return proverPolicyMissing(_that);case WalletError_ProofMalformed():
return proofMalformed(_that);case WalletError_ProofInvalid():
return proofInvalid(_that);case WalletError_WalletClosed():
return walletClosed(_that);case WalletError_Client():
return client(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WalletError_InsufficientPrivateBalance value)?  insufficientPrivateBalance,TResult? Function( WalletError_MergeRequired value)?  mergeRequired,TResult? Function( WalletError_TooManyInputTrees value)?  tooManyInputTrees,TResult? Function( WalletError_AmountZero value)?  amountZero,TResult? Function( WalletError_NoPayments value)?  noPayments,TResult? Function( WalletError_NothingToMerge value)?  nothingToMerge,TResult? Function( WalletError_MergingDisabled value)?  mergingDisabled,TResult? Function( WalletError_IndexerBehind value)?  indexerBehind,TResult? Function( WalletError_UtxosAlreadySpent value)?  utxosAlreadySpent,TResult? Function( WalletError_UtxosReserved value)?  utxosReserved,TResult? Function( WalletError_RecipientNotRegistered value)?  recipientNotRegistered,TResult? Function( WalletError_RecipientKeysMismatch value)?  recipientKeysMismatch,TResult? Function( WalletError_RegistrationConflict value)?  registrationConflict,TResult? Function( WalletError_AssetNotSupported value)?  assetNotSupported,TResult? Function( WalletError_MintNotConfigured value)?  mintNotConfigured,TResult? Function( WalletError_InvalidMint value)?  invalidMint,TResult? Function( WalletError_InvalidTokenProgram value)?  invalidTokenProgram,TResult? Function( WalletError_InvalidPubkey value)?  invalidPubkey,TResult? Function( WalletError_InvalidMaxSpendInputs value)?  invalidMaxSpendInputs,TResult? Function( WalletError_InvalidDerivationSignature value)?  invalidDerivationSignature,TResult? Function( WalletError_InvalidWalletKeys value)?  invalidWalletKeys,TResult? Function( WalletError_SignatureInvalid value)?  signatureInvalid,TResult? Function( WalletError_SignatureCountMismatch value)?  signatureCountMismatch,TResult? Function( WalletError_TransactionOutcomeUnknown value)?  transactionOutcomeUnknown,TResult? Function( WalletError_TransactionNotIndexed value)?  transactionNotIndexed,TResult? Function( WalletError_ProverPolicyMissing value)?  proverPolicyMissing,TResult? Function( WalletError_ProofMalformed value)?  proofMalformed,TResult? Function( WalletError_ProofInvalid value)?  proofInvalid,TResult? Function( WalletError_WalletClosed value)?  walletClosed,TResult? Function( WalletError_Client value)?  client,}){
final _that = this;
switch (_that) {
case WalletError_InsufficientPrivateBalance() when insufficientPrivateBalance != null:
return insufficientPrivateBalance(_that);case WalletError_MergeRequired() when mergeRequired != null:
return mergeRequired(_that);case WalletError_TooManyInputTrees() when tooManyInputTrees != null:
return tooManyInputTrees(_that);case WalletError_AmountZero() when amountZero != null:
return amountZero(_that);case WalletError_NoPayments() when noPayments != null:
return noPayments(_that);case WalletError_NothingToMerge() when nothingToMerge != null:
return nothingToMerge(_that);case WalletError_MergingDisabled() when mergingDisabled != null:
return mergingDisabled(_that);case WalletError_IndexerBehind() when indexerBehind != null:
return indexerBehind(_that);case WalletError_UtxosAlreadySpent() when utxosAlreadySpent != null:
return utxosAlreadySpent(_that);case WalletError_UtxosReserved() when utxosReserved != null:
return utxosReserved(_that);case WalletError_RecipientNotRegistered() when recipientNotRegistered != null:
return recipientNotRegistered(_that);case WalletError_RecipientKeysMismatch() when recipientKeysMismatch != null:
return recipientKeysMismatch(_that);case WalletError_RegistrationConflict() when registrationConflict != null:
return registrationConflict(_that);case WalletError_AssetNotSupported() when assetNotSupported != null:
return assetNotSupported(_that);case WalletError_MintNotConfigured() when mintNotConfigured != null:
return mintNotConfigured(_that);case WalletError_InvalidMint() when invalidMint != null:
return invalidMint(_that);case WalletError_InvalidTokenProgram() when invalidTokenProgram != null:
return invalidTokenProgram(_that);case WalletError_InvalidPubkey() when invalidPubkey != null:
return invalidPubkey(_that);case WalletError_InvalidMaxSpendInputs() when invalidMaxSpendInputs != null:
return invalidMaxSpendInputs(_that);case WalletError_InvalidDerivationSignature() when invalidDerivationSignature != null:
return invalidDerivationSignature(_that);case WalletError_InvalidWalletKeys() when invalidWalletKeys != null:
return invalidWalletKeys(_that);case WalletError_SignatureInvalid() when signatureInvalid != null:
return signatureInvalid(_that);case WalletError_SignatureCountMismatch() when signatureCountMismatch != null:
return signatureCountMismatch(_that);case WalletError_TransactionOutcomeUnknown() when transactionOutcomeUnknown != null:
return transactionOutcomeUnknown(_that);case WalletError_TransactionNotIndexed() when transactionNotIndexed != null:
return transactionNotIndexed(_that);case WalletError_ProverPolicyMissing() when proverPolicyMissing != null:
return proverPolicyMissing(_that);case WalletError_ProofMalformed() when proofMalformed != null:
return proofMalformed(_that);case WalletError_ProofInvalid() when proofInvalid != null:
return proofInvalid(_that);case WalletError_WalletClosed() when walletClosed != null:
return walletClosed(_that);case WalletError_Client() when client != null:
return client(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( BigInt requested,  BigInt available)?  insufficientPrivateBalance,TResult Function( BigInt amount,  BigInt maxInputs)?  mergeRequired,TResult Function( BigInt trees,  BigInt maxTrees)?  tooManyInputTrees,TResult Function()?  amountZero,TResult Function()?  noPayments,TResult Function( String? mint)?  nothingToMerge,TResult Function()?  mergingDisabled,TResult Function( BigInt indexerSlot,  BigInt rpcSlot)?  indexerBehind,TResult Function()?  utxosAlreadySpent,TResult Function( BigInt amount)?  utxosReserved,TResult Function( String recipient)?  recipientNotRegistered,TResult Function( String recipient)?  recipientKeysMismatch,TResult Function( String owner)?  registrationConflict,TResult Function( String mint)?  assetNotSupported,TResult Function( String mint)?  mintNotConfigured,TResult Function( String mint)?  invalidMint,TResult Function( String mint,  String tokenProgram)?  invalidTokenProgram,TResult Function( String value)?  invalidPubkey,TResult Function( BigInt maxInputs,  BigInt limit)?  invalidMaxSpendInputs,TResult Function()?  invalidDerivationSignature,TResult Function()?  invalidWalletKeys,TResult Function()?  signatureInvalid,TResult Function( BigInt expected,  BigInt got)?  signatureCountMismatch,TResult Function( String signature,  String message)?  transactionOutcomeUnknown,TResult Function( String signature,  String message)?  transactionNotIndexed,TResult Function()?  proverPolicyMissing,TResult Function()?  proofMalformed,TResult Function()?  proofInvalid,TResult Function()?  walletClosed,TResult Function( String message)?  client,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WalletError_InsufficientPrivateBalance() when insufficientPrivateBalance != null:
return insufficientPrivateBalance(_that.requested,_that.available);case WalletError_MergeRequired() when mergeRequired != null:
return mergeRequired(_that.amount,_that.maxInputs);case WalletError_TooManyInputTrees() when tooManyInputTrees != null:
return tooManyInputTrees(_that.trees,_that.maxTrees);case WalletError_AmountZero() when amountZero != null:
return amountZero();case WalletError_NoPayments() when noPayments != null:
return noPayments();case WalletError_NothingToMerge() when nothingToMerge != null:
return nothingToMerge(_that.mint);case WalletError_MergingDisabled() when mergingDisabled != null:
return mergingDisabled();case WalletError_IndexerBehind() when indexerBehind != null:
return indexerBehind(_that.indexerSlot,_that.rpcSlot);case WalletError_UtxosAlreadySpent() when utxosAlreadySpent != null:
return utxosAlreadySpent();case WalletError_UtxosReserved() when utxosReserved != null:
return utxosReserved(_that.amount);case WalletError_RecipientNotRegistered() when recipientNotRegistered != null:
return recipientNotRegistered(_that.recipient);case WalletError_RecipientKeysMismatch() when recipientKeysMismatch != null:
return recipientKeysMismatch(_that.recipient);case WalletError_RegistrationConflict() when registrationConflict != null:
return registrationConflict(_that.owner);case WalletError_AssetNotSupported() when assetNotSupported != null:
return assetNotSupported(_that.mint);case WalletError_MintNotConfigured() when mintNotConfigured != null:
return mintNotConfigured(_that.mint);case WalletError_InvalidMint() when invalidMint != null:
return invalidMint(_that.mint);case WalletError_InvalidTokenProgram() when invalidTokenProgram != null:
return invalidTokenProgram(_that.mint,_that.tokenProgram);case WalletError_InvalidPubkey() when invalidPubkey != null:
return invalidPubkey(_that.value);case WalletError_InvalidMaxSpendInputs() when invalidMaxSpendInputs != null:
return invalidMaxSpendInputs(_that.maxInputs,_that.limit);case WalletError_InvalidDerivationSignature() when invalidDerivationSignature != null:
return invalidDerivationSignature();case WalletError_InvalidWalletKeys() when invalidWalletKeys != null:
return invalidWalletKeys();case WalletError_SignatureInvalid() when signatureInvalid != null:
return signatureInvalid();case WalletError_SignatureCountMismatch() when signatureCountMismatch != null:
return signatureCountMismatch(_that.expected,_that.got);case WalletError_TransactionOutcomeUnknown() when transactionOutcomeUnknown != null:
return transactionOutcomeUnknown(_that.signature,_that.message);case WalletError_TransactionNotIndexed() when transactionNotIndexed != null:
return transactionNotIndexed(_that.signature,_that.message);case WalletError_ProverPolicyMissing() when proverPolicyMissing != null:
return proverPolicyMissing();case WalletError_ProofMalformed() when proofMalformed != null:
return proofMalformed();case WalletError_ProofInvalid() when proofInvalid != null:
return proofInvalid();case WalletError_WalletClosed() when walletClosed != null:
return walletClosed();case WalletError_Client() when client != null:
return client(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( BigInt requested,  BigInt available)  insufficientPrivateBalance,required TResult Function( BigInt amount,  BigInt maxInputs)  mergeRequired,required TResult Function( BigInt trees,  BigInt maxTrees)  tooManyInputTrees,required TResult Function()  amountZero,required TResult Function()  noPayments,required TResult Function( String? mint)  nothingToMerge,required TResult Function()  mergingDisabled,required TResult Function( BigInt indexerSlot,  BigInt rpcSlot)  indexerBehind,required TResult Function()  utxosAlreadySpent,required TResult Function( BigInt amount)  utxosReserved,required TResult Function( String recipient)  recipientNotRegistered,required TResult Function( String recipient)  recipientKeysMismatch,required TResult Function( String owner)  registrationConflict,required TResult Function( String mint)  assetNotSupported,required TResult Function( String mint)  mintNotConfigured,required TResult Function( String mint)  invalidMint,required TResult Function( String mint,  String tokenProgram)  invalidTokenProgram,required TResult Function( String value)  invalidPubkey,required TResult Function( BigInt maxInputs,  BigInt limit)  invalidMaxSpendInputs,required TResult Function()  invalidDerivationSignature,required TResult Function()  invalidWalletKeys,required TResult Function()  signatureInvalid,required TResult Function( BigInt expected,  BigInt got)  signatureCountMismatch,required TResult Function( String signature,  String message)  transactionOutcomeUnknown,required TResult Function( String signature,  String message)  transactionNotIndexed,required TResult Function()  proverPolicyMissing,required TResult Function()  proofMalformed,required TResult Function()  proofInvalid,required TResult Function()  walletClosed,required TResult Function( String message)  client,}) {final _that = this;
switch (_that) {
case WalletError_InsufficientPrivateBalance():
return insufficientPrivateBalance(_that.requested,_that.available);case WalletError_MergeRequired():
return mergeRequired(_that.amount,_that.maxInputs);case WalletError_TooManyInputTrees():
return tooManyInputTrees(_that.trees,_that.maxTrees);case WalletError_AmountZero():
return amountZero();case WalletError_NoPayments():
return noPayments();case WalletError_NothingToMerge():
return nothingToMerge(_that.mint);case WalletError_MergingDisabled():
return mergingDisabled();case WalletError_IndexerBehind():
return indexerBehind(_that.indexerSlot,_that.rpcSlot);case WalletError_UtxosAlreadySpent():
return utxosAlreadySpent();case WalletError_UtxosReserved():
return utxosReserved(_that.amount);case WalletError_RecipientNotRegistered():
return recipientNotRegistered(_that.recipient);case WalletError_RecipientKeysMismatch():
return recipientKeysMismatch(_that.recipient);case WalletError_RegistrationConflict():
return registrationConflict(_that.owner);case WalletError_AssetNotSupported():
return assetNotSupported(_that.mint);case WalletError_MintNotConfigured():
return mintNotConfigured(_that.mint);case WalletError_InvalidMint():
return invalidMint(_that.mint);case WalletError_InvalidTokenProgram():
return invalidTokenProgram(_that.mint,_that.tokenProgram);case WalletError_InvalidPubkey():
return invalidPubkey(_that.value);case WalletError_InvalidMaxSpendInputs():
return invalidMaxSpendInputs(_that.maxInputs,_that.limit);case WalletError_InvalidDerivationSignature():
return invalidDerivationSignature();case WalletError_InvalidWalletKeys():
return invalidWalletKeys();case WalletError_SignatureInvalid():
return signatureInvalid();case WalletError_SignatureCountMismatch():
return signatureCountMismatch(_that.expected,_that.got);case WalletError_TransactionOutcomeUnknown():
return transactionOutcomeUnknown(_that.signature,_that.message);case WalletError_TransactionNotIndexed():
return transactionNotIndexed(_that.signature,_that.message);case WalletError_ProverPolicyMissing():
return proverPolicyMissing();case WalletError_ProofMalformed():
return proofMalformed();case WalletError_ProofInvalid():
return proofInvalid();case WalletError_WalletClosed():
return walletClosed();case WalletError_Client():
return client(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( BigInt requested,  BigInt available)?  insufficientPrivateBalance,TResult? Function( BigInt amount,  BigInt maxInputs)?  mergeRequired,TResult? Function( BigInt trees,  BigInt maxTrees)?  tooManyInputTrees,TResult? Function()?  amountZero,TResult? Function()?  noPayments,TResult? Function( String? mint)?  nothingToMerge,TResult? Function()?  mergingDisabled,TResult? Function( BigInt indexerSlot,  BigInt rpcSlot)?  indexerBehind,TResult? Function()?  utxosAlreadySpent,TResult? Function( BigInt amount)?  utxosReserved,TResult? Function( String recipient)?  recipientNotRegistered,TResult? Function( String recipient)?  recipientKeysMismatch,TResult? Function( String owner)?  registrationConflict,TResult? Function( String mint)?  assetNotSupported,TResult? Function( String mint)?  mintNotConfigured,TResult? Function( String mint)?  invalidMint,TResult? Function( String mint,  String tokenProgram)?  invalidTokenProgram,TResult? Function( String value)?  invalidPubkey,TResult? Function( BigInt maxInputs,  BigInt limit)?  invalidMaxSpendInputs,TResult? Function()?  invalidDerivationSignature,TResult? Function()?  invalidWalletKeys,TResult? Function()?  signatureInvalid,TResult? Function( BigInt expected,  BigInt got)?  signatureCountMismatch,TResult? Function( String signature,  String message)?  transactionOutcomeUnknown,TResult? Function( String signature,  String message)?  transactionNotIndexed,TResult? Function()?  proverPolicyMissing,TResult? Function()?  proofMalformed,TResult? Function()?  proofInvalid,TResult? Function()?  walletClosed,TResult? Function( String message)?  client,}) {final _that = this;
switch (_that) {
case WalletError_InsufficientPrivateBalance() when insufficientPrivateBalance != null:
return insufficientPrivateBalance(_that.requested,_that.available);case WalletError_MergeRequired() when mergeRequired != null:
return mergeRequired(_that.amount,_that.maxInputs);case WalletError_TooManyInputTrees() when tooManyInputTrees != null:
return tooManyInputTrees(_that.trees,_that.maxTrees);case WalletError_AmountZero() when amountZero != null:
return amountZero();case WalletError_NoPayments() when noPayments != null:
return noPayments();case WalletError_NothingToMerge() when nothingToMerge != null:
return nothingToMerge(_that.mint);case WalletError_MergingDisabled() when mergingDisabled != null:
return mergingDisabled();case WalletError_IndexerBehind() when indexerBehind != null:
return indexerBehind(_that.indexerSlot,_that.rpcSlot);case WalletError_UtxosAlreadySpent() when utxosAlreadySpent != null:
return utxosAlreadySpent();case WalletError_UtxosReserved() when utxosReserved != null:
return utxosReserved(_that.amount);case WalletError_RecipientNotRegistered() when recipientNotRegistered != null:
return recipientNotRegistered(_that.recipient);case WalletError_RecipientKeysMismatch() when recipientKeysMismatch != null:
return recipientKeysMismatch(_that.recipient);case WalletError_RegistrationConflict() when registrationConflict != null:
return registrationConflict(_that.owner);case WalletError_AssetNotSupported() when assetNotSupported != null:
return assetNotSupported(_that.mint);case WalletError_MintNotConfigured() when mintNotConfigured != null:
return mintNotConfigured(_that.mint);case WalletError_InvalidMint() when invalidMint != null:
return invalidMint(_that.mint);case WalletError_InvalidTokenProgram() when invalidTokenProgram != null:
return invalidTokenProgram(_that.mint,_that.tokenProgram);case WalletError_InvalidPubkey() when invalidPubkey != null:
return invalidPubkey(_that.value);case WalletError_InvalidMaxSpendInputs() when invalidMaxSpendInputs != null:
return invalidMaxSpendInputs(_that.maxInputs,_that.limit);case WalletError_InvalidDerivationSignature() when invalidDerivationSignature != null:
return invalidDerivationSignature();case WalletError_InvalidWalletKeys() when invalidWalletKeys != null:
return invalidWalletKeys();case WalletError_SignatureInvalid() when signatureInvalid != null:
return signatureInvalid();case WalletError_SignatureCountMismatch() when signatureCountMismatch != null:
return signatureCountMismatch(_that.expected,_that.got);case WalletError_TransactionOutcomeUnknown() when transactionOutcomeUnknown != null:
return transactionOutcomeUnknown(_that.signature,_that.message);case WalletError_TransactionNotIndexed() when transactionNotIndexed != null:
return transactionNotIndexed(_that.signature,_that.message);case WalletError_ProverPolicyMissing() when proverPolicyMissing != null:
return proverPolicyMissing();case WalletError_ProofMalformed() when proofMalformed != null:
return proofMalformed();case WalletError_ProofInvalid() when proofInvalid != null:
return proofInvalid();case WalletError_WalletClosed() when walletClosed != null:
return walletClosed();case WalletError_Client() when client != null:
return client(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class WalletError_InsufficientPrivateBalance extends WalletError {
  const WalletError_InsufficientPrivateBalance({required this.requested, required this.available}): super._();
  

 final  BigInt requested;
 final  BigInt available;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_InsufficientPrivateBalanceCopyWith<WalletError_InsufficientPrivateBalance> get copyWith => _$WalletError_InsufficientPrivateBalanceCopyWithImpl<WalletError_InsufficientPrivateBalance>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_InsufficientPrivateBalance&&(identical(other.requested, requested) || other.requested == requested)&&(identical(other.available, available) || other.available == available));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requested,available);
}

@override
String toString() {
    return 'WalletError.insufficientPrivateBalance(requested: $requested, available: $available)';
}


}

/// @nodoc
abstract mixin class $WalletError_InsufficientPrivateBalanceCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_InsufficientPrivateBalanceCopyWith(WalletError_InsufficientPrivateBalance value, $Res Function(WalletError_InsufficientPrivateBalance) _then) = _$WalletError_InsufficientPrivateBalanceCopyWithImpl;
@useResult
$Res call({
 BigInt requested, BigInt available
});




}
/// @nodoc
class _$WalletError_InsufficientPrivateBalanceCopyWithImpl<$Res>
    implements $WalletError_InsufficientPrivateBalanceCopyWith<$Res> {
  _$WalletError_InsufficientPrivateBalanceCopyWithImpl(this._self, this._then);

  final WalletError_InsufficientPrivateBalance _self;
  final $Res Function(WalletError_InsufficientPrivateBalance) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? requested = null,Object? available = null,}) {
  return _then(WalletError_InsufficientPrivateBalance(
requested: null == requested ? _self.requested : requested // ignore: cast_nullable_to_non_nullable
as BigInt,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class WalletError_MergeRequired extends WalletError {
  const WalletError_MergeRequired({required this.amount, required this.maxInputs}): super._();
  

 final  BigInt amount;
 final  BigInt maxInputs;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_MergeRequiredCopyWith<WalletError_MergeRequired> get copyWith => _$WalletError_MergeRequiredCopyWithImpl<WalletError_MergeRequired>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_MergeRequired&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.maxInputs, maxInputs) || other.maxInputs == maxInputs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,amount,maxInputs);
}

@override
String toString() {
    return 'WalletError.mergeRequired(amount: $amount, maxInputs: $maxInputs)';
}


}

/// @nodoc
abstract mixin class $WalletError_MergeRequiredCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_MergeRequiredCopyWith(WalletError_MergeRequired value, $Res Function(WalletError_MergeRequired) _then) = _$WalletError_MergeRequiredCopyWithImpl;
@useResult
$Res call({
 BigInt amount, BigInt maxInputs
});




}
/// @nodoc
class _$WalletError_MergeRequiredCopyWithImpl<$Res>
    implements $WalletError_MergeRequiredCopyWith<$Res> {
  _$WalletError_MergeRequiredCopyWithImpl(this._self, this._then);

  final WalletError_MergeRequired _self;
  final $Res Function(WalletError_MergeRequired) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? amount = null,Object? maxInputs = null,}) {
  return _then(WalletError_MergeRequired(
amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as BigInt,maxInputs: null == maxInputs ? _self.maxInputs : maxInputs // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class WalletError_TooManyInputTrees extends WalletError {
  const WalletError_TooManyInputTrees({required this.trees, required this.maxTrees}): super._();
  

 final  BigInt trees;
 final  BigInt maxTrees;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_TooManyInputTreesCopyWith<WalletError_TooManyInputTrees> get copyWith => _$WalletError_TooManyInputTreesCopyWithImpl<WalletError_TooManyInputTrees>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_TooManyInputTrees&&(identical(other.trees, trees) || other.trees == trees)&&(identical(other.maxTrees, maxTrees) || other.maxTrees == maxTrees));
}


@override
int get hashCode {
    return Object.hash(runtimeType,trees,maxTrees);
}

@override
String toString() {
    return 'WalletError.tooManyInputTrees(trees: $trees, maxTrees: $maxTrees)';
}


}

/// @nodoc
abstract mixin class $WalletError_TooManyInputTreesCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_TooManyInputTreesCopyWith(WalletError_TooManyInputTrees value, $Res Function(WalletError_TooManyInputTrees) _then) = _$WalletError_TooManyInputTreesCopyWithImpl;
@useResult
$Res call({
 BigInt trees, BigInt maxTrees
});




}
/// @nodoc
class _$WalletError_TooManyInputTreesCopyWithImpl<$Res>
    implements $WalletError_TooManyInputTreesCopyWith<$Res> {
  _$WalletError_TooManyInputTreesCopyWithImpl(this._self, this._then);

  final WalletError_TooManyInputTrees _self;
  final $Res Function(WalletError_TooManyInputTrees) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? trees = null,Object? maxTrees = null,}) {
  return _then(WalletError_TooManyInputTrees(
trees: null == trees ? _self.trees : trees // ignore: cast_nullable_to_non_nullable
as BigInt,maxTrees: null == maxTrees ? _self.maxTrees : maxTrees // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class WalletError_AmountZero extends WalletError {
  const WalletError_AmountZero(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_AmountZero);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.amountZero()';
}


}




/// @nodoc


class WalletError_NoPayments extends WalletError {
  const WalletError_NoPayments(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_NoPayments);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.noPayments()';
}


}




/// @nodoc


class WalletError_NothingToMerge extends WalletError {
  const WalletError_NothingToMerge({this.mint}): super._();
  

 final  String? mint;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_NothingToMergeCopyWith<WalletError_NothingToMerge> get copyWith => _$WalletError_NothingToMergeCopyWithImpl<WalletError_NothingToMerge>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_NothingToMerge&&(identical(other.mint, mint) || other.mint == mint));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mint);
}

@override
String toString() {
    return 'WalletError.nothingToMerge(mint: $mint)';
}


}

/// @nodoc
abstract mixin class $WalletError_NothingToMergeCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_NothingToMergeCopyWith(WalletError_NothingToMerge value, $Res Function(WalletError_NothingToMerge) _then) = _$WalletError_NothingToMergeCopyWithImpl;
@useResult
$Res call({
 String? mint
});




}
/// @nodoc
class _$WalletError_NothingToMergeCopyWithImpl<$Res>
    implements $WalletError_NothingToMergeCopyWith<$Res> {
  _$WalletError_NothingToMergeCopyWithImpl(this._self, this._then);

  final WalletError_NothingToMerge _self;
  final $Res Function(WalletError_NothingToMerge) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mint = freezed,}) {
  return _then(WalletError_NothingToMerge(
mint: freezed == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class WalletError_MergingDisabled extends WalletError {
  const WalletError_MergingDisabled(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_MergingDisabled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.mergingDisabled()';
}


}




/// @nodoc


class WalletError_IndexerBehind extends WalletError {
  const WalletError_IndexerBehind({required this.indexerSlot, required this.rpcSlot}): super._();
  

 final  BigInt indexerSlot;
 final  BigInt rpcSlot;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_IndexerBehindCopyWith<WalletError_IndexerBehind> get copyWith => _$WalletError_IndexerBehindCopyWithImpl<WalletError_IndexerBehind>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_IndexerBehind&&(identical(other.indexerSlot, indexerSlot) || other.indexerSlot == indexerSlot)&&(identical(other.rpcSlot, rpcSlot) || other.rpcSlot == rpcSlot));
}


@override
int get hashCode {
    return Object.hash(runtimeType,indexerSlot,rpcSlot);
}

@override
String toString() {
    return 'WalletError.indexerBehind(indexerSlot: $indexerSlot, rpcSlot: $rpcSlot)';
}


}

/// @nodoc
abstract mixin class $WalletError_IndexerBehindCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_IndexerBehindCopyWith(WalletError_IndexerBehind value, $Res Function(WalletError_IndexerBehind) _then) = _$WalletError_IndexerBehindCopyWithImpl;
@useResult
$Res call({
 BigInt indexerSlot, BigInt rpcSlot
});




}
/// @nodoc
class _$WalletError_IndexerBehindCopyWithImpl<$Res>
    implements $WalletError_IndexerBehindCopyWith<$Res> {
  _$WalletError_IndexerBehindCopyWithImpl(this._self, this._then);

  final WalletError_IndexerBehind _self;
  final $Res Function(WalletError_IndexerBehind) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? indexerSlot = null,Object? rpcSlot = null,}) {
  return _then(WalletError_IndexerBehind(
indexerSlot: null == indexerSlot ? _self.indexerSlot : indexerSlot // ignore: cast_nullable_to_non_nullable
as BigInt,rpcSlot: null == rpcSlot ? _self.rpcSlot : rpcSlot // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class WalletError_UtxosAlreadySpent extends WalletError {
  const WalletError_UtxosAlreadySpent(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_UtxosAlreadySpent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.utxosAlreadySpent()';
}


}




/// @nodoc


class WalletError_UtxosReserved extends WalletError {
  const WalletError_UtxosReserved({required this.amount}): super._();
  

 final  BigInt amount;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_UtxosReservedCopyWith<WalletError_UtxosReserved> get copyWith => _$WalletError_UtxosReservedCopyWithImpl<WalletError_UtxosReserved>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_UtxosReserved&&(identical(other.amount, amount) || other.amount == amount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,amount);
}

@override
String toString() {
    return 'WalletError.utxosReserved(amount: $amount)';
}


}

/// @nodoc
abstract mixin class $WalletError_UtxosReservedCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_UtxosReservedCopyWith(WalletError_UtxosReserved value, $Res Function(WalletError_UtxosReserved) _then) = _$WalletError_UtxosReservedCopyWithImpl;
@useResult
$Res call({
 BigInt amount
});




}
/// @nodoc
class _$WalletError_UtxosReservedCopyWithImpl<$Res>
    implements $WalletError_UtxosReservedCopyWith<$Res> {
  _$WalletError_UtxosReservedCopyWithImpl(this._self, this._then);

  final WalletError_UtxosReserved _self;
  final $Res Function(WalletError_UtxosReserved) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? amount = null,}) {
  return _then(WalletError_UtxosReserved(
amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class WalletError_RecipientNotRegistered extends WalletError {
  const WalletError_RecipientNotRegistered({required this.recipient}): super._();
  

 final  String recipient;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_RecipientNotRegisteredCopyWith<WalletError_RecipientNotRegistered> get copyWith => _$WalletError_RecipientNotRegisteredCopyWithImpl<WalletError_RecipientNotRegistered>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_RecipientNotRegistered&&(identical(other.recipient, recipient) || other.recipient == recipient));
}


@override
int get hashCode {
    return Object.hash(runtimeType,recipient);
}

@override
String toString() {
    return 'WalletError.recipientNotRegistered(recipient: $recipient)';
}


}

/// @nodoc
abstract mixin class $WalletError_RecipientNotRegisteredCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_RecipientNotRegisteredCopyWith(WalletError_RecipientNotRegistered value, $Res Function(WalletError_RecipientNotRegistered) _then) = _$WalletError_RecipientNotRegisteredCopyWithImpl;
@useResult
$Res call({
 String recipient
});




}
/// @nodoc
class _$WalletError_RecipientNotRegisteredCopyWithImpl<$Res>
    implements $WalletError_RecipientNotRegisteredCopyWith<$Res> {
  _$WalletError_RecipientNotRegisteredCopyWithImpl(this._self, this._then);

  final WalletError_RecipientNotRegistered _self;
  final $Res Function(WalletError_RecipientNotRegistered) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? recipient = null,}) {
  return _then(WalletError_RecipientNotRegistered(
recipient: null == recipient ? _self.recipient : recipient // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_RecipientKeysMismatch extends WalletError {
  const WalletError_RecipientKeysMismatch({required this.recipient}): super._();
  

 final  String recipient;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_RecipientKeysMismatchCopyWith<WalletError_RecipientKeysMismatch> get copyWith => _$WalletError_RecipientKeysMismatchCopyWithImpl<WalletError_RecipientKeysMismatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_RecipientKeysMismatch&&(identical(other.recipient, recipient) || other.recipient == recipient));
}


@override
int get hashCode {
    return Object.hash(runtimeType,recipient);
}

@override
String toString() {
    return 'WalletError.recipientKeysMismatch(recipient: $recipient)';
}


}

/// @nodoc
abstract mixin class $WalletError_RecipientKeysMismatchCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_RecipientKeysMismatchCopyWith(WalletError_RecipientKeysMismatch value, $Res Function(WalletError_RecipientKeysMismatch) _then) = _$WalletError_RecipientKeysMismatchCopyWithImpl;
@useResult
$Res call({
 String recipient
});




}
/// @nodoc
class _$WalletError_RecipientKeysMismatchCopyWithImpl<$Res>
    implements $WalletError_RecipientKeysMismatchCopyWith<$Res> {
  _$WalletError_RecipientKeysMismatchCopyWithImpl(this._self, this._then);

  final WalletError_RecipientKeysMismatch _self;
  final $Res Function(WalletError_RecipientKeysMismatch) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? recipient = null,}) {
  return _then(WalletError_RecipientKeysMismatch(
recipient: null == recipient ? _self.recipient : recipient // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_RegistrationConflict extends WalletError {
  const WalletError_RegistrationConflict({required this.owner}): super._();
  

 final  String owner;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_RegistrationConflictCopyWith<WalletError_RegistrationConflict> get copyWith => _$WalletError_RegistrationConflictCopyWithImpl<WalletError_RegistrationConflict>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_RegistrationConflict&&(identical(other.owner, owner) || other.owner == owner));
}


@override
int get hashCode {
    return Object.hash(runtimeType,owner);
}

@override
String toString() {
    return 'WalletError.registrationConflict(owner: $owner)';
}


}

/// @nodoc
abstract mixin class $WalletError_RegistrationConflictCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_RegistrationConflictCopyWith(WalletError_RegistrationConflict value, $Res Function(WalletError_RegistrationConflict) _then) = _$WalletError_RegistrationConflictCopyWithImpl;
@useResult
$Res call({
 String owner
});




}
/// @nodoc
class _$WalletError_RegistrationConflictCopyWithImpl<$Res>
    implements $WalletError_RegistrationConflictCopyWith<$Res> {
  _$WalletError_RegistrationConflictCopyWithImpl(this._self, this._then);

  final WalletError_RegistrationConflict _self;
  final $Res Function(WalletError_RegistrationConflict) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? owner = null,}) {
  return _then(WalletError_RegistrationConflict(
owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_AssetNotSupported extends WalletError {
  const WalletError_AssetNotSupported({required this.mint}): super._();
  

 final  String mint;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_AssetNotSupportedCopyWith<WalletError_AssetNotSupported> get copyWith => _$WalletError_AssetNotSupportedCopyWithImpl<WalletError_AssetNotSupported>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_AssetNotSupported&&(identical(other.mint, mint) || other.mint == mint));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mint);
}

@override
String toString() {
    return 'WalletError.assetNotSupported(mint: $mint)';
}


}

/// @nodoc
abstract mixin class $WalletError_AssetNotSupportedCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_AssetNotSupportedCopyWith(WalletError_AssetNotSupported value, $Res Function(WalletError_AssetNotSupported) _then) = _$WalletError_AssetNotSupportedCopyWithImpl;
@useResult
$Res call({
 String mint
});




}
/// @nodoc
class _$WalletError_AssetNotSupportedCopyWithImpl<$Res>
    implements $WalletError_AssetNotSupportedCopyWith<$Res> {
  _$WalletError_AssetNotSupportedCopyWithImpl(this._self, this._then);

  final WalletError_AssetNotSupported _self;
  final $Res Function(WalletError_AssetNotSupported) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mint = null,}) {
  return _then(WalletError_AssetNotSupported(
mint: null == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_MintNotConfigured extends WalletError {
  const WalletError_MintNotConfigured({required this.mint}): super._();
  

 final  String mint;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_MintNotConfiguredCopyWith<WalletError_MintNotConfigured> get copyWith => _$WalletError_MintNotConfiguredCopyWithImpl<WalletError_MintNotConfigured>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_MintNotConfigured&&(identical(other.mint, mint) || other.mint == mint));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mint);
}

@override
String toString() {
    return 'WalletError.mintNotConfigured(mint: $mint)';
}


}

/// @nodoc
abstract mixin class $WalletError_MintNotConfiguredCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_MintNotConfiguredCopyWith(WalletError_MintNotConfigured value, $Res Function(WalletError_MintNotConfigured) _then) = _$WalletError_MintNotConfiguredCopyWithImpl;
@useResult
$Res call({
 String mint
});




}
/// @nodoc
class _$WalletError_MintNotConfiguredCopyWithImpl<$Res>
    implements $WalletError_MintNotConfiguredCopyWith<$Res> {
  _$WalletError_MintNotConfiguredCopyWithImpl(this._self, this._then);

  final WalletError_MintNotConfigured _self;
  final $Res Function(WalletError_MintNotConfigured) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mint = null,}) {
  return _then(WalletError_MintNotConfigured(
mint: null == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_InvalidMint extends WalletError {
  const WalletError_InvalidMint({required this.mint}): super._();
  

 final  String mint;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_InvalidMintCopyWith<WalletError_InvalidMint> get copyWith => _$WalletError_InvalidMintCopyWithImpl<WalletError_InvalidMint>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_InvalidMint&&(identical(other.mint, mint) || other.mint == mint));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mint);
}

@override
String toString() {
    return 'WalletError.invalidMint(mint: $mint)';
}


}

/// @nodoc
abstract mixin class $WalletError_InvalidMintCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_InvalidMintCopyWith(WalletError_InvalidMint value, $Res Function(WalletError_InvalidMint) _then) = _$WalletError_InvalidMintCopyWithImpl;
@useResult
$Res call({
 String mint
});




}
/// @nodoc
class _$WalletError_InvalidMintCopyWithImpl<$Res>
    implements $WalletError_InvalidMintCopyWith<$Res> {
  _$WalletError_InvalidMintCopyWithImpl(this._self, this._then);

  final WalletError_InvalidMint _self;
  final $Res Function(WalletError_InvalidMint) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mint = null,}) {
  return _then(WalletError_InvalidMint(
mint: null == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_InvalidTokenProgram extends WalletError {
  const WalletError_InvalidTokenProgram({required this.mint, required this.tokenProgram}): super._();
  

 final  String mint;
 final  String tokenProgram;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_InvalidTokenProgramCopyWith<WalletError_InvalidTokenProgram> get copyWith => _$WalletError_InvalidTokenProgramCopyWithImpl<WalletError_InvalidTokenProgram>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_InvalidTokenProgram&&(identical(other.mint, mint) || other.mint == mint)&&(identical(other.tokenProgram, tokenProgram) || other.tokenProgram == tokenProgram));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mint,tokenProgram);
}

@override
String toString() {
    return 'WalletError.invalidTokenProgram(mint: $mint, tokenProgram: $tokenProgram)';
}


}

/// @nodoc
abstract mixin class $WalletError_InvalidTokenProgramCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_InvalidTokenProgramCopyWith(WalletError_InvalidTokenProgram value, $Res Function(WalletError_InvalidTokenProgram) _then) = _$WalletError_InvalidTokenProgramCopyWithImpl;
@useResult
$Res call({
 String mint, String tokenProgram
});




}
/// @nodoc
class _$WalletError_InvalidTokenProgramCopyWithImpl<$Res>
    implements $WalletError_InvalidTokenProgramCopyWith<$Res> {
  _$WalletError_InvalidTokenProgramCopyWithImpl(this._self, this._then);

  final WalletError_InvalidTokenProgram _self;
  final $Res Function(WalletError_InvalidTokenProgram) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mint = null,Object? tokenProgram = null,}) {
  return _then(WalletError_InvalidTokenProgram(
mint: null == mint ? _self.mint : mint // ignore: cast_nullable_to_non_nullable
as String,tokenProgram: null == tokenProgram ? _self.tokenProgram : tokenProgram // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_InvalidPubkey extends WalletError {
  const WalletError_InvalidPubkey({required this.value}): super._();
  

 final  String value;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_InvalidPubkeyCopyWith<WalletError_InvalidPubkey> get copyWith => _$WalletError_InvalidPubkeyCopyWithImpl<WalletError_InvalidPubkey>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_InvalidPubkey&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value);
}

@override
String toString() {
    return 'WalletError.invalidPubkey(value: $value)';
}


}

/// @nodoc
abstract mixin class $WalletError_InvalidPubkeyCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_InvalidPubkeyCopyWith(WalletError_InvalidPubkey value, $Res Function(WalletError_InvalidPubkey) _then) = _$WalletError_InvalidPubkeyCopyWithImpl;
@useResult
$Res call({
 String value
});




}
/// @nodoc
class _$WalletError_InvalidPubkeyCopyWithImpl<$Res>
    implements $WalletError_InvalidPubkeyCopyWith<$Res> {
  _$WalletError_InvalidPubkeyCopyWithImpl(this._self, this._then);

  final WalletError_InvalidPubkey _self;
  final $Res Function(WalletError_InvalidPubkey) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? value = null,}) {
  return _then(WalletError_InvalidPubkey(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_InvalidMaxSpendInputs extends WalletError {
  const WalletError_InvalidMaxSpendInputs({required this.maxInputs, required this.limit}): super._();
  

 final  BigInt maxInputs;
 final  BigInt limit;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_InvalidMaxSpendInputsCopyWith<WalletError_InvalidMaxSpendInputs> get copyWith => _$WalletError_InvalidMaxSpendInputsCopyWithImpl<WalletError_InvalidMaxSpendInputs>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_InvalidMaxSpendInputs&&(identical(other.maxInputs, maxInputs) || other.maxInputs == maxInputs)&&(identical(other.limit, limit) || other.limit == limit));
}


@override
int get hashCode {
    return Object.hash(runtimeType,maxInputs,limit);
}

@override
String toString() {
    return 'WalletError.invalidMaxSpendInputs(maxInputs: $maxInputs, limit: $limit)';
}


}

/// @nodoc
abstract mixin class $WalletError_InvalidMaxSpendInputsCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_InvalidMaxSpendInputsCopyWith(WalletError_InvalidMaxSpendInputs value, $Res Function(WalletError_InvalidMaxSpendInputs) _then) = _$WalletError_InvalidMaxSpendInputsCopyWithImpl;
@useResult
$Res call({
 BigInt maxInputs, BigInt limit
});




}
/// @nodoc
class _$WalletError_InvalidMaxSpendInputsCopyWithImpl<$Res>
    implements $WalletError_InvalidMaxSpendInputsCopyWith<$Res> {
  _$WalletError_InvalidMaxSpendInputsCopyWithImpl(this._self, this._then);

  final WalletError_InvalidMaxSpendInputs _self;
  final $Res Function(WalletError_InvalidMaxSpendInputs) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? maxInputs = null,Object? limit = null,}) {
  return _then(WalletError_InvalidMaxSpendInputs(
maxInputs: null == maxInputs ? _self.maxInputs : maxInputs // ignore: cast_nullable_to_non_nullable
as BigInt,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class WalletError_InvalidDerivationSignature extends WalletError {
  const WalletError_InvalidDerivationSignature(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_InvalidDerivationSignature);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.invalidDerivationSignature()';
}


}




/// @nodoc


class WalletError_InvalidWalletKeys extends WalletError {
  const WalletError_InvalidWalletKeys(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_InvalidWalletKeys);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.invalidWalletKeys()';
}


}




/// @nodoc


class WalletError_SignatureInvalid extends WalletError {
  const WalletError_SignatureInvalid(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_SignatureInvalid);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.signatureInvalid()';
}


}




/// @nodoc


class WalletError_SignatureCountMismatch extends WalletError {
  const WalletError_SignatureCountMismatch({required this.expected, required this.got}): super._();
  

 final  BigInt expected;
 final  BigInt got;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_SignatureCountMismatchCopyWith<WalletError_SignatureCountMismatch> get copyWith => _$WalletError_SignatureCountMismatchCopyWithImpl<WalletError_SignatureCountMismatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_SignatureCountMismatch&&(identical(other.expected, expected) || other.expected == expected)&&(identical(other.got, got) || other.got == got));
}


@override
int get hashCode {
    return Object.hash(runtimeType,expected,got);
}

@override
String toString() {
    return 'WalletError.signatureCountMismatch(expected: $expected, got: $got)';
}


}

/// @nodoc
abstract mixin class $WalletError_SignatureCountMismatchCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_SignatureCountMismatchCopyWith(WalletError_SignatureCountMismatch value, $Res Function(WalletError_SignatureCountMismatch) _then) = _$WalletError_SignatureCountMismatchCopyWithImpl;
@useResult
$Res call({
 BigInt expected, BigInt got
});




}
/// @nodoc
class _$WalletError_SignatureCountMismatchCopyWithImpl<$Res>
    implements $WalletError_SignatureCountMismatchCopyWith<$Res> {
  _$WalletError_SignatureCountMismatchCopyWithImpl(this._self, this._then);

  final WalletError_SignatureCountMismatch _self;
  final $Res Function(WalletError_SignatureCountMismatch) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? expected = null,Object? got = null,}) {
  return _then(WalletError_SignatureCountMismatch(
expected: null == expected ? _self.expected : expected // ignore: cast_nullable_to_non_nullable
as BigInt,got: null == got ? _self.got : got // ignore: cast_nullable_to_non_nullable
as BigInt,
  ));
}


}

/// @nodoc


class WalletError_TransactionOutcomeUnknown extends WalletError {
  const WalletError_TransactionOutcomeUnknown({required this.signature, required this.message}): super._();
  

 final  String signature;
 final  String message;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_TransactionOutcomeUnknownCopyWith<WalletError_TransactionOutcomeUnknown> get copyWith => _$WalletError_TransactionOutcomeUnknownCopyWithImpl<WalletError_TransactionOutcomeUnknown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_TransactionOutcomeUnknown&&(identical(other.signature, signature) || other.signature == signature)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,signature,message);
}

@override
String toString() {
    return 'WalletError.transactionOutcomeUnknown(signature: $signature, message: $message)';
}


}

/// @nodoc
abstract mixin class $WalletError_TransactionOutcomeUnknownCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_TransactionOutcomeUnknownCopyWith(WalletError_TransactionOutcomeUnknown value, $Res Function(WalletError_TransactionOutcomeUnknown) _then) = _$WalletError_TransactionOutcomeUnknownCopyWithImpl;
@useResult
$Res call({
 String signature, String message
});




}
/// @nodoc
class _$WalletError_TransactionOutcomeUnknownCopyWithImpl<$Res>
    implements $WalletError_TransactionOutcomeUnknownCopyWith<$Res> {
  _$WalletError_TransactionOutcomeUnknownCopyWithImpl(this._self, this._then);

  final WalletError_TransactionOutcomeUnknown _self;
  final $Res Function(WalletError_TransactionOutcomeUnknown) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? signature = null,Object? message = null,}) {
  return _then(WalletError_TransactionOutcomeUnknown(
signature: null == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_TransactionNotIndexed extends WalletError {
  const WalletError_TransactionNotIndexed({required this.signature, required this.message}): super._();
  

 final  String signature;
 final  String message;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_TransactionNotIndexedCopyWith<WalletError_TransactionNotIndexed> get copyWith => _$WalletError_TransactionNotIndexedCopyWithImpl<WalletError_TransactionNotIndexed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_TransactionNotIndexed&&(identical(other.signature, signature) || other.signature == signature)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,signature,message);
}

@override
String toString() {
    return 'WalletError.transactionNotIndexed(signature: $signature, message: $message)';
}


}

/// @nodoc
abstract mixin class $WalletError_TransactionNotIndexedCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_TransactionNotIndexedCopyWith(WalletError_TransactionNotIndexed value, $Res Function(WalletError_TransactionNotIndexed) _then) = _$WalletError_TransactionNotIndexedCopyWithImpl;
@useResult
$Res call({
 String signature, String message
});




}
/// @nodoc
class _$WalletError_TransactionNotIndexedCopyWithImpl<$Res>
    implements $WalletError_TransactionNotIndexedCopyWith<$Res> {
  _$WalletError_TransactionNotIndexedCopyWithImpl(this._self, this._then);

  final WalletError_TransactionNotIndexed _self;
  final $Res Function(WalletError_TransactionNotIndexed) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? signature = null,Object? message = null,}) {
  return _then(WalletError_TransactionNotIndexed(
signature: null == signature ? _self.signature : signature // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WalletError_ProverPolicyMissing extends WalletError {
  const WalletError_ProverPolicyMissing(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_ProverPolicyMissing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.proverPolicyMissing()';
}


}




/// @nodoc


class WalletError_ProofMalformed extends WalletError {
  const WalletError_ProofMalformed(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_ProofMalformed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.proofMalformed()';
}


}




/// @nodoc


class WalletError_ProofInvalid extends WalletError {
  const WalletError_ProofInvalid(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_ProofInvalid);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.proofInvalid()';
}


}




/// @nodoc


class WalletError_WalletClosed extends WalletError {
  const WalletError_WalletClosed(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_WalletClosed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WalletError.walletClosed()';
}


}




/// @nodoc


class WalletError_Client extends WalletError {
  const WalletError_Client({required this.message}): super._();
  

 final  String message;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletError_ClientCopyWith<WalletError_Client> get copyWith => _$WalletError_ClientCopyWithImpl<WalletError_Client>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletError_Client&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'WalletError.client(message: $message)';
}


}

/// @nodoc
abstract mixin class $WalletError_ClientCopyWith<$Res> implements $WalletErrorCopyWith<$Res> {
  factory $WalletError_ClientCopyWith(WalletError_Client value, $Res Function(WalletError_Client) _then) = _$WalletError_ClientCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$WalletError_ClientCopyWithImpl<$Res>
    implements $WalletError_ClientCopyWith<$Res> {
  _$WalletError_ClientCopyWithImpl(this._self, this._then);

  final WalletError_Client _self;
  final $Res Function(WalletError_Client) _then;

/// Create a copy of WalletError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(WalletError_Client(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
