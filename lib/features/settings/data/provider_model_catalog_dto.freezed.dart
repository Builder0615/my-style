// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'provider_model_catalog_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProviderModelCatalogDto {

 List<ProviderModelDto> get data; List<ProviderModelDto> get models; String? get nextPageToken;
/// Create a copy of ProviderModelCatalogDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderModelCatalogDtoCopyWith<ProviderModelCatalogDto> get copyWith => _$ProviderModelCatalogDtoCopyWithImpl<ProviderModelCatalogDto>(this as ProviderModelCatalogDto, _$identity);

  /// Serializes this ProviderModelCatalogDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProviderModelCatalogDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderModelCatalogDto&&const DeepCollectionEquality().equals(other.data, _this.data)&&const DeepCollectionEquality().equals(other.models, _this.models)&&(identical(other.nextPageToken, _this.nextPageToken) || other.nextPageToken == _this.nextPageToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProviderModelCatalogDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data),const DeepCollectionEquality().hash(_this.models),_this.nextPageToken);
}

@override
String toString() {
  final _this = this as ProviderModelCatalogDto;
  return 'ProviderModelCatalogDto(data: ${_this.data}, models: ${_this.models}, nextPageToken: ${_this.nextPageToken})';
}


}

/// @nodoc
abstract mixin class $ProviderModelCatalogDtoCopyWith<$Res>  {
  factory $ProviderModelCatalogDtoCopyWith(ProviderModelCatalogDto value, $Res Function(ProviderModelCatalogDto) _then) = _$ProviderModelCatalogDtoCopyWithImpl;
@useResult
$Res call({
 List<ProviderModelDto> data, List<ProviderModelDto> models, String? nextPageToken
});




}
/// @nodoc
class _$ProviderModelCatalogDtoCopyWithImpl<$Res>
    implements $ProviderModelCatalogDtoCopyWith<$Res> {
  _$ProviderModelCatalogDtoCopyWithImpl(this._self, this._then);

  final ProviderModelCatalogDto _self;
  final $Res Function(ProviderModelCatalogDto) _then;

/// Create a copy of ProviderModelCatalogDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,Object? models = null,Object? nextPageToken = freezed,}) {
  return _then(ProviderModelCatalogDto(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<ProviderModelDto>,models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as List<ProviderModelDto>,nextPageToken: freezed == nextPageToken ? _self.nextPageToken : nextPageToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProviderModelCatalogDto].
extension ProviderModelCatalogDtoPatterns on ProviderModelCatalogDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderModelCatalogDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderModelCatalogDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderModelCatalogDto value)  $default,){
final _that = this;
switch (_that) {
case _ProviderModelCatalogDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderModelCatalogDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderModelCatalogDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ProviderModelDto> data,  List<ProviderModelDto> models,  String? nextPageToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderModelCatalogDto() when $default != null:
return $default(_that.data,_that.models,_that.nextPageToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ProviderModelDto> data,  List<ProviderModelDto> models,  String? nextPageToken)  $default,) {final _that = this;
switch (_that) {
case _ProviderModelCatalogDto():
return $default(_that.data,_that.models,_that.nextPageToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ProviderModelDto> data,  List<ProviderModelDto> models,  String? nextPageToken)?  $default,) {final _that = this;
switch (_that) {
case _ProviderModelCatalogDto() when $default != null:
return $default(_that.data,_that.models,_that.nextPageToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProviderModelCatalogDto implements ProviderModelCatalogDto {
  const _ProviderModelCatalogDto({ List<ProviderModelDto> data = const <ProviderModelDto>[],  List<ProviderModelDto> models = const <ProviderModelDto>[], this.nextPageToken}): _data = data,_models = models;
  factory _ProviderModelCatalogDto.fromJson(Map<String, dynamic> json) => _$ProviderModelCatalogDtoFromJson(json);

 final  List<ProviderModelDto> _data;
@override@JsonKey() List<ProviderModelDto> get data {
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_data);
}

 final  List<ProviderModelDto> _models;
@override@JsonKey() List<ProviderModelDto> get models {
  if (_models is EqualUnmodifiableListView) return _models;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_models);
}

@override final  String? nextPageToken;

/// Create a copy of ProviderModelCatalogDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderModelCatalogDtoCopyWith<_ProviderModelCatalogDto> get copyWith => __$ProviderModelCatalogDtoCopyWithImpl<_ProviderModelCatalogDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProviderModelCatalogDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderModelCatalogDto&&const DeepCollectionEquality().equals(other.data, _data)&&const DeepCollectionEquality().equals(other.models, _models)&&(identical(other.nextPageToken, nextPageToken) || other.nextPageToken == nextPageToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data),const DeepCollectionEquality().hash(_models),nextPageToken);
}

@override
String toString() {
    return 'ProviderModelCatalogDto(data: $data, models: $models, nextPageToken: $nextPageToken)';
}


}

/// @nodoc
abstract mixin class _$ProviderModelCatalogDtoCopyWith<$Res> implements $ProviderModelCatalogDtoCopyWith<$Res> {
  factory _$ProviderModelCatalogDtoCopyWith(_ProviderModelCatalogDto value, $Res Function(_ProviderModelCatalogDto) _then) = __$ProviderModelCatalogDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ProviderModelDto> data, List<ProviderModelDto> models, String? nextPageToken
});




}
/// @nodoc
class __$ProviderModelCatalogDtoCopyWithImpl<$Res>
    implements _$ProviderModelCatalogDtoCopyWith<$Res> {
  __$ProviderModelCatalogDtoCopyWithImpl(this._self, this._then);

  final _ProviderModelCatalogDto _self;
  final $Res Function(_ProviderModelCatalogDto) _then;

/// Create a copy of ProviderModelCatalogDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? models = null,Object? nextPageToken = freezed,}) {
  return _then(_ProviderModelCatalogDto(
data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<ProviderModelDto>,models: null == models ? _self._models : models // ignore: cast_nullable_to_non_nullable
as List<ProviderModelDto>,nextPageToken: freezed == nextPageToken ? _self.nextPageToken : nextPageToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ProviderModelDto {

 String? get id; String? get name; String? get type; String? get displayName;@JsonKey(name: 'display_name') String? get providerDisplayName;@JsonKey(name: 'supportedGenerationMethods') List<String> get supportedGenerationMethods;@JsonKey(name: 'output_modalities') List<String> get outputModalities; ProviderModelArchitectureDto? get architecture; ProviderModelModalitiesDto? get modalities;
/// Create a copy of ProviderModelDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderModelDtoCopyWith<ProviderModelDto> get copyWith => _$ProviderModelDtoCopyWithImpl<ProviderModelDto>(this as ProviderModelDto, _$identity);

  /// Serializes this ProviderModelDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProviderModelDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderModelDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.providerDisplayName, _this.providerDisplayName) || other.providerDisplayName == _this.providerDisplayName)&&const DeepCollectionEquality().equals(other.supportedGenerationMethods, _this.supportedGenerationMethods)&&const DeepCollectionEquality().equals(other.outputModalities, _this.outputModalities)&&(identical(other.architecture, _this.architecture) || other.architecture == _this.architecture)&&(identical(other.modalities, _this.modalities) || other.modalities == _this.modalities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProviderModelDto;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,_this.displayName,_this.providerDisplayName,const DeepCollectionEquality().hash(_this.supportedGenerationMethods),const DeepCollectionEquality().hash(_this.outputModalities),_this.architecture,_this.modalities);
}

@override
String toString() {
  final _this = this as ProviderModelDto;
  return 'ProviderModelDto(id: ${_this.id}, name: ${_this.name}, type: ${_this.type}, displayName: ${_this.displayName}, providerDisplayName: ${_this.providerDisplayName}, supportedGenerationMethods: ${_this.supportedGenerationMethods}, outputModalities: ${_this.outputModalities}, architecture: ${_this.architecture}, modalities: ${_this.modalities})';
}


}

/// @nodoc
abstract mixin class $ProviderModelDtoCopyWith<$Res>  {
  factory $ProviderModelDtoCopyWith(ProviderModelDto value, $Res Function(ProviderModelDto) _then) = _$ProviderModelDtoCopyWithImpl;
@useResult
$Res call({
 String? id, String? name, String? type, String? displayName,@JsonKey(name: 'display_name') String? providerDisplayName,@JsonKey(name: 'supportedGenerationMethods') List<String> supportedGenerationMethods,@JsonKey(name: 'output_modalities') List<String> outputModalities, ProviderModelArchitectureDto? architecture, ProviderModelModalitiesDto? modalities
});


$ProviderModelArchitectureDtoCopyWith<$Res>? get architecture;$ProviderModelModalitiesDtoCopyWith<$Res>? get modalities;

}
/// @nodoc
class _$ProviderModelDtoCopyWithImpl<$Res>
    implements $ProviderModelDtoCopyWith<$Res> {
  _$ProviderModelDtoCopyWithImpl(this._self, this._then);

  final ProviderModelDto _self;
  final $Res Function(ProviderModelDto) _then;

/// Create a copy of ProviderModelDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? type = freezed,Object? displayName = freezed,Object? providerDisplayName = freezed,Object? supportedGenerationMethods = null,Object? outputModalities = null,Object? architecture = freezed,Object? modalities = freezed,}) {
  return _then(ProviderModelDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,providerDisplayName: freezed == providerDisplayName ? _self.providerDisplayName : providerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,supportedGenerationMethods: null == supportedGenerationMethods ? _self.supportedGenerationMethods : supportedGenerationMethods // ignore: cast_nullable_to_non_nullable
as List<String>,outputModalities: null == outputModalities ? _self.outputModalities : outputModalities // ignore: cast_nullable_to_non_nullable
as List<String>,architecture: freezed == architecture ? _self.architecture : architecture // ignore: cast_nullable_to_non_nullable
as ProviderModelArchitectureDto?,modalities: freezed == modalities ? _self.modalities : modalities // ignore: cast_nullable_to_non_nullable
as ProviderModelModalitiesDto?,
  ));
}
/// Create a copy of ProviderModelDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProviderModelArchitectureDtoCopyWith<$Res>? get architecture {
    if (_self.architecture == null) {
    return null;
  }

  return $ProviderModelArchitectureDtoCopyWith<$Res>(_self.architecture!, (value) {
    return _then(_self.copyWith(architecture: value));
  });
}/// Create a copy of ProviderModelDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProviderModelModalitiesDtoCopyWith<$Res>? get modalities {
    if (_self.modalities == null) {
    return null;
  }

  return $ProviderModelModalitiesDtoCopyWith<$Res>(_self.modalities!, (value) {
    return _then(_self.copyWith(modalities: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProviderModelDto].
extension ProviderModelDtoPatterns on ProviderModelDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderModelDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderModelDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderModelDto value)  $default,){
final _that = this;
switch (_that) {
case _ProviderModelDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderModelDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderModelDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name,  String? type,  String? displayName, @JsonKey(name: 'display_name')  String? providerDisplayName, @JsonKey(name: 'supportedGenerationMethods')  List<String> supportedGenerationMethods, @JsonKey(name: 'output_modalities')  List<String> outputModalities,  ProviderModelArchitectureDto? architecture,  ProviderModelModalitiesDto? modalities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderModelDto() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.displayName,_that.providerDisplayName,_that.supportedGenerationMethods,_that.outputModalities,_that.architecture,_that.modalities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name,  String? type,  String? displayName, @JsonKey(name: 'display_name')  String? providerDisplayName, @JsonKey(name: 'supportedGenerationMethods')  List<String> supportedGenerationMethods, @JsonKey(name: 'output_modalities')  List<String> outputModalities,  ProviderModelArchitectureDto? architecture,  ProviderModelModalitiesDto? modalities)  $default,) {final _that = this;
switch (_that) {
case _ProviderModelDto():
return $default(_that.id,_that.name,_that.type,_that.displayName,_that.providerDisplayName,_that.supportedGenerationMethods,_that.outputModalities,_that.architecture,_that.modalities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name,  String? type,  String? displayName, @JsonKey(name: 'display_name')  String? providerDisplayName, @JsonKey(name: 'supportedGenerationMethods')  List<String> supportedGenerationMethods, @JsonKey(name: 'output_modalities')  List<String> outputModalities,  ProviderModelArchitectureDto? architecture,  ProviderModelModalitiesDto? modalities)?  $default,) {final _that = this;
switch (_that) {
case _ProviderModelDto() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.displayName,_that.providerDisplayName,_that.supportedGenerationMethods,_that.outputModalities,_that.architecture,_that.modalities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProviderModelDto implements ProviderModelDto {
  const _ProviderModelDto({this.id, this.name, this.type, this.displayName, @JsonKey(name: 'display_name') this.providerDisplayName, @JsonKey(name: 'supportedGenerationMethods')  List<String> supportedGenerationMethods = const <String>[], @JsonKey(name: 'output_modalities')  List<String> outputModalities = const <String>[], this.architecture, this.modalities}): _supportedGenerationMethods = supportedGenerationMethods,_outputModalities = outputModalities;
  factory _ProviderModelDto.fromJson(Map<String, dynamic> json) => _$ProviderModelDtoFromJson(json);

@override final  String? id;
@override final  String? name;
@override final  String? type;
@override final  String? displayName;
@override@JsonKey(name: 'display_name') final  String? providerDisplayName;
 final  List<String> _supportedGenerationMethods;
@override@JsonKey(name: 'supportedGenerationMethods') List<String> get supportedGenerationMethods {
  if (_supportedGenerationMethods is EqualUnmodifiableListView) return _supportedGenerationMethods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_supportedGenerationMethods);
}

 final  List<String> _outputModalities;
@override@JsonKey(name: 'output_modalities') List<String> get outputModalities {
  if (_outputModalities is EqualUnmodifiableListView) return _outputModalities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outputModalities);
}

@override final  ProviderModelArchitectureDto? architecture;
@override final  ProviderModelModalitiesDto? modalities;

/// Create a copy of ProviderModelDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderModelDtoCopyWith<_ProviderModelDto> get copyWith => __$ProviderModelDtoCopyWithImpl<_ProviderModelDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProviderModelDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderModelDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.providerDisplayName, providerDisplayName) || other.providerDisplayName == providerDisplayName)&&const DeepCollectionEquality().equals(other.supportedGenerationMethods, _supportedGenerationMethods)&&const DeepCollectionEquality().equals(other.outputModalities, _outputModalities)&&(identical(other.architecture, architecture) || other.architecture == architecture)&&(identical(other.modalities, modalities) || other.modalities == modalities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type,displayName,providerDisplayName,const DeepCollectionEquality().hash(_supportedGenerationMethods),const DeepCollectionEquality().hash(_outputModalities),architecture,modalities);
}

@override
String toString() {
    return 'ProviderModelDto(id: $id, name: $name, type: $type, displayName: $displayName, providerDisplayName: $providerDisplayName, supportedGenerationMethods: $supportedGenerationMethods, outputModalities: $outputModalities, architecture: $architecture, modalities: $modalities)';
}


}

/// @nodoc
abstract mixin class _$ProviderModelDtoCopyWith<$Res> implements $ProviderModelDtoCopyWith<$Res> {
  factory _$ProviderModelDtoCopyWith(_ProviderModelDto value, $Res Function(_ProviderModelDto) _then) = __$ProviderModelDtoCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name, String? type, String? displayName,@JsonKey(name: 'display_name') String? providerDisplayName,@JsonKey(name: 'supportedGenerationMethods') List<String> supportedGenerationMethods,@JsonKey(name: 'output_modalities') List<String> outputModalities, ProviderModelArchitectureDto? architecture, ProviderModelModalitiesDto? modalities
});


