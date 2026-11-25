// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_costume_catalog_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AiCostumeCatalogManifestDto {

 int get total; List<AiCostumeCatalogItemDto> get items;
/// Create a copy of AiCostumeCatalogManifestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiCostumeCatalogManifestDtoCopyWith<AiCostumeCatalogManifestDto> get copyWith => _$AiCostumeCatalogManifestDtoCopyWithImpl<AiCostumeCatalogManifestDto>(this as AiCostumeCatalogManifestDto, _$identity);

  /// Serializes this AiCostumeCatalogManifestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiCostumeCatalogManifestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiCostumeCatalogManifestDto&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiCostumeCatalogManifestDto;
  return Object.hash(runtimeType,_this.total,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as AiCostumeCatalogManifestDto;
  return 'AiCostumeCatalogManifestDto(total: ${_this.total}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $AiCostumeCatalogManifestDtoCopyWith<$Res>  {
  factory $AiCostumeCatalogManifestDtoCopyWith(AiCostumeCatalogManifestDto value, $Res Function(AiCostumeCatalogManifestDto) _then) = _$AiCostumeCatalogManifestDtoCopyWithImpl;
@useResult
$Res call({
 int total, List<AiCostumeCatalogItemDto> items
});




}
/// @nodoc
class _$AiCostumeCatalogManifestDtoCopyWithImpl<$Res>
    implements $AiCostumeCatalogManifestDtoCopyWith<$Res> {
  _$AiCostumeCatalogManifestDtoCopyWithImpl(this._self, this._then);

  final AiCostumeCatalogManifestDto _self;
  final $Res Function(AiCostumeCatalogManifestDto) _then;

/// Create a copy of AiCostumeCatalogManifestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? items = null,}) {
  return _then(AiCostumeCatalogManifestDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<AiCostumeCatalogItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [AiCostumeCatalogManifestDto].
extension AiCostumeCatalogManifestDtoPatterns on AiCostumeCatalogManifestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiCostumeCatalogManifestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiCostumeCatalogManifestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiCostumeCatalogManifestDto value)  $default,){
final _that = this;
switch (_that) {
case _AiCostumeCatalogManifestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiCostumeCatalogManifestDto value)?  $default,){
final _that = this;
switch (_that) {
case _AiCostumeCatalogManifestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  List<AiCostumeCatalogItemDto> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiCostumeCatalogManifestDto() when $default != null:
return $default(_that.total,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  List<AiCostumeCatalogItemDto> items)  $default,) {final _that = this;
switch (_that) {
case _AiCostumeCatalogManifestDto():
return $default(_that.total,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  List<AiCostumeCatalogItemDto> items)?  $default,) {final _that = this;
switch (_that) {
case _AiCostumeCatalogManifestDto() when $default != null:
return $default(_that.total,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiCostumeCatalogManifestDto implements AiCostumeCatalogManifestDto {
  const _AiCostumeCatalogManifestDto({this.total = 0,  List<AiCostumeCatalogItemDto> items = const <AiCostumeCatalogItemDto>[]}): _items = items;
  factory _AiCostumeCatalogManifestDto.fromJson(Map<String, dynamic> json) => _$AiCostumeCatalogManifestDtoFromJson(json);

@override@JsonKey() final  int total;
 final  List<AiCostumeCatalogItemDto> _items;
@override@JsonKey() List<AiCostumeCatalogItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of AiCostumeCatalogManifestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiCostumeCatalogManifestDtoCopyWith<_AiCostumeCatalogManifestDto> get copyWith => __$AiCostumeCatalogManifestDtoCopyWithImpl<_AiCostumeCatalogManifestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiCostumeCatalogManifestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiCostumeCatalogManifestDto&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,total,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'AiCostumeCatalogManifestDto(total: $total, items: $items)';
}


}

/// @nodoc
abstract mixin class _$AiCostumeCatalogManifestDtoCopyWith<$Res> implements $AiCostumeCatalogManifestDtoCopyWith<$Res> {
  factory _$AiCostumeCatalogManifestDtoCopyWith(_AiCostumeCatalogManifestDto value, $Res Function(_AiCostumeCatalogManifestDto) _then) = __$AiCostumeCatalogManifestDtoCopyWithImpl;
@override @useResult
$Res call({
 int total, List<AiCostumeCatalogItemDto> items
});




}
/// @nodoc
class __$AiCostumeCatalogManifestDtoCopyWithImpl<$Res>
    implements _$AiCostumeCatalogManifestDtoCopyWith<$Res> {
  __$AiCostumeCatalogManifestDtoCopyWithImpl(this._self, this._then);

  final _AiCostumeCatalogManifestDto _self;
  final $Res Function(_AiCostumeCatalogManifestDto) _then;

/// Create a copy of AiCostumeCatalogManifestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? items = null,}) {
  return _then(_AiCostumeCatalogManifestDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<AiCostumeCatalogItemDto>,
  ));
}


}


/// @nodoc
mixin _$AiCostumeKeywordLocalesDto {

@JsonKey(name: 'en') List<String> get english;
/// Create a copy of AiCostumeKeywordLocalesDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiCostumeKeywordLocalesDtoCopyWith<AiCostumeKeywordLocalesDto> get copyWith => _$AiCostumeKeywordLocalesDtoCopyWithImpl<AiCostumeKeywordLocalesDto>(this as AiCostumeKeywordLocalesDto, _$identity);

  /// Serializes this AiCostumeKeywordLocalesDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiCostumeKeywordLocalesDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiCostumeKeywordLocalesDto&&const DeepCollectionEquality().equals(other.english, _this.english));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiCostumeKeywordLocalesDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.english));
}

@override
String toString() {
  final _this = this as AiCostumeKeywordLocalesDto;
  return 'AiCostumeKeywordLocalesDto(english: ${_this.english})';
}


}

/// @nodoc
abstract mixin class $AiCostumeKeywordLocalesDtoCopyWith<$Res>  {
  factory $AiCostumeKeywordLocalesDtoCopyWith(AiCostumeKeywordLocalesDto value, $Res Function(AiCostumeKeywordLocalesDto) _then) = _$AiCostumeKeywordLocalesDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'en') List<String> english
});




}
/// @nodoc
class _$AiCostumeKeywordLocalesDtoCopyWithImpl<$Res>
    implements $AiCostumeKeywordLocalesDtoCopyWith<$Res> {
  _$AiCostumeKeywordLocalesDtoCopyWithImpl(this._self, this._then);

  final AiCostumeKeywordLocalesDto _self;
  final $Res Function(AiCostumeKeywordLocalesDto) _then;

/// Create a copy of AiCostumeKeywordLocalesDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? english = null,}) {
  return _then(AiCostumeKeywordLocalesDto(
english: null == english ? _self.english : english // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AiCostumeKeywordLocalesDto].
extension AiCostumeKeywordLocalesDtoPatterns on AiCostumeKeywordLocalesDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiCostumeKeywordLocalesDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiCostumeKeywordLocalesDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiCostumeKeywordLocalesDto value)  $default,){
final _that = this;
switch (_that) {
case _AiCostumeKeywordLocalesDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiCostumeKeywordLocalesDto value)?  $default,){
final _that = this;
switch (_that) {
case _AiCostumeKeywordLocalesDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'en')  List<String> english)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiCostumeKeywordLocalesDto() when $default != null:
return $default(_that.english);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'en')  List<String> english)  $default,) {final _that = this;
switch (_that) {
case _AiCostumeKeywordLocalesDto():
return $default(_that.english);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'en')  List<String> english)?  $default,) {final _that = this;
switch (_that) {
case _AiCostumeKeywordLocalesDto() when $default != null:
return $default(_that.english);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiCostumeKeywordLocalesDto implements AiCostumeKeywordLocalesDto {
  const _AiCostumeKeywordLocalesDto({@JsonKey(name: 'en')  List<String> english = const <String>[]}): _english = english;
  factory _AiCostumeKeywordLocalesDto.fromJson(Map<String, dynamic> json) => _$AiCostumeKeywordLocalesDtoFromJson(json);

 final  List<String> _english;
@override@JsonKey(name: 'en') List<String> get english {
  if (_english is EqualUnmodifiableListView) return _english;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_english);
}


/// Create a copy of AiCostumeKeywordLocalesDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiCostumeKeywordLocalesDtoCopyWith<_AiCostumeKeywordLocalesDto> get copyWith => __$AiCostumeKeywordLocalesDtoCopyWithImpl<_AiCostumeKeywordLocalesDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiCostumeKeywordLocalesDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiCostumeKeywordLocalesDto&&const DeepCollectionEquality().equals(other.english, _english));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_english));
}

@override
String toString() {
    return 'AiCostumeKeywordLocalesDto(english: $english)';
}


}

