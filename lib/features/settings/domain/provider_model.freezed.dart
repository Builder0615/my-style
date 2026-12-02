// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProviderModelConfig {

 String get id; String get name; Set<ProviderModelCapability> get capabilities; Set<ProviderModelInputCapability> get inputCapabilities;
/// Create a copy of ProviderModelConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderModelConfigCopyWith<ProviderModelConfig> get copyWith => _$ProviderModelConfigCopyWithImpl<ProviderModelConfig>(this as ProviderModelConfig, _$identity);

  /// Serializes this ProviderModelConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProviderModelConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderModelConfig&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.capabilities, _this.capabilities)&&const DeepCollectionEquality().equals(other.inputCapabilities, _this.inputCapabilities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProviderModelConfig;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.capabilities),const DeepCollectionEquality().hash(_this.inputCapabilities));
}

@override
String toString() {
  final _this = this as ProviderModelConfig;
  return 'ProviderModelConfig(id: ${_this.id}, name: ${_this.name}, capabilities: ${_this.capabilities}, inputCapabilities: ${_this.inputCapabilities})';
}


}

/// @nodoc
abstract mixin class $ProviderModelConfigCopyWith<$Res>  {
  factory $ProviderModelConfigCopyWith(ProviderModelConfig value, $Res Function(ProviderModelConfig) _then) = _$ProviderModelConfigCopyWithImpl;
@useResult
$Res call({
 String id, String name, Set<ProviderModelCapability> capabilities, Set<ProviderModelInputCapability> inputCapabilities
});




}
/// @nodoc
class _$ProviderModelConfigCopyWithImpl<$Res>
    implements $ProviderModelConfigCopyWith<$Res> {
  _$ProviderModelConfigCopyWithImpl(this._self, this._then);

  final ProviderModelConfig _self;
  final $Res Function(ProviderModelConfig) _then;

/// Create a copy of ProviderModelConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? capabilities = null,Object? inputCapabilities = null,}) {
  return _then(ProviderModelConfig(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,capabilities: null == capabilities ? _self.capabilities : capabilities // ignore: cast_nullable_to_non_nullable
as Set<ProviderModelCapability>,inputCapabilities: null == inputCapabilities ? _self.inputCapabilities : inputCapabilities // ignore: cast_nullable_to_non_nullable
as Set<ProviderModelInputCapability>,
  ));
}

}


/// Adds pattern-matching-related methods to [ProviderModelConfig].
extension ProviderModelConfigPatterns on ProviderModelConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderModelConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderModelConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderModelConfig value)  $default,){
final _that = this;
switch (_that) {
case _ProviderModelConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderModelConfig value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderModelConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  Set<ProviderModelCapability> capabilities,  Set<ProviderModelInputCapability> inputCapabilities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderModelConfig() when $default != null:
return $default(_that.id,_that.name,_that.capabilities,_that.inputCapabilities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  Set<ProviderModelCapability> capabilities,  Set<ProviderModelInputCapability> inputCapabilities)  $default,) {final _that = this;
switch (_that) {
case _ProviderModelConfig():
return $default(_that.id,_that.name,_that.capabilities,_that.inputCapabilities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  Set<ProviderModelCapability> capabilities,  Set<ProviderModelInputCapability> inputCapabilities)?  $default,) {final _that = this;
switch (_that) {
case _ProviderModelConfig() when $default != null:
return $default(_that.id,_that.name,_that.capabilities,_that.inputCapabilities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProviderModelConfig extends ProviderModelConfig {
  const _ProviderModelConfig({required this.id, required this.name,  Set<ProviderModelCapability> capabilities = const <ProviderModelCapability>{},  Set<ProviderModelInputCapability> inputCapabilities = const <ProviderModelInputCapability>{}}): _capabilities = capabilities,_inputCapabilities = inputCapabilities,super._();
  factory _ProviderModelConfig.fromJson(Map<String, dynamic> json) => _$ProviderModelConfigFromJson(json);

@override final  String id;
@override final  String name;
 final  Set<ProviderModelCapability> _capabilities;
@override@JsonKey() Set<ProviderModelCapability> get capabilities {
  if (_capabilities is EqualUnmodifiableSetView) return _capabilities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_capabilities);
}

 final  Set<ProviderModelInputCapability> _inputCapabilities;
@override@JsonKey() Set<ProviderModelInputCapability> get inputCapabilities {
  if (_inputCapabilities is EqualUnmodifiableSetView) return _inputCapabilities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_inputCapabilities);
}


/// Create a copy of ProviderModelConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderModelConfigCopyWith<_ProviderModelConfig> get copyWith => __$ProviderModelConfigCopyWithImpl<_ProviderModelConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProviderModelConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderModelConfig&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.capabilities, _capabilities)&&const DeepCollectionEquality().equals(other.inputCapabilities, _inputCapabilities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_capabilities),const DeepCollectionEquality().hash(_inputCapabilities));
}

@override
String toString() {
    return 'ProviderModelConfig(id: $id, name: $name, capabilities: $capabilities, inputCapabilities: $inputCapabilities)';
}


}

/// @nodoc
abstract mixin class _$ProviderModelConfigCopyWith<$Res> implements $ProviderModelConfigCopyWith<$Res> {
  factory _$ProviderModelConfigCopyWith(_ProviderModelConfig value, $Res Function(_ProviderModelConfig) _then) = __$ProviderModelConfigCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, Set<ProviderModelCapability> capabilities, Set<ProviderModelInputCapability> inputCapabilities
});




}
/// @nodoc
class __$ProviderModelConfigCopyWithImpl<$Res>
    implements _$ProviderModelConfigCopyWith<$Res> {
  __$ProviderModelConfigCopyWithImpl(this._self, this._then);

  final _ProviderModelConfig _self;
  final $Res Function(_ProviderModelConfig) _then;

/// Create a copy of ProviderModelConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? capabilities = null,Object? inputCapabilities = null,}) {
  return _then(_ProviderModelConfig(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,capabilities: null == capabilities ? _self._capabilities : capabilities // ignore: cast_nullable_to_non_nullable
as Set<ProviderModelCapability>,inputCapabilities: null == inputCapabilities ? _self._inputCapabilities : inputCapabilities // ignore: cast_nullable_to_non_nullable
as Set<ProviderModelInputCapability>,
  ));
}


}

// dart format on