@override $ProviderModelArchitectureDtoCopyWith<$Res>? get architecture;@override $ProviderModelModalitiesDtoCopyWith<$Res>? get modalities;

}
/// @nodoc
class __$ProviderModelDtoCopyWithImpl<$Res>
    implements _$ProviderModelDtoCopyWith<$Res> {
  __$ProviderModelDtoCopyWithImpl(this._self, this._then);

  final _ProviderModelDto _self;
  final $Res Function(_ProviderModelDto) _then;

/// Create a copy of ProviderModelDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? type = freezed,Object? displayName = freezed,Object? providerDisplayName = freezed,Object? supportedGenerationMethods = null,Object? outputModalities = null,Object? architecture = freezed,Object? modalities = freezed,}) {
  return _then(_ProviderModelDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,providerDisplayName: freezed == providerDisplayName ? _self.providerDisplayName : providerDisplayName // ignore: cast_nullable_to_non_nullable
as String?,supportedGenerationMethods: null == supportedGenerationMethods ? _self._supportedGenerationMethods : supportedGenerationMethods // ignore: cast_nullable_to_non_nullable
as List<String>,outputModalities: null == outputModalities ? _self._outputModalities : outputModalities // ignore: cast_nullable_to_non_nullable
as List<String>,architecture: freezed == architecture ? _self.architecture : architecture // ignore: cast_nullable_to_non_nullable
as ProviderModelArchitectureDto?,modalities: freezed == modalities ? _self.modalities : modalities // ignore: cast_nullable_to_non_nullable
as ProviderModelModalitiesDto?,
  ));
}

