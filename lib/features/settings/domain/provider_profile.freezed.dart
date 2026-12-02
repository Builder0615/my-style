// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProviderProfile {

 String get id; String get providerId; String get name; String get baseUrl; String get protocol; String get model; bool get hasApiKey; String get region; bool get isCustom; bool get supportsImageGeneration; List<ProviderModelCapability> get modelCapabilities; List<ProviderModelConfig> get enabledModels;
/// Create a copy of ProviderProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderProfileCopyWith<ProviderProfile> get copyWith => _$ProviderProfileCopyWithImpl<ProviderProfile>(this as ProviderProfile, _$identity);

  /// Serializes this ProviderProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProviderProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.providerId, _this.providerId) || other.providerId == _this.providerId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.baseUrl, _this.baseUrl) || other.baseUrl == _this.baseUrl)&&(identical(other.protocol, _this.protocol) || other.protocol == _this.protocol)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.hasApiKey, _this.hasApiKey) || other.hasApiKey == _this.hasApiKey)&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.isCustom, _this.isCustom) || other.isCustom == _this.isCustom)&&(identical(other.supportsImageGeneration, _this.supportsImageGeneration) || other.supportsImageGeneration == _this.supportsImageGeneration)&&const DeepCollectionEquality().equals(other.modelCapabilities, _this.modelCapabilities)&&const DeepCollectionEquality().equals(other.enabledModels, _this.enabledModels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProviderProfile;
  return Object.hash(runtimeType,_this.id,_this.providerId,_this.name,_this.baseUrl,_this.protocol,_this.model,_this.hasApiKey,_this.region,_this.isCustom,_this.supportsImageGeneration,const DeepCollectionEquality().hash(_this.modelCapabilities),const DeepCollectionEquality().hash(_this.enabledModels));
}

@override
String toString() {
  final _this = this as ProviderProfile;
  return 'ProviderProfile(id: ${_this.id}, providerId: ${_this.providerId}, name: ${_this.name}, baseUrl: ${_this.baseUrl}, protocol: ${_this.protocol}, model: ${_this.model}, hasApiKey: ${_this.hasApiKey}, region: ${_this.region}, isCustom: ${_this.isCustom}, supportsImageGeneration: ${_this.supportsImageGeneration}, modelCapabilities: ${_this.modelCapabilities}, enabledModels: ${_this.enabledModels})';
}


}

/// @nodoc
abstract mixin class $ProviderProfileCopyWith<$Res>  {
  factory $ProviderProfileCopyWith(ProviderProfile value, $Res Function(ProviderProfile) _then) = _$ProviderProfileCopyWithImpl;
@useResult
$Res call({
 String id, String providerId, String name, String baseUrl, String protocol, String model, bool hasApiKey, String region, bool isCustom, bool supportsImageGeneration, List<ProviderModelCapability> modelCapabilities, List<ProviderModelConfig> enabledModels
});




}
/// @nodoc
class _$ProviderProfileCopyWithImpl<$Res>
    implements $ProviderProfileCopyWith<$Res> {
  _$ProviderProfileCopyWithImpl(this._self, this._then);

  final ProviderProfile _self;
  final $Res Function(ProviderProfile) _then;

/// Create a copy of ProviderProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? providerId = null,Object? name = null,Object? baseUrl = null,Object? protocol = null,Object? model = null,Object? hasApiKey = null,Object? region = null,Object? isCustom = null,Object? supportsImageGeneration = null,Object? modelCapabilities = null,Object? enabledModels = null,}) {
  return _then(ProviderProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,protocol: null == protocol ? _self.protocol : protocol // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,hasApiKey: null == hasApiKey ? _self.hasApiKey : hasApiKey // ignore: cast_nullable_to_non_nullable
as bool,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,supportsImageGeneration: null == supportsImageGeneration ? _self.supportsImageGeneration : supportsImageGeneration // ignore: cast_nullable_to_non_nullable
as bool,modelCapabilities: null == modelCapabilities ? _self.modelCapabilities : modelCapabilities // ignore: cast_nullable_to_non_nullable
as List<ProviderModelCapability>,enabledModels: null == enabledModels ? _self.enabledModels : enabledModels // ignore: cast_nullable_to_non_nullable
as List<ProviderModelConfig>,
  ));
}

}


