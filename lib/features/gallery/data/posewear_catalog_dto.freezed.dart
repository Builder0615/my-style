// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'posewear_catalog_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PoseWearAngleDto {

@JsonKey(name: 'zh', fromJson: _nullableCatalogString) String? get titleZh;@JsonKey(name: 'en', fromJson: _nullableCatalogString) String? get titleEn;@JsonKey(name: 't', fromJson: _nullableCatalogString) String? get thumbnail;@JsonKey(name: 'i', fromJson: _nullableCatalogString) String? get image;
/// Create a copy of PoseWearAngleDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PoseWearAngleDtoCopyWith<PoseWearAngleDto> get copyWith => _$PoseWearAngleDtoCopyWithImpl<PoseWearAngleDto>(this as PoseWearAngleDto, _$identity);

  /// Serializes this PoseWearAngleDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PoseWearAngleDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PoseWearAngleDto&&(identical(other.titleZh, _this.titleZh) || other.titleZh == _this.titleZh)&&(identical(other.titleEn, _this.titleEn) || other.titleEn == _this.titleEn)&&(identical(other.thumbnail, _this.thumbnail) || other.thumbnail == _this.thumbnail)&&(identical(other.image, _this.image) || other.image == _this.image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PoseWearAngleDto;
  return Object.hash(runtimeType,_this.titleZh,_this.titleEn,_this.thumbnail,_this.image);
}

@override
String toString() {
  final _this = this as PoseWearAngleDto;
  return 'PoseWearAngleDto(titleZh: ${_this.titleZh}, titleEn: ${_this.titleEn}, thumbnail: ${_this.thumbnail}, image: ${_this.image})';
}


}

