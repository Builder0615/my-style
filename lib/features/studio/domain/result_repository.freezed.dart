// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'result_repository.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GeneratedRecord {

 String get id; String get path; DateTime get savedAt; String get mimeType;
/// Create a copy of GeneratedRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GeneratedRecordCopyWith<GeneratedRecord> get copyWith => _$GeneratedRecordCopyWithImpl<GeneratedRecord>(this as GeneratedRecord, _$identity);

  /// Serializes this GeneratedRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GeneratedRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GeneratedRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.savedAt, _this.savedAt) || other.savedAt == _this.savedAt)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GeneratedRecord;
  return Object.hash(runtimeType,_this.id,_this.path,_this.savedAt,_this.mimeType);
}

@override
String toString() {
  final _this = this as GeneratedRecord;
  return 'GeneratedRecord(id: ${_this.id}, path: ${_this.path}, savedAt: ${_this.savedAt}, mimeType: ${_this.mimeType})';
}


}

/// @nodoc
abstract mixin class $GeneratedRecordCopyWith<$Res>  {
  factory $GeneratedRecordCopyWith(GeneratedRecord value, $Res Function(GeneratedRecord) _then) = _$GeneratedRecordCopyWithImpl;
@useResult
$Res call({
 String id, String path, DateTime savedAt, String mimeType
});




}
/// @nodoc
class _$GeneratedRecordCopyWithImpl<$Res>
    implements $GeneratedRecordCopyWith<$Res> {
  _$GeneratedRecordCopyWithImpl(this._self, this._then);

  final GeneratedRecord _self;
  final $Res Function(GeneratedRecord) _then;

/// Create a copy of GeneratedRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? path = null,Object? savedAt = null,Object? mimeType = null,}) {
  return _then(GeneratedRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GeneratedRecord].
extension GeneratedRecordPatterns on GeneratedRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GeneratedRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GeneratedRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GeneratedRecord value)  $default,){
final _that = this;
switch (_that) {
case _GeneratedRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GeneratedRecord value)?  $default,){
final _that = this;
switch (_that) {
case _GeneratedRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String path,  DateTime savedAt,  String mimeType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GeneratedRecord() when $default != null:
return $default(_that.id,_that.path,_that.savedAt,_that.mimeType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String path,  DateTime savedAt,  String mimeType)  $default,) {final _that = this;
switch (_that) {
case _GeneratedRecord():
return $default(_that.id,_that.path,_that.savedAt,_that.mimeType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String path,  DateTime savedAt,  String mimeType)?  $default,) {final _that = this;
switch (_that) {
case _GeneratedRecord() when $default != null:
return $default(_that.id,_that.path,_that.savedAt,_that.mimeType);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GeneratedRecord implements GeneratedRecord {
  const _GeneratedRecord({required this.id, required this.path, required this.savedAt, this.mimeType = 'image/png'});
  factory _GeneratedRecord.fromJson(Map<String, dynamic> json) => _$GeneratedRecordFromJson(json);

@override final  String id;
@override final  String path;
@override final  DateTime savedAt;
@override@JsonKey() final  String mimeType;

/// Create a copy of GeneratedRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GeneratedRecordCopyWith<_GeneratedRecord> get copyWith => __$GeneratedRecordCopyWithImpl<_GeneratedRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GeneratedRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GeneratedRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.path, path) || other.path == path)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,path,savedAt,mimeType);
}

@override
String toString() {
    return 'GeneratedRecord(id: $id, path: $path, savedAt: $savedAt, mimeType: $mimeType)';
}


}

/// @nodoc
abstract mixin class _$GeneratedRecordCopyWith<$Res> implements $GeneratedRecordCopyWith<$Res> {
  factory _$GeneratedRecordCopyWith(_GeneratedRecord value, $Res Function(_GeneratedRecord) _then) = __$GeneratedRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String path, DateTime savedAt, String mimeType
});




}
/// @nodoc
class __$GeneratedRecordCopyWithImpl<$Res>
    implements _$GeneratedRecordCopyWith<$Res> {
  __$GeneratedRecordCopyWithImpl(this._self, this._then);

  final _GeneratedRecord _self;
  final $Res Function(_GeneratedRecord) _then;

/// Create a copy of GeneratedRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? path = null,Object? savedAt = null,Object? mimeType = null,}) {
  return _then(_GeneratedRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