/// @nodoc
abstract mixin class _$AiCostumeKeywordLocalesDtoCopyWith<$Res> implements $AiCostumeKeywordLocalesDtoCopyWith<$Res> {
  factory _$AiCostumeKeywordLocalesDtoCopyWith(_AiCostumeKeywordLocalesDto value, $Res Function(_AiCostumeKeywordLocalesDto) _then) = __$AiCostumeKeywordLocalesDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'en') List<String> english
});




}
/// @nodoc
class __$AiCostumeKeywordLocalesDtoCopyWithImpl<$Res>
    implements _$AiCostumeKeywordLocalesDtoCopyWith<$Res> {
  __$AiCostumeKeywordLocalesDtoCopyWithImpl(this._self, this._then);

  final _AiCostumeKeywordLocalesDto _self;
  final $Res Function(_AiCostumeKeywordLocalesDto) _then;

/// Create a copy of AiCostumeKeywordLocalesDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? english = null,}) {
  return _then(_AiCostumeKeywordLocalesDto(
english: null == english ? _self._english : english // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$AiCostumeCatalogItemDto {

@JsonKey(name: 'id', fromJson: _nullableString) String? get id;@JsonKey(name: 'gender', fromJson: _nullableString) String? get gender;@JsonKey(name: 'cat', fromJson: _nullableString) String? get category;@JsonKey(name: 'kw', fromJson: _nullableString) String? get keywords;@JsonKey(name: 'thumb', fromJson: _nullableString) String? get thumbnail;@JsonKey(name: 'orig', fromJson: _nullableString) String? get original;@JsonKey(name: 'kwLocales') AiCostumeKeywordLocalesDto? get keywordLocales;
/// Create a copy of AiCostumeCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiCostumeCatalogItemDtoCopyWith<AiCostumeCatalogItemDto> get copyWith => _$AiCostumeCatalogItemDtoCopyWithImpl<AiCostumeCatalogItemDto>(this as AiCostumeCatalogItemDto, _$identity);

  /// Serializes this AiCostumeCatalogItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiCostumeCatalogItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiCostumeCatalogItemDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.keywords, _this.keywords) || other.keywords == _this.keywords)&&(identical(other.thumbnail, _this.thumbnail) || other.thumbnail == _this.thumbnail)&&(identical(other.original, _this.original) || other.original == _this.original)&&(identical(other.keywordLocales, _this.keywordLocales) || other.keywordLocales == _this.keywordLocales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiCostumeCatalogItemDto;
  return Object.hash(runtimeType,_this.id,_this.gender,_this.category,_this.keywords,_this.thumbnail,_this.original,_this.keywordLocales);
}

@override
String toString() {
  final _this = this as AiCostumeCatalogItemDto;
  return 'AiCostumeCatalogItemDto(id: ${_this.id}, gender: ${_this.gender}, category: ${_this.category}, keywords: ${_this.keywords}, thumbnail: ${_this.thumbnail}, original: ${_this.original}, keywordLocales: ${_this.keywordLocales})';
}


}

/// @nodoc
abstract mixin class $AiCostumeCatalogItemDtoCopyWith<$Res>  {
  factory $AiCostumeCatalogItemDtoCopyWith(AiCostumeCatalogItemDto value, $Res Function(AiCostumeCatalogItemDto) _then) = _$AiCostumeCatalogItemDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id', fromJson: _nullableString) String? id,@JsonKey(name: 'gender', fromJson: _nullableString) String? gender,@JsonKey(name: 'cat', fromJson: _nullableString) String? category,@JsonKey(name: 'kw', fromJson: _nullableString) String? keywords,@JsonKey(name: 'thumb', fromJson: _nullableString) String? thumbnail,@JsonKey(name: 'orig', fromJson: _nullableString) String? original,@JsonKey(name: 'kwLocales') AiCostumeKeywordLocalesDto? keywordLocales
});