/// @nodoc
abstract mixin class $PoseWearAngleDtoCopyWith<$Res>  {
  factory $PoseWearAngleDtoCopyWith(PoseWearAngleDto value, $Res Function(PoseWearAngleDto) _then) = _$PoseWearAngleDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'zh', fromJson: _nullableCatalogString) String? titleZh,@JsonKey(name: 'en', fromJson: _nullableCatalogString) String? titleEn,@JsonKey(name: 't', fromJson: _nullableCatalogString) String? thumbnail,@JsonKey(name: 'i', fromJson: _nullableCatalogString) String? image
});




}
/// @nodoc
class _$PoseWearAngleDtoCopyWithImpl<$Res>
    implements $PoseWearAngleDtoCopyWith<$Res> {
  _$PoseWearAngleDtoCopyWithImpl(this._self, this._then);

  final PoseWearAngleDto _self;
  final $Res Function(PoseWearAngleDto) _then;

/// Create a copy of PoseWearAngleDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? titleZh = freezed,Object? titleEn = freezed,Object? thumbnail = freezed,Object? image = freezed,}) {
  return _then(PoseWearAngleDto(
titleZh: freezed == titleZh ? _self.titleZh : titleZh // ignore: cast_nullable_to_non_nullable
as String?,titleEn: freezed == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PoseWearAngleDto].
extension PoseWearAngleDtoPatterns on PoseWearAngleDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PoseWearAngleDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PoseWearAngleDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PoseWearAngleDto value)  $default,){
final _that = this;
switch (_that) {
case _PoseWearAngleDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PoseWearAngleDto value)?  $default,){
final _that = this;
switch (_that) {
case _PoseWearAngleDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'zh', fromJson: _nullableCatalogString)  String? titleZh, @JsonKey(name: 'en', fromJson: _nullableCatalogString)  String? titleEn, @JsonKey(name: 't', fromJson: _nullableCatalogString)  String? thumbnail, @JsonKey(name: 'i', fromJson: _nullableCatalogString)  String? image)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PoseWearAngleDto() when $default != null:
return $default(_that.titleZh,_that.titleEn,_that.thumbnail,_that.image);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'zh', fromJson: _nullableCatalogString)  String? titleZh, @JsonKey(name: 'en', fromJson: _nullableCatalogString)  String? titleEn, @JsonKey(name: 't', fromJson: _nullableCatalogString)  String? thumbnail, @JsonKey(name: 'i', fromJson: _nullableCatalogString)  String? image)  $default,) {final _that = this;
switch (_that) {
case _PoseWearAngleDto():
return $default(_that.titleZh,_that.titleEn,_that.thumbnail,_that.image);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'zh', fromJson: _nullableCatalogString)  String? titleZh, @JsonKey(name: 'en', fromJson: _nullableCatalogString)  String? titleEn, @JsonKey(name: 't', fromJson: _nullableCatalogString)  String? thumbnail, @JsonKey(name: 'i', fromJson: _nullableCatalogString)  String? image)?  $default,) {final _that = this;
switch (_that) {
case _PoseWearAngleDto() when $default != null:
return $default(_that.titleZh,_that.titleEn,_that.thumbnail,_that.image);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PoseWearAngleDto implements PoseWearAngleDto {
  const _PoseWearAngleDto({@JsonKey(name: 'zh', fromJson: _nullableCatalogString) this.titleZh, @JsonKey(name: 'en', fromJson: _nullableCatalogString) this.titleEn, @JsonKey(name: 't', fromJson: _nullableCatalogString) this.thumbnail, @JsonKey(name: 'i', fromJson: _nullableCatalogString) this.image});
  factory _PoseWearAngleDto.fromJson(Map<String, dynamic> json) => _$PoseWearAngleDtoFromJson(json);

@override@JsonKey(name: 'zh', fromJson: _nullableCatalogString) final  String? titleZh;
@override@JsonKey(name: 'en', fromJson: _nullableCatalogString) final  String? titleEn;
@override@JsonKey(name: 't', fromJson: _nullableCatalogString) final  String? thumbnail;
@override@JsonKey(name: 'i', fromJson: _nullableCatalogString) final  String? image;

/// Create a copy of PoseWearAngleDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PoseWearAngleDtoCopyWith<_PoseWearAngleDto> get copyWith => __$PoseWearAngleDtoCopyWithImpl<_PoseWearAngleDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PoseWearAngleDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PoseWearAngleDto&&(identical(other.titleZh, titleZh) || other.titleZh == titleZh)&&(identical(other.titleEn, titleEn) || other.titleEn == titleEn)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.image, image) || other.image == image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,titleZh,titleEn,thumbnail,image);
}

@override
String toString() {
    return 'PoseWearAngleDto(titleZh: $titleZh, titleEn: $titleEn, thumbnail: $thumbnail, image: $image)';
}


}

/// @nodoc
abstract mixin class _$PoseWearAngleDtoCopyWith<$Res> implements $PoseWearAngleDtoCopyWith<$Res> {
  factory _$PoseWearAngleDtoCopyWith(_PoseWearAngleDto value, $Res Function(_PoseWearAngleDto) _then) = __$PoseWearAngleDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'zh', fromJson: _nullableCatalogString) String? titleZh,@JsonKey(name: 'en', fromJson: _nullableCatalogString) String? titleEn,@JsonKey(name: 't', fromJson: _nullableCatalogString) String? thumbnail,@JsonKey(name: 'i', fromJson: _nullableCatalogString) String? image
});




}
/// @nodoc
class __$PoseWearAngleDtoCopyWithImpl<$Res>
    implements _$PoseWearAngleDtoCopyWith<$Res> {
  __$PoseWearAngleDtoCopyWithImpl(this._self, this._then);

  final _PoseWearAngleDto _self;
  final $Res Function(_PoseWearAngleDto) _then;

/// Create a copy of PoseWearAngleDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? titleZh = freezed,Object? titleEn = freezed,Object? thumbnail = freezed,Object? image = freezed,}) {
  return _then(_PoseWearAngleDto(
titleZh: freezed == titleZh ? _self.titleZh : titleZh // ignore: cast_nullable_to_non_nullable
as String?,titleEn: freezed == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PoseWearCatalogManifestDto {

 List<PoseWearCatalogItemDto> get items;
/// Create a copy of PoseWearCatalogManifestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PoseWearCatalogManifestDtoCopyWith<PoseWearCatalogManifestDto> get copyWith => _$PoseWearCatalogManifestDtoCopyWithImpl<PoseWearCatalogManifestDto>(this as PoseWearCatalogManifestDto, _$identity);

  /// Serializes this PoseWearCatalogManifestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PoseWearCatalogManifestDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PoseWearCatalogManifestDto&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PoseWearCatalogManifestDto;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as PoseWearCatalogManifestDto;
  return 'PoseWearCatalogManifestDto(items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $PoseWearCatalogManifestDtoCopyWith<$Res>  {
  factory $PoseWearCatalogManifestDtoCopyWith(PoseWearCatalogManifestDto value, $Res Function(PoseWearCatalogManifestDto) _then) = _$PoseWearCatalogManifestDtoCopyWithImpl;
@useResult
$Res call({
 List<PoseWearCatalogItemDto> items
});




}
/// @nodoc
class _$PoseWearCatalogManifestDtoCopyWithImpl<$Res>
    implements $PoseWearCatalogManifestDtoCopyWith<$Res> {
  _$PoseWearCatalogManifestDtoCopyWithImpl(this._self, this._then);

  final PoseWearCatalogManifestDto _self;
  final $Res Function(PoseWearCatalogManifestDto) _then;

/// Create a copy of PoseWearCatalogManifestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,}) {
  return _then(PoseWearCatalogManifestDto(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PoseWearCatalogItemDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [PoseWearCatalogManifestDto].
extension PoseWearCatalogManifestDtoPatterns on PoseWearCatalogManifestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PoseWearCatalogManifestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PoseWearCatalogManifestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PoseWearCatalogManifestDto value)  $default,){
final _that = this;
switch (_that) {
case _PoseWearCatalogManifestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PoseWearCatalogManifestDto value)?  $default,){
final _that = this;
switch (_that) {
case _PoseWearCatalogManifestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PoseWearCatalogItemDto> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PoseWearCatalogManifestDto() when $default != null:
return $default(_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PoseWearCatalogItemDto> items)  $default,) {final _that = this;
switch (_that) {
case _PoseWearCatalogManifestDto():
return $default(_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PoseWearCatalogItemDto> items)?  $default,) {final _that = this;
switch (_that) {
case _PoseWearCatalogManifestDto() when $default != null:
return $default(_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PoseWearCatalogManifestDto implements PoseWearCatalogManifestDto {
  const _PoseWearCatalogManifestDto({ List<PoseWearCatalogItemDto> items = const []}): _items = items;
  factory _PoseWearCatalogManifestDto.fromJson(Map<String, dynamic> json) => _$PoseWearCatalogManifestDtoFromJson(json);

 final  List<PoseWearCatalogItemDto> _items;
@override@JsonKey() List<PoseWearCatalogItemDto> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of PoseWearCatalogManifestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PoseWearCatalogManifestDtoCopyWith<_PoseWearCatalogManifestDto> get copyWith => __$PoseWearCatalogManifestDtoCopyWithImpl<_PoseWearCatalogManifestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PoseWearCatalogManifestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PoseWearCatalogManifestDto&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'PoseWearCatalogManifestDto(items: $items)';
}


}

/// @nodoc
abstract mixin class _$PoseWearCatalogManifestDtoCopyWith<$Res> implements $PoseWearCatalogManifestDtoCopyWith<$Res> {
  factory _$PoseWearCatalogManifestDtoCopyWith(_PoseWearCatalogManifestDto value, $Res Function(_PoseWearCatalogManifestDto) _then) = __$PoseWearCatalogManifestDtoCopyWithImpl;
@override @useResult
$Res call({
 List<PoseWearCatalogItemDto> items
});




}
/// @nodoc
class __$PoseWearCatalogManifestDtoCopyWithImpl<$Res>
    implements _$PoseWearCatalogManifestDtoCopyWith<$Res> {
  __$PoseWearCatalogManifestDtoCopyWithImpl(this._self, this._then);

  final _PoseWearCatalogManifestDto _self;
  final $Res Function(_PoseWearCatalogManifestDto) _then;

/// Create a copy of PoseWearCatalogManifestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(_PoseWearCatalogManifestDto(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PoseWearCatalogItemDto>,
  ));
}


}


/// @nodoc
mixin _$PoseWearCatalogItemDto {

@JsonKey(name: 'id', fromJson: _nullableCatalogString) String? get id;@JsonKey(name: 'no', fromJson: _nullableCatalogString) String? get number;@JsonKey(name: 'ti', fromJson: _nullableCatalogString) String? get titleZh;@JsonKey(name: 'titleEn', fromJson: _nullableCatalogString) String? get titleEn;@JsonKey(name: 'tiEn', fromJson: _nullableCatalogString) String? get titleEnShort;@JsonKey(name: 'name_en', fromJson: _nullableCatalogString) String? get titleEnSnake;@JsonKey(name: 'ja', fromJson: _nullableCatalogString) String? get titleJa;@JsonKey(name: 'zh', fromJson: _nullableCatalogString) String? get promptZh;@JsonKey(name: 'en', fromJson: _nullableCatalogString) String? get promptEn;@JsonKey(name: 'promptZh', fromJson: _nullableCatalogString) String? get promptZhAlternate;@JsonKey(name: 'promptEn', fromJson: _nullableCatalogString) String? get promptEnAlternate;@JsonKey(name: 'i', fromJson: _nullableCatalogString) String? get image;@JsonKey(name: 'm', fromJson: _nullableCatalogString) String? get mediumImage;@JsonKey(name: 't', fromJson: _nullableCatalogString) String? get thumbnail;@JsonKey(name: 'a', fromJson: _adultFlagFromJson, defaultValue: false) bool get isAdult;@JsonKey(name: 'cat', fromJson: _nullableCatalogString) String? get category;@JsonKey(name: 'line', fromJson: _nullableCatalogString) String? get line;@JsonKey(name: 'sec', fromJson: _nullableCatalogString) String? get section;@JsonKey(name: 'len', fromJson: _nullableCatalogString) String? get length;@JsonKey(name: 'st', fromJson: _nullableCatalogString) String? get hairStyle;@JsonKey(name: 'rk', fromJson: _truthyCatalogFlag, defaultValue: false) bool get isPopular;@JsonKey(name: 'rc', fromJson: _truthyCatalogFlag, defaultValue: false) bool get isFeatured;@JsonKey(name: 'angles') List<PoseWearAngleDto> get angles;
/// Create a copy of PoseWearCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PoseWearCatalogItemDtoCopyWith<PoseWearCatalogItemDto> get copyWith => _$PoseWearCatalogItemDtoCopyWithImpl<PoseWearCatalogItemDto>(this as PoseWearCatalogItemDto, _$identity);

  /// Serializes this PoseWearCatalogItemDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PoseWearCatalogItemDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PoseWearCatalogItemDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.titleZh, _this.titleZh) || other.titleZh == _this.titleZh)&&(identical(other.titleEn, _this.titleEn) || other.titleEn == _this.titleEn)&&(identical(other.titleEnShort, _this.titleEnShort) || other.titleEnShort == _this.titleEnShort)&&(identical(other.titleEnSnake, _this.titleEnSnake) || other.titleEnSnake == _this.titleEnSnake)&&(identical(other.titleJa, _this.titleJa) || other.titleJa == _this.titleJa)&&(identical(other.promptZh, _this.promptZh) || other.promptZh == _this.promptZh)&&(identical(other.promptEn, _this.promptEn) || other.promptEn == _this.promptEn)&&(identical(other.promptZhAlternate, _this.promptZhAlternate) || other.promptZhAlternate == _this.promptZhAlternate)&&(identical(other.promptEnAlternate, _this.promptEnAlternate) || other.promptEnAlternate == _this.promptEnAlternate)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.mediumImage, _this.mediumImage) || other.mediumImage == _this.mediumImage)&&(identical(other.thumbnail, _this.thumbnail) || other.thumbnail == _this.thumbnail)&&(identical(other.isAdult, _this.isAdult) || other.isAdult == _this.isAdult)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.line, _this.line) || other.line == _this.line)&&(identical(other.section, _this.section) || other.section == _this.section)&&(identical(other.length, _this.length) || other.length == _this.length)&&(identical(other.hairStyle, _this.hairStyle) || other.hairStyle == _this.hairStyle)&&(identical(other.isPopular, _this.isPopular) || other.isPopular == _this.isPopular)&&(identical(other.isFeatured, _this.isFeatured) || other.isFeatured == _this.isFeatured)&&const DeepCollectionEquality().equals(other.angles, _this.angles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PoseWearCatalogItemDto;
  return Object.hashAll([runtimeType,_this.id,_this.number,_this.titleZh,_this.titleEn,_this.titleEnShort,_this.titleEnSnake,_this.titleJa,_this.promptZh,_this.promptEn,_this.promptZhAlternate,_this.promptEnAlternate,_this.image,_this.mediumImage,_this.thumbnail,_this.isAdult,_this.category,_this.line,_this.section,_this.length,_this.hairStyle,_this.isPopular,_this.isFeatured,const DeepCollectionEquality().hash(_this.angles)]);
}

@override
String toString() {
  final _this = this as PoseWearCatalogItemDto;
  return 'PoseWearCatalogItemDto(id: ${_this.id}, number: ${_this.number}, titleZh: ${_this.titleZh}, titleEn: ${_this.titleEn}, titleEnShort: ${_this.titleEnShort}, titleEnSnake: ${_this.titleEnSnake}, titleJa: ${_this.titleJa}, promptZh: ${_this.promptZh}, promptEn: ${_this.promptEn}, promptZhAlternate: ${_this.promptZhAlternate}, promptEnAlternate: ${_this.promptEnAlternate}, image: ${_this.image}, mediumImage: ${_this.mediumImage}, thumbnail: ${_this.thumbnail}, isAdult: ${_this.isAdult}, category: ${_this.category}, line: ${_this.line}, section: ${_this.section}, length: ${_this.length}, hairStyle: ${_this.hairStyle}, isPopular: ${_this.isPopular}, isFeatured: ${_this.isFeatured}, angles: ${_this.angles})';
}


}

/// @nodoc
abstract mixin class $PoseWearCatalogItemDtoCopyWith<$Res>  {
  factory $PoseWearCatalogItemDtoCopyWith(PoseWearCatalogItemDto value, $Res Function(PoseWearCatalogItemDto) _then) = _$PoseWearCatalogItemDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'id', fromJson: _nullableCatalogString) String? id,@JsonKey(name: 'no', fromJson: _nullableCatalogString) String? number,@JsonKey(name: 'ti', fromJson: _nullableCatalogString) String? titleZh,@JsonKey(name: 'titleEn', fromJson: _nullableCatalogString) String? titleEn,@JsonKey(name: 'tiEn', fromJson: _nullableCatalogString) String? titleEnShort,@JsonKey(name: 'name_en', fromJson: _nullableCatalogString) String? titleEnSnake,@JsonKey(name: 'ja', fromJson: _nullableCatalogString) String? titleJa,@JsonKey(name: 'zh', fromJson: _nullableCatalogString) String? promptZh,@JsonKey(name: 'en', fromJson: _nullableCatalogString) String? promptEn,@JsonKey(name: 'promptZh', fromJson: _nullableCatalogString) String? promptZhAlternate,@JsonKey(name: 'promptEn', fromJson: _nullableCatalogString) String? promptEnAlternate,@JsonKey(name: 'i', fromJson: _nullableCatalogString) String? image,@JsonKey(name: 'm', fromJson: _nullableCatalogString) String? mediumImage,@JsonKey(name: 't', fromJson: _nullableCatalogString) String? thumbnail,@JsonKey(name: 'a', fromJson: _adultFlagFromJson, defaultValue: false) bool isAdult,@JsonKey(name: 'cat', fromJson: _nullableCatalogString) String? category,@JsonKey(name: 'line', fromJson: _nullableCatalogString) String? line,@JsonKey(name: 'sec', fromJson: _nullableCatalogString) String? section,@JsonKey(name: 'len', fromJson: _nullableCatalogString) String? length,@JsonKey(name: 'st', fromJson: _nullableCatalogString) String? hairStyle,@JsonKey(name: 'rk', fromJson: _truthyCatalogFlag, defaultValue: false) bool isPopular,@JsonKey(name: 'rc', fromJson: _truthyCatalogFlag, defaultValue: false) bool isFeatured,@JsonKey(name: 'angles') List<PoseWearAngleDto> angles
});




}
/// @nodoc
class _$PoseWearCatalogItemDtoCopyWithImpl<$Res>
    implements $PoseWearCatalogItemDtoCopyWith<$Res> {
  _$PoseWearCatalogItemDtoCopyWithImpl(this._self, this._then);

  final PoseWearCatalogItemDto _self;
  final $Res Function(PoseWearCatalogItemDto) _then;

/// Create a copy of PoseWearCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? number = freezed,Object? titleZh = freezed,Object? titleEn = freezed,Object? titleEnShort = freezed,Object? titleEnSnake = freezed,Object? titleJa = freezed,Object? promptZh = freezed,Object? promptEn = freezed,Object? promptZhAlternate = freezed,Object? promptEnAlternate = freezed,Object? image = freezed,Object? mediumImage = freezed,Object? thumbnail = freezed,Object? isAdult = null,Object? category = freezed,Object? line = freezed,Object? section = freezed,Object? length = freezed,Object? hairStyle = freezed,Object? isPopular = null,Object? isFeatured = null,Object? angles = null,}) {
  return _then(PoseWearCatalogItemDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String?,titleZh: freezed == titleZh ? _self.titleZh : titleZh // ignore: cast_nullable_to_non_nullable
as String?,titleEn: freezed == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String?,titleEnShort: freezed == titleEnShort ? _self.titleEnShort : titleEnShort // ignore: cast_nullable_to_non_nullable
as String?,titleEnSnake: freezed == titleEnSnake ? _self.titleEnSnake : titleEnSnake // ignore: cast_nullable_to_non_nullable
as String?,titleJa: freezed == titleJa ? _self.titleJa : titleJa // ignore: cast_nullable_to_non_nullable
as String?,promptZh: freezed == promptZh ? _self.promptZh : promptZh // ignore: cast_nullable_to_non_nullable
as String?,promptEn: freezed == promptEn ? _self.promptEn : promptEn // ignore: cast_nullable_to_non_nullable
as String?,promptZhAlternate: freezed == promptZhAlternate ? _self.promptZhAlternate : promptZhAlternate // ignore: cast_nullable_to_non_nullable
as String?,promptEnAlternate: freezed == promptEnAlternate ? _self.promptEnAlternate : promptEnAlternate // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,mediumImage: freezed == mediumImage ? _self.mediumImage : mediumImage // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,isAdult: null == isAdult ? _self.isAdult : isAdult // ignore: cast_nullable_to_non_nullable
as bool,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,line: freezed == line ? _self.line : line // ignore: cast_nullable_to_non_nullable
as String?,section: freezed == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String?,length: freezed == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as String?,hairStyle: freezed == hairStyle ? _self.hairStyle : hairStyle // ignore: cast_nullable_to_non_nullable
as String?,isPopular: null == isPopular ? _self.isPopular : isPopular // ignore: cast_nullable_to_non_nullable
as bool,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,angles: null == angles ? _self.angles : angles // ignore: cast_nullable_to_non_nullable
as List<PoseWearAngleDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [PoseWearCatalogItemDto].
extension PoseWearCatalogItemDtoPatterns on PoseWearCatalogItemDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PoseWearCatalogItemDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PoseWearCatalogItemDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PoseWearCatalogItemDto value)  $default,){
final _that = this;
switch (_that) {
case _PoseWearCatalogItemDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PoseWearCatalogItemDto value)?  $default,){
final _that = this;
switch (_that) {
case _PoseWearCatalogItemDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'id', fromJson: _nullableCatalogString)  String? id, @JsonKey(name: 'no', fromJson: _nullableCatalogString)  String? number, @JsonKey(name: 'ti', fromJson: _nullableCatalogString)  String? titleZh, @JsonKey(name: 'titleEn', fromJson: _nullableCatalogString)  String? titleEn, @JsonKey(name: 'tiEn', fromJson: _nullableCatalogString)  String? titleEnShort, @JsonKey(name: 'name_en', fromJson: _nullableCatalogString)  String? titleEnSnake, @JsonKey(name: 'ja', fromJson: _nullableCatalogString)  String? titleJa, @JsonKey(name: 'zh', fromJson: _nullableCatalogString)  String? promptZh, @JsonKey(name: 'en', fromJson: _nullableCatalogString)  String? promptEn, @JsonKey(name: 'promptZh', fromJson: _nullableCatalogString)  String? promptZhAlternate, @JsonKey(name: 'promptEn', fromJson: _nullableCatalogString)  String? promptEnAlternate, @JsonKey(name: 'i', fromJson: _nullableCatalogString)  String? image, @JsonKey(name: 'm', fromJson: _nullableCatalogString)  String? mediumImage, @JsonKey(name: 't', fromJson: _nullableCatalogString)  String? thumbnail, @JsonKey(name: 'a', fromJson: _adultFlagFromJson, defaultValue: false)  bool isAdult, @JsonKey(name: 'cat', fromJson: _nullableCatalogString)  String? category, @JsonKey(name: 'line', fromJson: _nullableCatalogString)  String? line, @JsonKey(name: 'sec', fromJson: _nullableCatalogString)  String? section, @JsonKey(name: 'len', fromJson: _nullableCatalogString)  String? length, @JsonKey(name: 'st', fromJson: _nullableCatalogString)  String? hairStyle, @JsonKey(name: 'rk', fromJson: _truthyCatalogFlag, defaultValue: false)  bool isPopular, @JsonKey(name: 'rc', fromJson: _truthyCatalogFlag, defaultValue: false)  bool isFeatured, @JsonKey(name: 'angles')  List<PoseWearAngleDto> angles)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PoseWearCatalogItemDto() when $default != null:
return $default(_that.id,_that.number,_that.titleZh,_that.titleEn,_that.titleEnShort,_that.titleEnSnake,_that.titleJa,_that.promptZh,_that.promptEn,_that.promptZhAlternate,_that.promptEnAlternate,_that.image,_that.mediumImage,_that.thumbnail,_that.isAdult,_that.category,_that.line,_that.section,_that.length,_that.hairStyle,_that.isPopular,_that.isFeatured,_that.angles);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'id', fromJson: _nullableCatalogString)  String? id, @JsonKey(name: 'no', fromJson: _nullableCatalogString)  String? number, @JsonKey(name: 'ti', fromJson: _nullableCatalogString)  String? titleZh, @JsonKey(name: 'titleEn', fromJson: _nullableCatalogString)  String? titleEn, @JsonKey(name: 'tiEn', fromJson: _nullableCatalogString)  String? titleEnShort, @JsonKey(name: 'name_en', fromJson: _nullableCatalogString)  String? titleEnSnake, @JsonKey(name: 'ja', fromJson: _nullableCatalogString)  String? titleJa, @JsonKey(name: 'zh', fromJson: _nullableCatalogString)  String? promptZh, @JsonKey(name: 'en', fromJson: _nullableCatalogString)  String? promptEn, @JsonKey(name: 'promptZh', fromJson: _nullableCatalogString)  String? promptZhAlternate, @JsonKey(name: 'promptEn', fromJson: _nullableCatalogString)  String? promptEnAlternate, @JsonKey(name: 'i', fromJson: _nullableCatalogString)  String? image, @JsonKey(name: 'm', fromJson: _nullableCatalogString)  String? mediumImage, @JsonKey(name: 't', fromJson: _nullableCatalogString)  String? thumbnail, @JsonKey(name: 'a', fromJson: _adultFlagFromJson, defaultValue: false)  bool isAdult, @JsonKey(name: 'cat', fromJson: _nullableCatalogString)  String? category, @JsonKey(name: 'line', fromJson: _nullableCatalogString)  String? line, @JsonKey(name: 'sec', fromJson: _nullableCatalogString)  String? section, @JsonKey(name: 'len', fromJson: _nullableCatalogString)  String? length, @JsonKey(name: 'st', fromJson: _nullableCatalogString)  String? hairStyle, @JsonKey(name: 'rk', fromJson: _truthyCatalogFlag, defaultValue: false)  bool isPopular, @JsonKey(name: 'rc', fromJson: _truthyCatalogFlag, defaultValue: false)  bool isFeatured, @JsonKey(name: 'angles')  List<PoseWearAngleDto> angles)  $default,) {final _that = this;
switch (_that) {
case _PoseWearCatalogItemDto():
return $default(_that.id,_that.number,_that.titleZh,_that.titleEn,_that.titleEnShort,_that.titleEnSnake,_that.titleJa,_that.promptZh,_that.promptEn,_that.promptZhAlternate,_that.promptEnAlternate,_that.image,_that.mediumImage,_that.thumbnail,_that.isAdult,_that.category,_that.line,_that.section,_that.length,_that.hairStyle,_that.isPopular,_that.isFeatured,_that.angles);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'id', fromJson: _nullableCatalogString)  String? id, @JsonKey(name: 'no', fromJson: _nullableCatalogString)  String? number, @JsonKey(name: 'ti', fromJson: _nullableCatalogString)  String? titleZh, @JsonKey(name: 'titleEn', fromJson: _nullableCatalogString)  String? titleEn, @JsonKey(name: 'tiEn', fromJson: _nullableCatalogString)  String? titleEnShort, @JsonKey(name: 'name_en', fromJson: _nullableCatalogString)  String? titleEnSnake, @JsonKey(name: 'ja', fromJson: _nullableCatalogString)  String? titleJa, @JsonKey(name: 'zh', fromJson: _nullableCatalogString)  String? promptZh, @JsonKey(name: 'en', fromJson: _nullableCatalogString)  String? promptEn, @JsonKey(name: 'promptZh', fromJson: _nullableCatalogString)  String? promptZhAlternate, @JsonKey(name: 'promptEn', fromJson: _nullableCatalogString)  String? promptEnAlternate, @JsonKey(name: 'i', fromJson: _nullableCatalogString)  String? image, @JsonKey(name: 'm', fromJson: _nullableCatalogString)  String? mediumImage, @JsonKey(name: 't', fromJson: _nullableCatalogString)  String? thumbnail, @JsonKey(name: 'a', fromJson: _adultFlagFromJson, defaultValue: false)  bool isAdult, @JsonKey(name: 'cat', fromJson: _nullableCatalogString)  String? category, @JsonKey(name: 'line', fromJson: _nullableCatalogString)  String? line, @JsonKey(name: 'sec', fromJson: _nullableCatalogString)  String? section, @JsonKey(name: 'len', fromJson: _nullableCatalogString)  String? length, @JsonKey(name: 'st', fromJson: _nullableCatalogString)  String? hairStyle, @JsonKey(name: 'rk', fromJson: _truthyCatalogFlag, defaultValue: false)  bool isPopular, @JsonKey(name: 'rc', fromJson: _truthyCatalogFlag, defaultValue: false)  bool isFeatured, @JsonKey(name: 'angles')  List<PoseWearAngleDto> angles)?  $default,) {final _that = this;
switch (_that) {
case _PoseWearCatalogItemDto() when $default != null:
return $default(_that.id,_that.number,_that.titleZh,_that.titleEn,_that.titleEnShort,_that.titleEnSnake,_that.titleJa,_that.promptZh,_that.promptEn,_that.promptZhAlternate,_that.promptEnAlternate,_that.image,_that.mediumImage,_that.thumbnail,_that.isAdult,_that.category,_that.line,_that.section,_that.length,_that.hairStyle,_that.isPopular,_that.isFeatured,_that.angles);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PoseWearCatalogItemDto implements PoseWearCatalogItemDto {
  const _PoseWearCatalogItemDto({@JsonKey(name: 'id', fromJson: _nullableCatalogString) this.id, @JsonKey(name: 'no', fromJson: _nullableCatalogString) this.number, @JsonKey(name: 'ti', fromJson: _nullableCatalogString) this.titleZh, @JsonKey(name: 'titleEn', fromJson: _nullableCatalogString) this.titleEn, @JsonKey(name: 'tiEn', fromJson: _nullableCatalogString) this.titleEnShort, @JsonKey(name: 'name_en', fromJson: _nullableCatalogString) this.titleEnSnake, @JsonKey(name: 'ja', fromJson: _nullableCatalogString) this.titleJa, @JsonKey(name: 'zh', fromJson: _nullableCatalogString) this.promptZh, @JsonKey(name: 'en', fromJson: _nullableCatalogString) this.promptEn, @JsonKey(name: 'promptZh', fromJson: _nullableCatalogString) this.promptZhAlternate, @JsonKey(name: 'promptEn', fromJson: _nullableCatalogString) this.promptEnAlternate, @JsonKey(name: 'i', fromJson: _nullableCatalogString) this.image, @JsonKey(name: 'm', fromJson: _nullableCatalogString) this.mediumImage, @JsonKey(name: 't', fromJson: _nullableCatalogString) this.thumbnail, @JsonKey(name: 'a', fromJson: _adultFlagFromJson, defaultValue: false) this.isAdult = false, @JsonKey(name: 'cat', fromJson: _nullableCatalogString) this.category, @JsonKey(name: 'line', fromJson: _nullableCatalogString) this.line, @JsonKey(name: 'sec', fromJson: _nullableCatalogString) this.section, @JsonKey(name: 'len', fromJson: _nullableCatalogString) this.length, @JsonKey(name: 'st', fromJson: _nullableCatalogString) this.hairStyle, @JsonKey(name: 'rk', fromJson: _truthyCatalogFlag, defaultValue: false) this.isPopular = false, @JsonKey(name: 'rc', fromJson: _truthyCatalogFlag, defaultValue: false) this.isFeatured = false, @JsonKey(name: 'angles')  List<PoseWearAngleDto> angles = const []}): _angles = angles;
  factory _PoseWearCatalogItemDto.fromJson(Map<String, dynamic> json) => _$PoseWearCatalogItemDtoFromJson(json);

@override@JsonKey(name: 'id', fromJson: _nullableCatalogString) final  String? id;
@override@JsonKey(name: 'no', fromJson: _nullableCatalogString) final  String? number;
@override@JsonKey(name: 'ti', fromJson: _nullableCatalogString) final  String? titleZh;
@override@JsonKey(name: 'titleEn', fromJson: _nullableCatalogString) final  String? titleEn;
@override@JsonKey(name: 'tiEn', fromJson: _nullableCatalogString) final  String? titleEnShort;
@override@JsonKey(name: 'name_en', fromJson: _nullableCatalogString) final  String? titleEnSnake;
@override@JsonKey(name: 'ja', fromJson: _nullableCatalogString) final  String? titleJa;
@override@JsonKey(name: 'zh', fromJson: _nullableCatalogString) final  String? promptZh;
@override@JsonKey(name: 'en', fromJson: _nullableCatalogString) final  String? promptEn;
@override@JsonKey(name: 'promptZh', fromJson: _nullableCatalogString) final  String? promptZhAlternate;
@override@JsonKey(name: 'promptEn', fromJson: _nullableCatalogString) final  String? promptEnAlternate;
@override@JsonKey(name: 'i', fromJson: _nullableCatalogString) final  String? image;
@override@JsonKey(name: 'm', fromJson: _nullableCatalogString) final  String? mediumImage;
@override@JsonKey(name: 't', fromJson: _nullableCatalogString) final  String? thumbnail;
@override@JsonKey(name: 'a', fromJson: _adultFlagFromJson, defaultValue: false) final  bool isAdult;
@override@JsonKey(name: 'cat', fromJson: _nullableCatalogString) final  String? category;
@override@JsonKey(name: 'line', fromJson: _nullableCatalogString) final  String? line;
@override@JsonKey(name: 'sec', fromJson: _nullableCatalogString) final  String? section;
@override@JsonKey(name: 'len', fromJson: _nullableCatalogString) final  String? length;
@override@JsonKey(name: 'st', fromJson: _nullableCatalogString) final  String? hairStyle;
@override@JsonKey(name: 'rk', fromJson: _truthyCatalogFlag, defaultValue: false) final  bool isPopular;
@override@JsonKey(name: 'rc', fromJson: _truthyCatalogFlag, defaultValue: false) final  bool isFeatured;
 final  List<PoseWearAngleDto> _angles;
@override@JsonKey(name: 'angles') List<PoseWearAngleDto> get angles {
  if (_angles is EqualUnmodifiableListView) return _angles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_angles);
}


/// Create a copy of PoseWearCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PoseWearCatalogItemDtoCopyWith<_PoseWearCatalogItemDto> get copyWith => __$PoseWearCatalogItemDtoCopyWithImpl<_PoseWearCatalogItemDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PoseWearCatalogItemDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PoseWearCatalogItemDto&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.titleZh, titleZh) || other.titleZh == titleZh)&&(identical(other.titleEn, titleEn) || other.titleEn == titleEn)&&(identical(other.titleEnShort, titleEnShort) || other.titleEnShort == titleEnShort)&&(identical(other.titleEnSnake, titleEnSnake) || other.titleEnSnake == titleEnSnake)&&(identical(other.titleJa, titleJa) || other.titleJa == titleJa)&&(identical(other.promptZh, promptZh) || other.promptZh == promptZh)&&(identical(other.promptEn, promptEn) || other.promptEn == promptEn)&&(identical(other.promptZhAlternate, promptZhAlternate) || other.promptZhAlternate == promptZhAlternate)&&(identical(other.promptEnAlternate, promptEnAlternate) || other.promptEnAlternate == promptEnAlternate)&&(identical(other.image, image) || other.image == image)&&(identical(other.mediumImage, mediumImage) || other.mediumImage == mediumImage)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.isAdult, isAdult) || other.isAdult == isAdult)&&(identical(other.category, category) || other.category == category)&&(identical(other.line, line) || other.line == line)&&(identical(other.section, section) || other.section == section)&&(identical(other.length, length) || other.length == length)&&(identical(other.hairStyle, hairStyle) || other.hairStyle == hairStyle)&&(identical(other.isPopular, isPopular) || other.isPopular == isPopular)&&(identical(other.isFeatured, isFeatured) || other.isFeatured == isFeatured)&&const DeepCollectionEquality().equals(other.angles, _angles));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,number,titleZh,titleEn,titleEnShort,titleEnSnake,titleJa,promptZh,promptEn,promptZhAlternate,promptEnAlternate,image,mediumImage,thumbnail,isAdult,category,line,section,length,hairStyle,isPopular,isFeatured,const DeepCollectionEquality().hash(_angles)]);
}

@override
String toString() {
    return 'PoseWearCatalogItemDto(id: $id, number: $number, titleZh: $titleZh, titleEn: $titleEn, titleEnShort: $titleEnShort, titleEnSnake: $titleEnSnake, titleJa: $titleJa, promptZh: $promptZh, promptEn: $promptEn, promptZhAlternate: $promptZhAlternate, promptEnAlternate: $promptEnAlternate, image: $image, mediumImage: $mediumImage, thumbnail: $thumbnail, isAdult: $isAdult, category: $category, line: $line, section: $section, length: $length, hairStyle: $hairStyle, isPopular: $isPopular, isFeatured: $isFeatured, angles: $angles)';
}


}

