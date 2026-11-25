// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inspiration_repository.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InspirationLook {

 String get path; String get mimeType; List<String> get referenceAssetIds;
/// Create a copy of InspirationLook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InspirationLookCopyWith<InspirationLook> get copyWith => _$InspirationLookCopyWithImpl<InspirationLook>(this as InspirationLook, _$identity);

  /// Serializes this InspirationLook to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InspirationLook;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InspirationLook&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType)&&const DeepCollectionEquality().equals(other.referenceAssetIds, _this.referenceAssetIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InspirationLook;
  return Object.hash(runtimeType,_this.path,_this.mimeType,const DeepCollectionEquality().hash(_this.referenceAssetIds));
}

@override
String toString() {
  final _this = this as InspirationLook;
  return 'InspirationLook(path: ${_this.path}, mimeType: ${_this.mimeType}, referenceAssetIds: ${_this.referenceAssetIds})';
}


}

/// @nodoc
abstract mixin class $InspirationLookCopyWith<$Res>  {
  factory $InspirationLookCopyWith(InspirationLook value, $Res Function(InspirationLook) _then) = _$InspirationLookCopyWithImpl;
@useResult
$Res call({
 String path, String mimeType, List<String> referenceAssetIds
});




}
/// @nodoc
class _$InspirationLookCopyWithImpl<$Res>
    implements $InspirationLookCopyWith<$Res> {
  _$InspirationLookCopyWithImpl(this._self, this._then);

  final InspirationLook _self;
  final $Res Function(InspirationLook) _then;

/// Create a copy of InspirationLook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? mimeType = null,Object? referenceAssetIds = null,}) {
  return _then(InspirationLook(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,referenceAssetIds: null == referenceAssetIds ? _self.referenceAssetIds : referenceAssetIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [InspirationLook].
extension InspirationLookPatterns on InspirationLook {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InspirationLook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InspirationLook() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InspirationLook value)  $default,){
final _that = this;
switch (_that) {
case _InspirationLook():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InspirationLook value)?  $default,){
final _that = this;
switch (_that) {
case _InspirationLook() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  String mimeType,  List<String> referenceAssetIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InspirationLook() when $default != null:
return $default(_that.path,_that.mimeType,_that.referenceAssetIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  String mimeType,  List<String> referenceAssetIds)  $default,) {final _that = this;
switch (_that) {
case _InspirationLook():
return $default(_that.path,_that.mimeType,_that.referenceAssetIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  String mimeType,  List<String> referenceAssetIds)?  $default,) {final _that = this;
switch (_that) {
case _InspirationLook() when $default != null:
return $default(_that.path,_that.mimeType,_that.referenceAssetIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InspirationLook implements InspirationLook {
  const _InspirationLook({required this.path, required this.mimeType,  List<String> referenceAssetIds = const <String>[]}): _referenceAssetIds = referenceAssetIds;
  factory _InspirationLook.fromJson(Map<String, dynamic> json) => _$InspirationLookFromJson(json);

@override final  String path;
@override final  String mimeType;
 final  List<String> _referenceAssetIds;
@override@JsonKey() List<String> get referenceAssetIds {
  if (_referenceAssetIds is EqualUnmodifiableListView) return _referenceAssetIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_referenceAssetIds);
}


/// Create a copy of InspirationLook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InspirationLookCopyWith<_InspirationLook> get copyWith => __$InspirationLookCopyWithImpl<_InspirationLook>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InspirationLookToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InspirationLook&&(identical(other.path, path) || other.path == path)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&const DeepCollectionEquality().equals(other.referenceAssetIds, _referenceAssetIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,path,mimeType,const DeepCollectionEquality().hash(_referenceAssetIds));
}

@override
String toString() {
    return 'InspirationLook(path: $path, mimeType: $mimeType, referenceAssetIds: $referenceAssetIds)';
}


}

/// @nodoc
abstract mixin class _$InspirationLookCopyWith<$Res> implements $InspirationLookCopyWith<$Res> {
  factory _$InspirationLookCopyWith(_InspirationLook value, $Res Function(_InspirationLook) _then) = __$InspirationLookCopyWithImpl;
@override @useResult
$Res call({
 String path, String mimeType, List<String> referenceAssetIds
});




}
/// @nodoc
class __$InspirationLookCopyWithImpl<$Res>
    implements _$InspirationLookCopyWith<$Res> {
  __$InspirationLookCopyWithImpl(this._self, this._then);

  final _InspirationLook _self;
  final $Res Function(_InspirationLook) _then;

/// Create a copy of InspirationLook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? mimeType = null,Object? referenceAssetIds = null,}) {
  return _then(_InspirationLook(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,referenceAssetIds: null == referenceAssetIds ? _self._referenceAssetIds : referenceAssetIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$DailyInspirationSnapshot {

 String get dayKey; DateTime get generatedAt; List<InspirationLook> get looks;
/// Create a copy of DailyInspirationSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyInspirationSnapshotCopyWith<DailyInspirationSnapshot> get copyWith => _$DailyInspirationSnapshotCopyWithImpl<DailyInspirationSnapshot>(this as DailyInspirationSnapshot, _$identity);

  /// Serializes this DailyInspirationSnapshot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DailyInspirationSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyInspirationSnapshot&&(identical(other.dayKey, _this.dayKey) || other.dayKey == _this.dayKey)&&(identical(other.generatedAt, _this.generatedAt) || other.generatedAt == _this.generatedAt)&&const DeepCollectionEquality().equals(other.looks, _this.looks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DailyInspirationSnapshot;
  return Object.hash(runtimeType,_this.dayKey,_this.generatedAt,const DeepCollectionEquality().hash(_this.looks));
}

@override
String toString() {
  final _this = this as DailyInspirationSnapshot;
  return 'DailyInspirationSnapshot(dayKey: ${_this.dayKey}, generatedAt: ${_this.generatedAt}, looks: ${_this.looks})';
}


}

/// @nodoc
abstract mixin class $DailyInspirationSnapshotCopyWith<$Res>  {
  factory $DailyInspirationSnapshotCopyWith(DailyInspirationSnapshot value, $Res Function(DailyInspirationSnapshot) _then) = _$DailyInspirationSnapshotCopyWithImpl;
@useResult
$Res call({
 String dayKey, DateTime generatedAt, List<InspirationLook> looks
});




}
/// @nodoc
class _$DailyInspirationSnapshotCopyWithImpl<$Res>
    implements $DailyInspirationSnapshotCopyWith<$Res> {
  _$DailyInspirationSnapshotCopyWithImpl(this._self, this._then);

  final DailyInspirationSnapshot _self;
  final $Res Function(DailyInspirationSnapshot) _then;

/// Create a copy of DailyInspirationSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dayKey = null,Object? generatedAt = null,Object? looks = null,}) {
  return _then(DailyInspirationSnapshot(
dayKey: null == dayKey ? _self.dayKey : dayKey // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,looks: null == looks ? _self.looks : looks // ignore: cast_nullable_to_non_nullable
as List<InspirationLook>,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyInspirationSnapshot].
extension DailyInspirationSnapshotPatterns on DailyInspirationSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyInspirationSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyInspirationSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyInspirationSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _DailyInspirationSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyInspirationSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _DailyInspirationSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String dayKey,  DateTime generatedAt,  List<InspirationLook> looks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyInspirationSnapshot() when $default != null:
return $default(_that.dayKey,_that.generatedAt,_that.looks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String dayKey,  DateTime generatedAt,  List<InspirationLook> looks)  $default,) {final _that = this;
switch (_that) {
case _DailyInspirationSnapshot():
return $default(_that.dayKey,_that.generatedAt,_that.looks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String dayKey,  DateTime generatedAt,  List<InspirationLook> looks)?  $default,) {final _that = this;
switch (_that) {
case _DailyInspirationSnapshot() when $default != null:
return $default(_that.dayKey,_that.generatedAt,_that.looks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DailyInspirationSnapshot implements DailyInspirationSnapshot {
  const _DailyInspirationSnapshot({required this.dayKey, required this.generatedAt, required  List<InspirationLook> looks}): _looks = looks;
  factory _DailyInspirationSnapshot.fromJson(Map<String, dynamic> json) => _$DailyInspirationSnapshotFromJson(json);

@override final  String dayKey;
@override final  DateTime generatedAt;
 final  List<InspirationLook> _looks;
@override List<InspirationLook> get looks {
  if (_looks is EqualUnmodifiableListView) return _looks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_looks);
}


/// Create a copy of DailyInspirationSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyInspirationSnapshotCopyWith<_DailyInspirationSnapshot> get copyWith => __$DailyInspirationSnapshotCopyWithImpl<_DailyInspirationSnapshot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyInspirationSnapshotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyInspirationSnapshot&&(identical(other.dayKey, dayKey) || other.dayKey == dayKey)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&const DeepCollectionEquality().equals(other.looks, _looks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dayKey,generatedAt,const DeepCollectionEquality().hash(_looks));
}

@override
String toString() {
    return 'DailyInspirationSnapshot(dayKey: $dayKey, generatedAt: $generatedAt, looks: $looks)';
}


}

/// @nodoc
abstract mixin class _$DailyInspirationSnapshotCopyWith<$Res> implements $DailyInspirationSnapshotCopyWith<$Res> {
  factory _$DailyInspirationSnapshotCopyWith(_DailyInspirationSnapshot value, $Res Function(_DailyInspirationSnapshot) _then) = __$DailyInspirationSnapshotCopyWithImpl;
@override @useResult
$Res call({
 String dayKey, DateTime generatedAt, List<InspirationLook> looks
});




}
/// @nodoc
class __$DailyInspirationSnapshotCopyWithImpl<$Res>
    implements _$DailyInspirationSnapshotCopyWith<$Res> {
  __$DailyInspirationSnapshotCopyWithImpl(this._self, this._then);

  final _DailyInspirationSnapshot _self;
  final $Res Function(_DailyInspirationSnapshot) _then;

/// Create a copy of DailyInspirationSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dayKey = null,Object? generatedAt = null,Object? looks = null,}) {
  return _then(_DailyInspirationSnapshot(
dayKey: null == dayKey ? _self.dayKey : dayKey // ignore: cast_nullable_to_non_nullable
as String,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,looks: null == looks ? _self._looks : looks // ignore: cast_nullable_to_non_nullable
as List<InspirationLook>,
  ));
}


}

// dart format on