$AiCostumeKeywordLocalesDtoCopyWith<$Res>? get keywordLocales;

}
/// @nodoc
class _$AiCostumeCatalogItemDtoCopyWithImpl<$Res>
    implements $AiCostumeCatalogItemDtoCopyWith<$Res> {
  _$AiCostumeCatalogItemDtoCopyWithImpl(this._self, this._then);

  final AiCostumeCatalogItemDto _self;
  final $Res Function(AiCostumeCatalogItemDto) _then;

/// Create a copy of AiCostumeCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? gender = freezed,Object? category = freezed,Object? keywords = freezed,Object? thumbnail = freezed,Object? original = freezed,Object? keywordLocales = freezed,}) {
  return _then(AiCostumeCatalogItemDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,keywords: freezed == keywords ? _self.keywords : keywords // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as String?,keywordLocales: freezed == keywordLocales ? _self.keywordLocales : keywordLocales // ignore: cast_nullable_to_non_nullable
as AiCostumeKeywordLocalesDto?,
  ));
}
/// Create a copy of AiCostumeCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiCostumeKeywordLocalesDtoCopyWith<$Res>? get keywordLocales {
    if (_self.keywordLocales == null) {
    return null;
  }

  return $AiCostumeKeywordLocalesDtoCopyWith<$Res>(_self.keywordLocales!, (value) {
    return _then(_self.copyWith(keywordLocales: value));
  });
}
}


