// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'model_routing_preferences.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ModelRoutingPreferences {

 ModelSelection? get defaultTextModel; ModelSelection? get defaultImageModel; bool get optimizePromptWithTextModel;
/// Create a copy of ModelRoutingPreferences
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelRoutingPreferencesCopyWith<ModelRoutingPreferences> get copyWith => _$ModelRoutingPreferencesCopyWithImpl<ModelRoutingPreferences>(this as ModelRoutingPreferences, _$identity);

  /// Serializes this ModelRoutingPreferences to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModelRoutingPreferences;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelRoutingPreferences&&(identical(other.defaultTextModel, _this.defaultTextModel) || other.defaultTextModel == _this.defaultTextModel)&&(identical(other.defaultImageModel, _this.defaultImageModel) || other.defaultImageModel == _this.defaultImageModel)&&(identical(other.optimizePromptWithTextModel, _this.optimizePromptWithTextModel) || other.optimizePromptWithTextModel == _this.optimizePromptWithTextModel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModelRoutingPreferences;
  return Object.hash(runtimeType,_this.defaultTextModel,_this.defaultImageModel,_this.optimizePromptWithTextModel);
}

@override
String toString() {
  final _this = this as ModelRoutingPreferences;
  return 'ModelRoutingPreferences(defaultTextModel: ${_this.defaultTextModel}, defaultImageModel: ${_this.defaultImageModel}, optimizePromptWithTextModel: ${_this.optimizePromptWithTextModel})';
}


}