/// Create a copy of ProviderModelDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProviderModelArchitectureDtoCopyWith<$Res>? get architecture {
    if (_self.architecture == null) {
    return null;
  }

  return $ProviderModelArchitectureDtoCopyWith<$Res>(_self.architecture!, (value) {
    return _then(_self.copyWith(architecture: value));
  });
}/// Create a copy of ProviderModelDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProviderModelModalitiesDtoCopyWith<$Res>? get modalities {
    if (_self.modalities == null) {
    return null;
  }

  return $ProviderModelModalitiesDtoCopyWith<$Res>(_self.modalities!, (value) {
    return _then(_self.copyWith(modalities: value));
  });
}
}


/// @nodoc
mixin _$ProviderModelModalitiesDto {

 List<String> get input; List<String> get output;
/// Create a copy of ProviderModelModalitiesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderModelModalitiesDtoCopyWith<ProviderModelModalitiesDto> get copyWith => _$ProviderModelModalitiesDtoCopyWithImpl<ProviderModelModalitiesDto>(this as ProviderModelModalitiesDto, _$identity);

  /// Serializes this ProviderModelModalitiesDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProviderModelModalitiesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderModelModalitiesDto&&const DeepCollectionEquality().equals(other.input, _this.input)&&const DeepCollectionEquality().equals(other.output, _this.output));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProviderModelModalitiesDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.input),const DeepCollectionEquality().hash(_this.output));
}