/// Adds pattern-matching-related methods to [AiCostumeCatalogItemDto].
extension AiCostumeCatalogItemDtoPatterns on AiCostumeCatalogItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiCostumeCatalogItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiCostumeCatalogItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiCostumeCatalogItemDto value)  $default,){
final _that = this;
switch (_that) {
case _AiCostumeCatalogItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiCostumeCatalogItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _AiCostumeCatalogItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id', fromJson: _nullableString)  String? id, @JsonKey(name: 'gender', fromJson: _nullableString)  String? gender, @JsonKey(name: 'cat', fromJson: _nullableString)  String? category, @JsonKey(name: 'kw', fromJson: _nullableString)  String? keywords, @JsonKey(name: 'thumb', fromJson: _nullableString)  String? thumbnail, @JsonKey(name: 'orig', fromJson: _nullableString)  String? original, @JsonKey(name: 'kwLocales')  AiCostumeKeywordLocalesDto? keywordLocales)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiCostumeCatalogItemDto() when $default != null:
return $default(_that.id,_that.gender,_that.category,_that.keywords,_that.thumbnail,_that.original,_that.keywordLocales);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id', fromJson: _nullableString)  String? id, @JsonKey(name: 'gender', fromJson: _nullableString)  String? gender, @JsonKey(name: 'cat', fromJson: _nullableString)  String? category, @JsonKey(name: 'kw', fromJson: _nullableString)  String? keywords, @JsonKey(name: 'thumb', fromJson: _nullableString)  String? thumbnail, @JsonKey(name: 'orig', fromJson: _nullableString)  String? original, @JsonKey(name: 'kwLocales')  AiCostumeKeywordLocalesDto? keywordLocales)  $default,) {final _that = this;
switch (_that) {
case _AiCostumeCatalogItemDto():
return $default(_that.id,_that.gender,_that.category,_that.keywords,_that.thumbnail,_that.original,_that.keywordLocales);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id', fromJson: _nullableString)  String? id, @JsonKey(name: 'gender', fromJson: _nullableString)  String? gender, @JsonKey(name: 'cat', fromJson: _nullableString)  String? category, @JsonKey(name: 'kw', fromJson: _nullableString)  String? keywords, @JsonKey(name: 'thumb', fromJson: _nullableString)  String? thumbnail, @JsonKey(name: 'orig', fromJson: _nullableString)  String? original, @JsonKey(name: 'kwLocales')  AiCostumeKeywordLocalesDto? keywordLocales)?  $default,) {final _that = this;
switch (_that) {
case _AiCostumeCatalogItemDto() when $default != null:
return $default(_that.id,_that.gender,_that.category,_that.keywords,_that.thumbnail,_that.original,_that.keywordLocales);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiCostumeCatalogItemDto implements AiCostumeCatalogItemDto {
  const _AiCostumeCatalogItemDto({@JsonKey(name: 'id', fromJson: _nullableString) this.id, @JsonKey(name: 'gender', fromJson: _nullableString) this.gender, @JsonKey(name: 'cat', fromJson: _nullableString) this.category, @JsonKey(name: 'kw', fromJson: _nullableString) this.keywords, @JsonKey(name: 'thumb', fromJson: _nullableString) this.thumbnail, @JsonKey(name: 'orig', fromJson: _nullableString) this.original, @JsonKey(name: 'kwLocales') this.keywordLocales});
  factory _AiCostumeCatalogItemDto.fromJson(Map<String, dynamic> json) => _$AiCostumeCatalogItemDtoFromJson(json);

@override@JsonKey(name: 'id', fromJson: _nullableString) final  String? id;
@override@JsonKey(name: 'gender', fromJson: _nullableString) final  String? gender;
@override@JsonKey(name: 'cat', fromJson: _nullableString) final  String? category;
@override@JsonKey(name: 'kw', fromJson: _nullableString) final  String? keywords;
@override@JsonKey(name: 'thumb', fromJson: _nullableString) final  String? thumbnail;
@override@JsonKey(name: 'orig', fromJson: _nullableString) final  String? original;
@override@JsonKey(name: 'kwLocales') final  AiCostumeKeywordLocalesDto? keywordLocales;

/// Create a copy of AiCostumeCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiCostumeCatalogItemDtoCopyWith<_AiCostumeCatalogItemDto> get copyWith => __$AiCostumeCatalogItemDtoCopyWithImpl<_AiCostumeCatalogItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiCostumeCatalogItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiCostumeCatalogItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.category, category) || other.category == category)&&(identical(other.keywords, keywords) || other.keywords == keywords)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.original, original) || other.original == original)&&(identical(other.keywordLocales, keywordLocales) || other.keywordLocales == keywordLocales));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,gender,category,keywords,thumbnail,original,keywordLocales);
}

@override
String toString() {
    return 'AiCostumeCatalogItemDto(id: $id, gender: $gender, category: $category, keywords: $keywords, thumbnail: $thumbnail, original: $original, keywordLocales: $keywordLocales)';
}


}

/// @nodoc
abstract mixin class _$AiCostumeCatalogItemDtoCopyWith<$Res> implements $AiCostumeCatalogItemDtoCopyWith<$Res> {
  factory _$AiCostumeCatalogItemDtoCopyWith(_AiCostumeCatalogItemDto value, $Res Function(_AiCostumeCatalogItemDto) _then) = __$AiCostumeCatalogItemDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id', fromJson: _nullableString) String? id,@JsonKey(name: 'gender', fromJson: _nullableString) String? gender,@JsonKey(name: 'cat', fromJson: _nullableString) String? category,@JsonKey(name: 'kw', fromJson: _nullableString) String? keywords,@JsonKey(name: 'thumb', fromJson: _nullableString) String? thumbnail,@JsonKey(name: 'orig', fromJson: _nullableString) String? original,@JsonKey(name: 'kwLocales') AiCostumeKeywordLocalesDto? keywordLocales
});


@override $AiCostumeKeywordLocalesDtoCopyWith<$Res>? get keywordLocales;

}
/// @nodoc
class __$AiCostumeCatalogItemDtoCopyWithImpl<$Res>
    implements _$AiCostumeCatalogItemDtoCopyWith<$Res> {
  __$AiCostumeCatalogItemDtoCopyWithImpl(this._self, this._then);

  final _AiCostumeCatalogItemDto _self;
  final $Res Function(_AiCostumeCatalogItemDto) _then;

/// Create a copy of AiCostumeCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? gender = freezed,Object? category = freezed,Object? keywords = freezed,Object? thumbnail = freezed,Object? original = freezed,Object? keywordLocales = freezed,}) {
  return _then(_AiCostumeCatalogItemDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,keywords: freezed == keywords ? _self.keywords : keywords // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,original: freezed == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as String?,keywordLocales: freezed == keywordLocales ? _self.keywordLocales : keywordLocales // ignore: cast_nullable_to_non_nullable
as AiCostumeKeywordLocalesDto?,
  ));
}