/// @nodoc
abstract mixin class $ModelRoutingPreferencesCopyWith<$Res>  {
  factory $ModelRoutingPreferencesCopyWith(ModelRoutingPreferences value, $Res Function(ModelRoutingPreferences) _then) = _$ModelRoutingPreferencesCopyWithImpl;
@useResult
$Res call({
 ModelSelection? defaultTextModel, ModelSelection? defaultImageModel, bool optimizePromptWithTextModel
});


$ModelSelectionCopyWith<$Res>? get defaultTextModel;$ModelSelectionCopyWith<$Res>? get defaultImageModel;

}
/// @nodoc
class _$ModelRoutingPreferencesCopyWithImpl<$Res>
    implements $ModelRoutingPreferencesCopyWith<$Res> {
  _$ModelRoutingPreferencesCopyWithImpl(this._self, this._then);

  final ModelRoutingPreferences _self;
  final $Res Function(ModelRoutingPreferences) _then;

/// Create a copy of ModelRoutingPreferences
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? defaultTextModel = freezed,Object? defaultImageModel = freezed,Object? optimizePromptWithTextModel = null,}) {
  return _then(ModelRoutingPreferences(
defaultTextModel: freezed == defaultTextModel ? _self.defaultTextModel : defaultTextModel // ignore: cast_nullable_to_non_nullable
as ModelSelection?,defaultImageModel: freezed == defaultImageModel ? _self.defaultImageModel : defaultImageModel // ignore: cast_nullable_to_non_nullable
as ModelSelection?,optimizePromptWithTextModel: null == optimizePromptWithTextModel ? _self.optimizePromptWithTextModel : optimizePromptWithTextModel // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ModelRoutingPreferences
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModelSelectionCopyWith<$Res>? get defaultTextModel {
    if (_self.defaultTextModel == null) {
    return null;
  }

  return $ModelSelectionCopyWith<$Res>(_self.defaultTextModel!, (value) {
    return _then(_self.copyWith(defaultTextModel: value));
  });
}/// Create a copy of ModelRoutingPreferences
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModelSelectionCopyWith<$Res>? get defaultImageModel {
    if (_self.defaultImageModel == null) {
    return null;
  }

  return $ModelSelectionCopyWith<$Res>(_self.defaultImageModel!, (value) {
    return _then(_self.copyWith(defaultImageModel: value));
  });
}
}


/// Adds pattern-matching-related methods to [ModelRoutingPreferences].
extension ModelRoutingPreferencesPatterns on ModelRoutingPreferences {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelRoutingPreferences value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelRoutingPreferences() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelRoutingPreferences value)  $default,){
final _that = this;
switch (_that) {
case _ModelRoutingPreferences():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelRoutingPreferences value)?  $default,){
final _that = this;
switch (_that) {
case _ModelRoutingPreferences() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ModelSelection? defaultTextModel,  ModelSelection? defaultImageModel,  bool optimizePromptWithTextModel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelRoutingPreferences() when $default != null:
return $default(_that.defaultTextModel,_that.defaultImageModel,_that.optimizePromptWithTextModel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ModelSelection? defaultTextModel,  ModelSelection? defaultImageModel,  bool optimizePromptWithTextModel)  $default,) {final _that = this;
switch (_that) {
case _ModelRoutingPreferences():
return $default(_that.defaultTextModel,_that.defaultImageModel,_that.optimizePromptWithTextModel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ModelSelection? defaultTextModel,  ModelSelection? defaultImageModel,  bool optimizePromptWithTextModel)?  $default,) {final _that = this;
switch (_that) {
case _ModelRoutingPreferences() when $default != null:
return $default(_that.defaultTextModel,_that.defaultImageModel,_that.optimizePromptWithTextModel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModelRoutingPreferences implements ModelRoutingPreferences {
  const _ModelRoutingPreferences({this.defaultTextModel, this.defaultImageModel, this.optimizePromptWithTextModel = false});
  factory _ModelRoutingPreferences.fromJson(Map<String, dynamic> json) => _$ModelRoutingPreferencesFromJson(json);

@override final  ModelSelection? defaultTextModel;
@override final  ModelSelection? defaultImageModel;
@override@JsonKey() final  bool optimizePromptWithTextModel;

/// Create a copy of ModelRoutingPreferences
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelRoutingPreferencesCopyWith<_ModelRoutingPreferences> get copyWith => __$ModelRoutingPreferencesCopyWithImpl<_ModelRoutingPreferences>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModelRoutingPreferencesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelRoutingPreferences&&(identical(other.defaultTextModel, defaultTextModel) || other.defaultTextModel == defaultTextModel)&&(identical(other.defaultImageModel, defaultImageModel) || other.defaultImageModel == defaultImageModel)&&(identical(other.optimizePromptWithTextModel, optimizePromptWithTextModel) || other.optimizePromptWithTextModel == optimizePromptWithTextModel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,defaultTextModel,defaultImageModel,optimizePromptWithTextModel);
}

@override
String toString() {
    return 'ModelRoutingPreferences(defaultTextModel: $defaultTextModel, defaultImageModel: $defaultImageModel, optimizePromptWithTextModel: $optimizePromptWithTextModel)';
}


}

/// @nodoc
abstract mixin class _$ModelRoutingPreferencesCopyWith<$Res> implements $ModelRoutingPreferencesCopyWith<$Res> {
  factory _$ModelRoutingPreferencesCopyWith(_ModelRoutingPreferences value, $Res Function(_ModelRoutingPreferences) _then) = __$ModelRoutingPreferencesCopyWithImpl;
@override @useResult
$Res call({
 ModelSelection? defaultTextModel, ModelSelection? defaultImageModel, bool optimizePromptWithTextModel
});


@override $ModelSelectionCopyWith<$Res>? get defaultTextModel;@override $ModelSelectionCopyWith<$Res>? get defaultImageModel;

}
/// @nodoc
class __$ModelRoutingPreferencesCopyWithImpl<$Res>
    implements _$ModelRoutingPreferencesCopyWith<$Res> {
  __$ModelRoutingPreferencesCopyWithImpl(this._self, this._then);

  final _ModelRoutingPreferences _self;
  final $Res Function(_ModelRoutingPreferences) _then;

/// Create a copy of ModelRoutingPreferences
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? defaultTextModel = freezed,Object? defaultImageModel = freezed,Object? optimizePromptWithTextModel = null,}) {
  return _then(_ModelRoutingPreferences(
defaultTextModel: freezed == defaultTextModel ? _self.defaultTextModel : defaultTextModel // ignore: cast_nullable_to_non_nullable
as ModelSelection?,defaultImageModel: freezed == defaultImageModel ? _self.defaultImageModel : defaultImageModel // ignore: cast_nullable_to_non_nullable
as ModelSelection?,optimizePromptWithTextModel: null == optimizePromptWithTextModel ? _self.optimizePromptWithTextModel : optimizePromptWithTextModel // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ModelRoutingPreferences
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModelSelectionCopyWith<$Res>? get defaultTextModel {
    if (_self.defaultTextModel == null) {
    return null;
  }

  return $ModelSelectionCopyWith<$Res>(_self.defaultTextModel!, (value) {
    return _then(_self.copyWith(defaultTextModel: value));
  });
}/// Create a copy of ModelRoutingPreferences
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModelSelectionCopyWith<$Res>? get defaultImageModel {
    if (_self.defaultImageModel == null) {
    return null;
  }

  return $ModelSelectionCopyWith<$Res>(_self.defaultImageModel!, (value) {
    return _then(_self.copyWith(defaultImageModel: value));
  });
}
}

// dart format on