@override
String toString() {
  final _this = this as ProviderModelModalitiesDto;
  return 'ProviderModelModalitiesDto(input: ${_this.input}, output: ${_this.output})';
}


}

/// @nodoc
abstract mixin class $ProviderModelModalitiesDtoCopyWith<$Res>  {
  factory $ProviderModelModalitiesDtoCopyWith(ProviderModelModalitiesDto value, $Res Function(ProviderModelModalitiesDto) _then) = _$ProviderModelModalitiesDtoCopyWithImpl;
@useResult
$Res call({
 List<String> input, List<String> output
});




}
/// @nodoc
class _$ProviderModelModalitiesDtoCopyWithImpl<$Res>
    implements $ProviderModelModalitiesDtoCopyWith<$Res> {
  _$ProviderModelModalitiesDtoCopyWithImpl(this._self, this._then);

  final ProviderModelModalitiesDto _self;
  final $Res Function(ProviderModelModalitiesDto) _then;

/// Create a copy of ProviderModelModalitiesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? input = null,Object? output = null,}) {
  return _then(ProviderModelModalitiesDto(
input: null == input ? _self.input : input // ignore: cast_nullable_to_non_nullable
as List<String>,output: null == output ? _self.output : output // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ProviderModelModalitiesDto].
extension ProviderModelModalitiesDtoPatterns on ProviderModelModalitiesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderModelModalitiesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderModelModalitiesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderModelModalitiesDto value)  $default,){
final _that = this;
switch (_that) {
case _ProviderModelModalitiesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderModelModalitiesDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderModelModalitiesDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> input,  List<String> output)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderModelModalitiesDto() when $default != null:
return $default(_that.input,_that.output);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> input,  List<String> output)  $default,) {final _that = this;
switch (_that) {
case _ProviderModelModalitiesDto():
return $default(_that.input,_that.output);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> input,  List<String> output)?  $default,) {final _that = this;
switch (_that) {
case _ProviderModelModalitiesDto() when $default != null:
return $default(_that.input,_that.output);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProviderModelModalitiesDto implements ProviderModelModalitiesDto {
  const _ProviderModelModalitiesDto({ List<String> input = const <String>[],  List<String> output = const <String>[]}): _input = input,_output = output;
  factory _ProviderModelModalitiesDto.fromJson(Map<String, dynamic> json) => _$ProviderModelModalitiesDtoFromJson(json);

 final  List<String> _input;
@override@JsonKey() List<String> get input {
  if (_input is EqualUnmodifiableListView) return _input;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_input);
}

 final  List<String> _output;
@override@JsonKey() List<String> get output {
  if (_output is EqualUnmodifiableListView) return _output;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_output);
}


/// Create a copy of ProviderModelModalitiesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderModelModalitiesDtoCopyWith<_ProviderModelModalitiesDto> get copyWith => __$ProviderModelModalitiesDtoCopyWithImpl<_ProviderModelModalitiesDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProviderModelModalitiesDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderModelModalitiesDto&&const DeepCollectionEquality().equals(other.input, _input)&&const DeepCollectionEquality().equals(other.output, _output));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_input),const DeepCollectionEquality().hash(_output));
}