/// Create a copy of AiCostumeCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AiCostumeKeywordLocalesDtoCopyWith<$Res>? get keywordLocales {
    if (_self.keywordLocales == null) {
    return null;
  }

  return $AiCostumeKeywordLocalesDtoCopyWith<$Res>(_self.keywordLocales!, (value) {
    return _then(_self.copyWith(keywordLocales: value));
  });
}
}


/// @nodoc
mixin _$AiCostumePlanManifestDto {

 int get total; List<AiCostumePlanItemDto> get items;
/// Create a copy of AiCostumePlanManifestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiCostumePlanManifestDtoCopyWith<AiCostumePlanManifestDto> get copyWith => _$AiCostumePlanManifestDtoCopyWithImpl<AiCostumePlanManifestDto>(this as AiCostumePlanManifestDto, _$identity);

  /// Serializes this AiCostumePlanManifestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiCostumePlanManifestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiCostumePlanManifestDto&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiCostumePlanManifestDto;
  return Object.hash(runtimeType,_this.total,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as AiCostumePlanManifestDto;
  return 'AiCostumePlanManifestDto(total: ${_this.total}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $AiCostumePlanManifestDtoCopyWith<$Res>  {
  factory $AiCostumePlanManifestDtoCopyWith(AiCostumePlanManifestDto value, $Res Function(AiCostumePlanManifestDto) _then) = _$AiCostumePlanManifestDtoCopyWithImpl;
@useResult
$Res call({
 int total, List<AiCostumePlanItemDto> items
});




}
/// @nodoc
class _$AiCostumePlanManifestDtoCopyWithImpl<$Res>
    implements $AiCostumePlanManifestDtoCopyWith<$Res> {
  _$AiCostumePlanManifestDtoCopyWithImpl(this._self, this._then);

  final AiCostumePlanManifestDto _self;
  final $Res Function(AiCostumePlanManifestDto) _then;

/// Create a copy of AiCostumePlanManifestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? items = null,}) {
  return _then(AiCostumePlanManifestDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<AiCostumePlanItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [AiCostumePlanManifestDto].
extension AiCostumePlanManifestDtoPatterns on AiCostumePlanManifestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiCostumePlanManifestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiCostumePlanManifestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiCostumePlanManifestDto value)  $default,){
final _that = this;
switch (_that) {
case _AiCostumePlanManifestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiCostumePlanManifestDto value)?  $default,){
final _that = this;
switch (_that) {
case _AiCostumePlanManifestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  List<AiCostumePlanItemDto> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiCostumePlanManifestDto() when $default != null:
return $default(_that.total,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  List<AiCostumePlanItemDto> items)  $default,) {final _that = this;
switch (_that) {
case _AiCostumePlanManifestDto():
return $default(_that.total,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  List<AiCostumePlanItemDto> items)?  $default,) {final _that = this;
switch (_that) {
case _AiCostumePlanManifestDto() when $default != null:
return $default(_that.total,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiCostumePlanManifestDto implements AiCostumePlanManifestDto {
  const _AiCostumePlanManifestDto({this.total = 0,  List<AiCostumePlanItemDto> items = const <AiCostumePlanItemDto>[]}): _items = items;
  factory _AiCostumePlanManifestDto.fromJson(Map<String, dynamic> json) => _$AiCostumePlanManifestDtoFromJson(json);

@override@JsonKey() final  int total;
 final  List<AiCostumePlanItemDto> _items;
@override@JsonKey() List<AiCostumePlanItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of AiCostumePlanManifestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiCostumePlanManifestDtoCopyWith<_AiCostumePlanManifestDto> get copyWith => __$AiCostumePlanManifestDtoCopyWithImpl<_AiCostumePlanManifestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiCostumePlanManifestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiCostumePlanManifestDto&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,total,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'AiCostumePlanManifestDto(total: $total, items: $items)';
}


}

/// @nodoc
abstract mixin class _$AiCostumePlanManifestDtoCopyWith<$Res> implements $AiCostumePlanManifestDtoCopyWith<$Res> {
  factory _$AiCostumePlanManifestDtoCopyWith(_AiCostumePlanManifestDto value, $Res Function(_AiCostumePlanManifestDto) _then) = __$AiCostumePlanManifestDtoCopyWithImpl;
@override @useResult
$Res call({
 int total, List<AiCostumePlanItemDto> items
});




}
/// @nodoc
class __$AiCostumePlanManifestDtoCopyWithImpl<$Res>
    implements _$AiCostumePlanManifestDtoCopyWith<$Res> {
  __$AiCostumePlanManifestDtoCopyWithImpl(this._self, this._then);

  final _AiCostumePlanManifestDto _self;
  final $Res Function(_AiCostumePlanManifestDto) _then;

/// Create a copy of AiCostumePlanManifestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? items = null,}) {
  return _then(_AiCostumePlanManifestDto(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<AiCostumePlanItemDto>,
  ));
}


}


/// @nodoc
mixin _$AiCostumePlanItemDto {

@JsonKey(name: 'id', fromJson: _nullableString) String? get id;@JsonKey(name: 'category', fromJson: _nullableString) String? get category;@JsonKey(name: 'name', fromJson: _nullableString) String? get name;@JsonKey(name: 'description', fromJson: _nullableString) String? get description;@JsonKey(name: 'keywords', fromJson: _nullableString) String? get keywords;@JsonKey(name: 'plannedImage', fromJson: _nullableString) String? get plannedImage;
/// Create a copy of AiCostumePlanItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiCostumePlanItemDtoCopyWith<AiCostumePlanItemDto> get copyWith => _$AiCostumePlanItemDtoCopyWithImpl<AiCostumePlanItemDto>(this as AiCostumePlanItemDto, _$identity);

  /// Serializes this AiCostumePlanItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiCostumePlanItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiCostumePlanItemDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.keywords, _this.keywords) || other.keywords == _this.keywords)&&(identical(other.plannedImage, _this.plannedImage) || other.plannedImage == _this.plannedImage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiCostumePlanItemDto;
  return Object.hash(runtimeType,_this.id,_this.category,_this.name,_this.description,_this.keywords,_this.plannedImage);
}

@override
String toString() {
  final _this = this as AiCostumePlanItemDto;
  return 'AiCostumePlanItemDto(id: ${_this.id}, category: ${_this.category}, name: ${_this.name}, description: ${_this.description}, keywords: ${_this.keywords}, plannedImage: ${_this.plannedImage})';
}


}

/// @nodoc
abstract mixin class $AiCostumePlanItemDtoCopyWith<$Res>  {
  factory $AiCostumePlanItemDtoCopyWith(AiCostumePlanItemDto value, $Res Function(AiCostumePlanItemDto) _then) = _$AiCostumePlanItemDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id', fromJson: _nullableString) String? id,@JsonKey(name: 'category', fromJson: _nullableString) String? category,@JsonKey(name: 'name', fromJson: _nullableString) String? name,@JsonKey(name: 'description', fromJson: _nullableString) String? description,@JsonKey(name: 'keywords', fromJson: _nullableString) String? keywords,@JsonKey(name: 'plannedImage', fromJson: _nullableString) String? plannedImage
});




}
/// @nodoc
class _$AiCostumePlanItemDtoCopyWithImpl<$Res>
    implements $AiCostumePlanItemDtoCopyWith<$Res> {
  _$AiCostumePlanItemDtoCopyWithImpl(this._self, this._then);

  final AiCostumePlanItemDto _self;
  final $Res Function(AiCostumePlanItemDto) _then;

/// Create a copy of AiCostumePlanItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? category = freezed,Object? name = freezed,Object? description = freezed,Object? keywords = freezed,Object? plannedImage = freezed,}) {
  return _then(AiCostumePlanItemDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,keywords: freezed == keywords ? _self.keywords : keywords // ignore: cast_nullable_to_non_nullable
as String?,plannedImage: freezed == plannedImage ? _self.plannedImage : plannedImage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiCostumePlanItemDto].
extension AiCostumePlanItemDtoPatterns on AiCostumePlanItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiCostumePlanItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiCostumePlanItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiCostumePlanItemDto value)  $default,){
final _that = this;
switch (_that) {
case _AiCostumePlanItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiCostumePlanItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _AiCostumePlanItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id', fromJson: _nullableString)  String? id, @JsonKey(name: 'category', fromJson: _nullableString)  String? category, @JsonKey(name: 'name', fromJson: _nullableString)  String? name, @JsonKey(name: 'description', fromJson: _nullableString)  String? description, @JsonKey(name: 'keywords', fromJson: _nullableString)  String? keywords, @JsonKey(name: 'plannedImage', fromJson: _nullableString)  String? plannedImage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiCostumePlanItemDto() when $default != null:
return $default(_that.id,_that.category,_that.name,_that.description,_that.keywords,_that.plannedImage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id', fromJson: _nullableString)  String? id, @JsonKey(name: 'category', fromJson: _nullableString)  String? category, @JsonKey(name: 'name', fromJson: _nullableString)  String? name, @JsonKey(name: 'description', fromJson: _nullableString)  String? description, @JsonKey(name: 'keywords', fromJson: _nullableString)  String? keywords, @JsonKey(name: 'plannedImage', fromJson: _nullableString)  String? plannedImage)  $default,) {final _that = this;
switch (_that) {
case _AiCostumePlanItemDto():
return $default(_that.id,_that.category,_that.name,_that.description,_that.keywords,_that.plannedImage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id', fromJson: _nullableString)  String? id, @JsonKey(name: 'category', fromJson: _nullableString)  String? category, @JsonKey(name: 'name', fromJson: _nullableString)  String? name, @JsonKey(name: 'description', fromJson: _nullableString)  String? description, @JsonKey(name: 'keywords', fromJson: _nullableString)  String? keywords, @JsonKey(name: 'plannedImage', fromJson: _nullableString)  String? plannedImage)?  $default,) {final _that = this;
switch (_that) {
case _AiCostumePlanItemDto() when $default != null:
return $default(_that.id,_that.category,_that.name,_that.description,_that.keywords,_that.plannedImage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiCostumePlanItemDto implements AiCostumePlanItemDto {
  const _AiCostumePlanItemDto({@JsonKey(name: 'id', fromJson: _nullableString) this.id, @JsonKey(name: 'category', fromJson: _nullableString) this.category, @JsonKey(name: 'name', fromJson: _nullableString) this.name, @JsonKey(name: 'description', fromJson: _nullableString) this.description, @JsonKey(name: 'keywords', fromJson: _nullableString) this.keywords, @JsonKey(name: 'plannedImage', fromJson: _nullableString) this.plannedImage});
  factory _AiCostumePlanItemDto.fromJson(Map<String, dynamic> json) => _$AiCostumePlanItemDtoFromJson(json);

@override@JsonKey(name: 'id', fromJson: _nullableString) final  String? id;
@override@JsonKey(name: 'category', fromJson: _nullableString) final  String? category;
@override@JsonKey(name: 'name', fromJson: _nullableString) final  String? name;
@override@JsonKey(name: 'description', fromJson: _nullableString) final  String? description;
@override@JsonKey(name: 'keywords', fromJson: _nullableString) final  String? keywords;
@override@JsonKey(name: 'plannedImage', fromJson: _nullableString) final  String? plannedImage;

/// Create a copy of AiCostumePlanItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiCostumePlanItemDtoCopyWith<_AiCostumePlanItemDto> get copyWith => __$AiCostumePlanItemDtoCopyWithImpl<_AiCostumePlanItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiCostumePlanItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiCostumePlanItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.keywords, keywords) || other.keywords == keywords)&&(identical(other.plannedImage, plannedImage) || other.plannedImage == plannedImage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,category,name,description,keywords,plannedImage);
}

@override
String toString() {
    return 'AiCostumePlanItemDto(id: $id, category: $category, name: $name, description: $description, keywords: $keywords, plannedImage: $plannedImage)';
}


}

/// @nodoc
abstract mixin class _$AiCostumePlanItemDtoCopyWith<$Res> implements $AiCostumePlanItemDtoCopyWith<$Res> {
  factory _$AiCostumePlanItemDtoCopyWith(_AiCostumePlanItemDto value, $Res Function(_AiCostumePlanItemDto) _then) = __$AiCostumePlanItemDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id', fromJson: _nullableString) String? id,@JsonKey(name: 'category', fromJson: _nullableString) String? category,@JsonKey(name: 'name', fromJson: _nullableString) String? name,@JsonKey(name: 'description', fromJson: _nullableString) String? description,@JsonKey(name: 'keywords', fromJson: _nullableString) String? keywords,@JsonKey(name: 'plannedImage', fromJson: _nullableString) String? plannedImage
});




}
/// @nodoc
class __$AiCostumePlanItemDtoCopyWithImpl<$Res>
    implements _$AiCostumePlanItemDtoCopyWith<$Res> {
  __$AiCostumePlanItemDtoCopyWithImpl(this._self, this._then);

  final _AiCostumePlanItemDto _self;
  final $Res Function(_AiCostumePlanItemDto) _then;

/// Create a copy of AiCostumePlanItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? category = freezed,Object? name = freezed,Object? description = freezed,Object? keywords = freezed,Object? plannedImage = freezed,}) {
  return _then(_AiCostumePlanItemDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,keywords: freezed == keywords ? _self.keywords : keywords // ignore: cast_nullable_to_non_nullable
as String?,plannedImage: freezed == plannedImage ? _self.plannedImage : plannedImage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