/// @nodoc
abstract mixin class _$PoseWearCatalogItemDtoCopyWith<$Res> implements $PoseWearCatalogItemDtoCopyWith<$Res> {
  factory _$PoseWearCatalogItemDtoCopyWith(_PoseWearCatalogItemDto value, $Res Function(_PoseWearCatalogItemDto) _then) = __$PoseWearCatalogItemDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'id', fromJson: _nullableCatalogString) String? id,@JsonKey(name: 'no', fromJson: _nullableCatalogString) String? number,@JsonKey(name: 'ti', fromJson: _nullableCatalogString) String? titleZh,@JsonKey(name: 'titleEn', fromJson: _nullableCatalogString) String? titleEn,@JsonKey(name: 'tiEn', fromJson: _nullableCatalogString) String? titleEnShort,@JsonKey(name: 'name_en', fromJson: _nullableCatalogString) String? titleEnSnake,@JsonKey(name: 'ja', fromJson: _nullableCatalogString) String? titleJa,@JsonKey(name: 'zh', fromJson: _nullableCatalogString) String? promptZh,@JsonKey(name: 'en', fromJson: _nullableCatalogString) String? promptEn,@JsonKey(name: 'promptZh', fromJson: _nullableCatalogString) String? promptZhAlternate,@JsonKey(name: 'promptEn', fromJson: _nullableCatalogString) String? promptEnAlternate,@JsonKey(name: 'i', fromJson: _nullableCatalogString) String? image,@JsonKey(name: 'm', fromJson: _nullableCatalogString) String? mediumImage,@JsonKey(name: 't', fromJson: _nullableCatalogString) String? thumbnail,@JsonKey(name: 'a', fromJson: _adultFlagFromJson, defaultValue: false) bool isAdult,@JsonKey(name: 'cat', fromJson: _nullableCatalogString) String? category,@JsonKey(name: 'line', fromJson: _nullableCatalogString) String? line,@JsonKey(name: 'sec', fromJson: _nullableCatalogString) String? section,@JsonKey(name: 'len', fromJson: _nullableCatalogString) String? length,@JsonKey(name: 'st', fromJson: _nullableCatalogString) String? hairStyle,@JsonKey(name: 'rk', fromJson: _truthyCatalogFlag, defaultValue: false) bool isPopular,@JsonKey(name: 'rc', fromJson: _truthyCatalogFlag, defaultValue: false) bool isFeatured,@JsonKey(name: 'angles') List<PoseWearAngleDto> angles
});




}
/// @nodoc
class __$PoseWearCatalogItemDtoCopyWithImpl<$Res>
    implements _$PoseWearCatalogItemDtoCopyWith<$Res> {
  __$PoseWearCatalogItemDtoCopyWithImpl(this._self, this._then);

  final _PoseWearCatalogItemDto _self;
  final $Res Function(_PoseWearCatalogItemDto) _then;

/// Create a copy of PoseWearCatalogItemDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? number = freezed,Object? titleZh = freezed,Object? titleEn = freezed,Object? titleEnShort = freezed,Object? titleEnSnake = freezed,Object? titleJa = freezed,Object? promptZh = freezed,Object? promptEn = freezed,Object? promptZhAlternate = freezed,Object? promptEnAlternate = freezed,Object? image = freezed,Object? mediumImage = freezed,Object? thumbnail = freezed,Object? isAdult = null,Object? category = freezed,Object? line = freezed,Object? section = freezed,Object? length = freezed,Object? hairStyle = freezed,Object? isPopular = null,Object? isFeatured = null,Object? angles = null,}) {
  return _then(_PoseWearCatalogItemDto(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,number: freezed == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String?,titleZh: freezed == titleZh ? _self.titleZh : titleZh // ignore: cast_nullable_to_non_nullable
as String?,titleEn: freezed == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String?,titleEnShort: freezed == titleEnShort ? _self.titleEnShort : titleEnShort // ignore: cast_nullable_to_non_nullable
as String?,titleEnSnake: freezed == titleEnSnake ? _self.titleEnSnake : titleEnSnake // ignore: cast_nullable_to_non_nullable
as String?,titleJa: freezed == titleJa ? _self.titleJa : titleJa // ignore: cast_nullable_to_non_nullable
as String?,promptZh: freezed == promptZh ? _self.promptZh : promptZh // ignore: cast_nullable_to_non_nullable
as String?,promptEn: freezed == promptEn ? _self.promptEn : promptEn // ignore: cast_nullable_to_non_nullable
as String?,promptZhAlternate: freezed == promptZhAlternate ? _self.promptZhAlternate : promptZhAlternate // ignore: cast_nullable_to_non_nullable
as String?,promptEnAlternate: freezed == promptEnAlternate ? _self.promptEnAlternate : promptEnAlternate // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,mediumImage: freezed == mediumImage ? _self.mediumImage : mediumImage // ignore: cast_nullable_to_non_nullable
as String?,thumbnail: freezed == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as String?,isAdult: null == isAdult ? _self.isAdult : isAdult // ignore: cast_nullable_to_non_nullable
as bool,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,line: freezed == line ? _self.line : line // ignore: cast_nullable_to_non_nullable
as String?,section: freezed == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as String?,length: freezed == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as String?,hairStyle: freezed == hairStyle ? _self.hairStyle : hairStyle // ignore: cast_nullable_to_non_nullable
as String?,isPopular: null == isPopular ? _self.isPopular : isPopular // ignore: cast_nullable_to_non_nullable
as bool,isFeatured: null == isFeatured ? _self.isFeatured : isFeatured // ignore: cast_nullable_to_non_nullable
as bool,angles: null == angles ? _self._angles : angles // ignore: cast_nullable_to_non_nullable
as List<PoseWearAngleDto>,
  ));
}


}

// dart format on