@override
String toString() {
    return 'ProviderModelModalitiesDto(input: $input, output: $output)';
}


}

/// @nodoc
abstract mixin class _$ProviderModelModalitiesDtoCopyWith<$Res> implements $ProviderModelModalitiesDtoCopyWith<$Res> {
  factory _$ProviderModelModalitiesDtoCopyWith(_ProviderModelModalitiesDto value, $Res Function(_ProviderModelModalitiesDto) _then) = __$ProviderModelModalitiesDtoCopyWithImpl;
@override @useResult
$Res call({
 List<String> input, List<String> output
});




}
/// @nodoc
class __$ProviderModelModalitiesDtoCopyWithImpl<$Res>
    implements _$ProviderModelModalitiesDtoCopyWith<$Res> {
  __$ProviderModelModalitiesDtoCopyWithImpl(this._self, this._then);

  final _ProviderModelModalitiesDto _self;
  final $Res Function(_ProviderModelModalitiesDto) _then;

/// Create a copy of ProviderModelModalitiesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? input = null,Object? output = null,}) {
  return _then(_ProviderModelModalitiesDto(
input: null == input ? _self._input : input // ignore: cast_nullable_to_non_nullable
as List<String>,output: null == output ? _self._output : output // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$ProviderModelArchitectureDto {

@JsonKey(name: 'input_modalities') List<String> get inputModalities;@JsonKey(name: 'output_modalities') List<String> get outputModalities;
/// Create a copy of ProviderModelArchitectureDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProviderModelArchitectureDtoCopyWith<ProviderModelArchitectureDto> get copyWith => _$ProviderModelArchitectureDtoCopyWithImpl<ProviderModelArchitectureDto>(this as ProviderModelArchitectureDto, _$identity);

  /// Serializes this ProviderModelArchitectureDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProviderModelArchitectureDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProviderModelArchitectureDto&&const DeepCollectionEquality().equals(other.inputModalities, _this.inputModalities)&&const DeepCollectionEquality().equals(other.outputModalities, _this.outputModalities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProviderModelArchitectureDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.inputModalities),const DeepCollectionEquality().hash(_this.outputModalities));
}

@override
String toString() {
  final _this = this as ProviderModelArchitectureDto;
  return 'ProviderModelArchitectureDto(inputModalities: ${_this.inputModalities}, outputModalities: ${_this.outputModalities})';
}


}

/// @nodoc
abstract mixin class $ProviderModelArchitectureDtoCopyWith<$Res>  {
  factory $ProviderModelArchitectureDtoCopyWith(ProviderModelArchitectureDto value, $Res Function(ProviderModelArchitectureDto) _then) = _$ProviderModelArchitectureDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'input_modalities') List<String> inputModalities,@JsonKey(name: 'output_modalities') List<String> outputModalities
});




}
/// @nodoc
class _$ProviderModelArchitectureDtoCopyWithImpl<$Res>
    implements $ProviderModelArchitectureDtoCopyWith<$Res> {
  _$ProviderModelArchitectureDtoCopyWithImpl(this._self, this._then);

  final ProviderModelArchitectureDto _self;
  final $Res Function(ProviderModelArchitectureDto) _then;

/// Create a copy of ProviderModelArchitectureDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inputModalities = null,Object? outputModalities = null,}) {
  return _then(ProviderModelArchitectureDto(
inputModalities: null == inputModalities ? _self.inputModalities : inputModalities // ignore: cast_nullable_to_non_nullable
as List<String>,outputModalities: null == outputModalities ? _self.outputModalities : outputModalities // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ProviderModelArchitectureDto].
extension ProviderModelArchitectureDtoPatterns on ProviderModelArchitectureDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProviderModelArchitectureDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProviderModelArchitectureDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProviderModelArchitectureDto value)  $default,){
final _that = this;
switch (_that) {
case _ProviderModelArchitectureDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProviderModelArchitectureDto value)?  $default,){
final _that = this;
switch (_that) {
case _ProviderModelArchitectureDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'input_modalities')  List<String> inputModalities, @JsonKey(name: 'output_modalities')  List<String> outputModalities)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProviderModelArchitectureDto() when $default != null:
return $default(_that.inputModalities,_that.outputModalities);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'input_modalities')  List<String> inputModalities, @JsonKey(name: 'output_modalities')  List<String> outputModalities)  $default,) {final _that = this;
switch (_that) {
case _ProviderModelArchitectureDto():
return $default(_that.inputModalities,_that.outputModalities);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'input_modalities')  List<String> inputModalities, @JsonKey(name: 'output_modalities')  List<String> outputModalities)?  $default,) {final _that = this;
switch (_that) {
case _ProviderModelArchitectureDto() when $default != null:
return $default(_that.inputModalities,_that.outputModalities);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProviderModelArchitectureDto implements ProviderModelArchitectureDto {
  const _ProviderModelArchitectureDto({@JsonKey(name: 'input_modalities')  List<String> inputModalities = const <String>[], @JsonKey(name: 'output_modalities')  List<String> outputModalities = const <String>[]}): _inputModalities = inputModalities,_outputModalities = outputModalities;
  factory _ProviderModelArchitectureDto.fromJson(Map<String, dynamic> json) => _$ProviderModelArchitectureDtoFromJson(json);

 final  List<String> _inputModalities;
@override@JsonKey(name: 'input_modalities') List<String> get inputModalities {
  if (_inputModalities is EqualUnmodifiableListView) return _inputModalities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_inputModalities);
}

 final  List<String> _outputModalities;
@override@JsonKey(name: 'output_modalities') List<String> get outputModalities {
  if (_outputModalities is EqualUnmodifiableListView) return _outputModalities;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outputModalities);
}


/// Create a copy of ProviderModelArchitectureDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProviderModelArchitectureDtoCopyWith<_ProviderModelArchitectureDto> get copyWith => __$ProviderModelArchitectureDtoCopyWithImpl<_ProviderModelArchitectureDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProviderModelArchitectureDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProviderModelArchitectureDto&&const DeepCollectionEquality().equals(other.inputModalities, _inputModalities)&&const DeepCollectionEquality().equals(other.outputModalities, _outputModalities));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_inputModalities),const DeepCollectionEquality().hash(_outputModalities));
}

