// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'model_selection.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ModelSelection {

 String get profileId; String get modelId;
/// Create a copy of ModelSelection
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelSelectionCopyWith<ModelSelection> get copyWith => _$ModelSelectionCopyWithImpl<ModelSelection>(this as ModelSelection, _$identity);

  /// Serializes this ModelSelection to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModelSelection;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelSelection&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.modelId, _this.modelId) || other.modelId == _this.modelId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModelSelection;
  return Object.hash(runtimeType,_this.profileId,_this.modelId);
}

@override
String toString() {
  final _this = this as ModelSelection;
  return 'ModelSelection(profileId: ${_this.profileId}, modelId: ${_this.modelId})';
}


}

/// @nodoc
abstract mixin class $ModelSelectionCopyWith<$Res>  {
  factory $ModelSelectionCopyWith(ModelSelection value, $Res Function(ModelSelection) _then) = _$ModelSelectionCopyWithImpl;
@useResult
$Res call({
 String profileId, String modelId
});




}
/// @nodoc
class _$ModelSelectionCopyWithImpl<$Res>
    implements $ModelSelectionCopyWith<$Res> {
  _$ModelSelectionCopyWithImpl(this._self, this._then);

  final ModelSelection _self;
  final $Res Function(ModelSelection) _then;

/// Create a copy of ModelSelection
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profileId = null,Object? modelId = null,}) {
  return _then(ModelSelection(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ModelSelection].
extension ModelSelectionPatterns on ModelSelection {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelSelection value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelSelection() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelSelection value)  $default,){
final _that = this;
switch (_that) {
case _ModelSelection():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelSelection value)?  $default,){
final _that = this;
switch (_that) {
case _ModelSelection() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String profileId,  String modelId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelSelection() when $default != null:
return $default(_that.profileId,_that.modelId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String profileId,  String modelId)  $default,) {final _that = this;
switch (_that) {
case _ModelSelection():
return $default(_that.profileId,_that.modelId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String profileId,  String modelId)?  $default,) {final _that = this;
switch (_that) {
case _ModelSelection() when $default != null:
return $default(_that.profileId,_that.modelId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModelSelection implements ModelSelection {
  const _ModelSelection({required this.profileId, required this.modelId});
  factory _ModelSelection.fromJson(Map<String, dynamic> json) => _$ModelSelectionFromJson(json);

@override final  String profileId;
@override final  String modelId;

/// Create a copy of ModelSelection
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelSelectionCopyWith<_ModelSelection> get copyWith => __$ModelSelectionCopyWithImpl<_ModelSelection>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModelSelectionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelSelection&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.modelId, modelId) || other.modelId == modelId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,profileId,modelId);
}

@override
String toString() {
    return 'ModelSelection(profileId: $profileId, modelId: $modelId)';
}


}

/// @nodoc
abstract mixin class _$ModelSelectionCopyWith<$Res> implements $ModelSelectionCopyWith<$Res> {
  factory _$ModelSelectionCopyWith(_ModelSelection value, $Res Function(_ModelSelection) _then) = __$ModelSelectionCopyWithImpl;
@override @useResult
$Res call({
 String profileId, String modelId
});




}
/// @nodoc
class __$ModelSelectionCopyWithImpl<$Res>
    implements _$ModelSelectionCopyWith<$Res> {
  __$ModelSelectionCopyWithImpl(this._self, this._then);

  final _ModelSelection _self;
  final $Res Function(_ModelSelection) _then;

/// Create a copy of ModelSelection
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profileId = null,Object? modelId = null,}) {
  return _then(_ModelSelection(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,modelId: null == modelId ? _self.modelId : modelId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