/// Adds pattern-matching-related methods to [ProviderProfile].
extension ProviderProfilePatterns on ProviderProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderProfile value)  $default,){
final _that = this;
switch (_that) {
case _ProviderProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderProfile value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String providerId,  String name,  String baseUrl,  String protocol,  String model,  bool hasApiKey,  String region,  bool isCustom,  bool supportsImageGeneration,  List<ProviderModelCapability> modelCapabilities,  List<ProviderModelConfig> enabledModels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderProfile() when $default != null:
return $default(_that.id,_that.providerId,_that.name,_that.baseUrl,_that.protocol,_that.model,_that.hasApiKey,_that.region,_that.isCustom,_that.supportsImageGeneration,_that.modelCapabilities,_that.enabledModels);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String providerId,  String name,  String baseUrl,  String protocol,  String model,  bool hasApiKey,  String region,  bool isCustom,  bool supportsImageGeneration,  List<ProviderModelCapability> modelCapabilities,  List<ProviderModelConfig> enabledModels)  $default,) {final _that = this;
switch (_that) {
case _ProviderProfile():
return $default(_that.id,_that.providerId,_that.name,_that.baseUrl,_that.protocol,_that.model,_that.hasApiKey,_that.region,_that.isCustom,_that.supportsImageGeneration,_that.modelCapabilities,_that.enabledModels);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String providerId,  String name,  String baseUrl,  String protocol,  String model,  bool hasApiKey,  String region,  bool isCustom,  bool supportsImageGeneration,  List<ProviderModelCapability> modelCapabilities,  List<ProviderModelConfig> enabledModels)?  $default,) {final _that = this;
switch (_that) {
case _ProviderProfile() when $default != null:
return $default(_that.id,_that.providerId,_that.name,_that.baseUrl,_that.protocol,_that.model,_that.hasApiKey,_that.region,_that.isCustom,_that.supportsImageGeneration,_that.modelCapabilities,_that.enabledModels);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProviderProfile extends ProviderProfile {
  const _ProviderProfile({required this.id, required this.providerId, required this.name, required this.baseUrl, required this.protocol, required this.model, required this.hasApiKey, this.region = '', this.isCustom = false, this.supportsImageGeneration = false,  List<ProviderModelCapability> modelCapabilities = const <ProviderModelCapability>[],  List<ProviderModelConfig> enabledModels = const <ProviderModelConfig>[]}): _modelCapabilities = modelCapabilities,_enabledModels = enabledModels,super._();
  factory _ProviderProfile.fromJson(Map<String, dynamic> json) => _$ProviderProfileFromJson(json);

@override final  String id;
@override final  String providerId;
@override final  String name;
@override final  String baseUrl;
@override final  String protocol;
@override final  String model;
@override final  bool hasApiKey;
@override@JsonKey() final  String region;
@override@JsonKey() final  bool isCustom;
@override@JsonKey() final  bool supportsImageGeneration;
 final  List<ProviderModelCapability> _modelCapabilities;
@override@JsonKey() List<ProviderModelCapability> get modelCapabilities {
  if (_modelCapabilities is EqualUnmodifiableListView) return _modelCapabilities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_modelCapabilities);
}

 final  List<ProviderModelConfig> _enabledModels;
@override@JsonKey() List<ProviderModelConfig> get enabledModels {
  if (_enabledModels is EqualUnmodifiableListView) return _enabledModels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_enabledModels);
}


/// Create a copy of ProviderProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderProfileCopyWith<_ProviderProfile> get copyWith => __$ProviderProfileCopyWithImpl<_ProviderProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProviderProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.providerId, providerId) || other.providerId == providerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.baseUrl, baseUrl) || other.baseUrl == baseUrl)&&(identical(other.protocol, protocol) || other.protocol == protocol)&&(identical(other.model, model) || other.model == model)&&(identical(other.hasApiKey, hasApiKey) || other.hasApiKey == hasApiKey)&&(identical(other.region, region) || other.region == region)&&(identical(other.isCustom, isCustom) || other.isCustom == isCustom)&&(identical(other.supportsImageGeneration, supportsImageGeneration) || other.supportsImageGeneration == supportsImageGeneration)&&const DeepCollectionEquality().equals(other.modelCapabilities, _modelCapabilities)&&const DeepCollectionEquality().equals(other.enabledModels, _enabledModels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,providerId,name,baseUrl,protocol,model,hasApiKey,region,isCustom,supportsImageGeneration,const DeepCollectionEquality().hash(_modelCapabilities),const DeepCollectionEquality().hash(_enabledModels));
}

@override
String toString() {
    return 'ProviderProfile(id: $id, providerId: $providerId, name: $name, baseUrl: $baseUrl, protocol: $protocol, model: $model, hasApiKey: $hasApiKey, region: $region, isCustom: $isCustom, supportsImageGeneration: $supportsImageGeneration, modelCapabilities: $modelCapabilities, enabledModels: $enabledModels)';
}


}

/// @nodoc
abstract mixin class _$ProviderProfileCopyWith<$Res> implements $ProviderProfileCopyWith<$Res> {
  factory _$ProviderProfileCopyWith(_ProviderProfile value, $Res Function(_ProviderProfile) _then) = __$ProviderProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String providerId, String name, String baseUrl, String protocol, String model, bool hasApiKey, String region, bool isCustom, bool supportsImageGeneration, List<ProviderModelCapability> modelCapabilities, List<ProviderModelConfig> enabledModels
});




}
/// @nodoc
class __$ProviderProfileCopyWithImpl<$Res>
    implements _$ProviderProfileCopyWith<$Res> {
  __$ProviderProfileCopyWithImpl(this._self, this._then);

  final _ProviderProfile _self;
  final $Res Function(_ProviderProfile) _then;

/// Create a copy of ProviderProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? providerId = null,Object? name = null,Object? baseUrl = null,Object? protocol = null,Object? model = null,Object? hasApiKey = null,Object? region = null,Object? isCustom = null,Object? supportsImageGeneration = null,Object? modelCapabilities = null,Object? enabledModels = null,}) {
  return _then(_ProviderProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,providerId: null == providerId ? _self.providerId : providerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,protocol: null == protocol ? _self.protocol : protocol // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,hasApiKey: null == hasApiKey ? _self.hasApiKey : hasApiKey // ignore: cast_nullable_to_non_nullable
as bool,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,isCustom: null == isCustom ? _self.isCustom : isCustom // ignore: cast_nullable_to_non_nullable
as bool,supportsImageGeneration: null == supportsImageGeneration ? _self.supportsImageGeneration : supportsImageGeneration // ignore: cast_nullable_to_non_nullable
as bool,modelCapabilities: null == modelCapabilities ? _self._modelCapabilities : modelCapabilities // ignore: cast_nullable_to_non_nullable
as List<ProviderModelCapability>,enabledModels: null == enabledModels ? _self._enabledModels : enabledModels // ignore: cast_nullable_to_non_nullable
as List<ProviderModelConfig>,
  ));
}


}

// dart format on