@override
String toString() {
    return 'ProviderModelArchitectureDto(inputModalities: $inputModalities, outputModalities: $outputModalities)';
}


}

/// @nodoc
abstract mixin class _$ProviderModelArchitectureDtoCopyWith<$Res> implements $ProviderModelArchitectureDtoCopyWith<$Res> {
  factory _$ProviderModelArchitectureDtoCopyWith(_ProviderModelArchitectureDto value, $Res Function(_ProviderModelArchitectureDto) _then) = __$ProviderModelArchitectureDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'input_modalities') List<String> inputModalities,@JsonKey(name: 'output_modalities') List<String> outputModalities
});




}
/// @nodoc
class __$ProviderModelArchitectureDtoCopyWithImpl<$Res>
    implements _$ProviderModelArchitectureDtoCopyWith<$Res> {
  __$ProviderModelArchitectureDtoCopyWithImpl(this._self, this._then);

  final _ProviderModelArchitectureDto _self;
  final $Res Function(_ProviderModelArchitectureDto) _then;

/// Create a copy of ProviderModelArchitectureDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inputModalities = null,Object? outputModalities = null,}) {
  return _then(_ProviderModelArchitectureDto(
inputModalities: null == inputModalities ? _self._inputModalities : inputModalities // ignore: cast_nullable_to_non_nullable
as List<String>,outputModalities: null == outputModalities ? _self._outputModalities : outputModalities // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
