// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'places_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlacesState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlacesState()';
}


}

/// @nodoc
class $PlacesStateCopyWith<$Res>  {
$PlacesStateCopyWith(PlacesState _, $Res Function(PlacesState) __);
}


/// Adds pattern-matching-related methods to [PlacesState].
extension PlacesStatePatterns on PlacesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PlacesInitial value)?  initial,TResult Function( PlacesLoading value)?  loading,TResult Function( PlacesLoaded value)?  loaded,TResult Function( PlacesEmpty value)?  empty,TResult Function( PlacesError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PlacesInitial() when initial != null:
return initial(_that);case PlacesLoading() when loading != null:
return loading(_that);case PlacesLoaded() when loaded != null:
return loaded(_that);case PlacesEmpty() when empty != null:
return empty(_that);case PlacesError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PlacesInitial value)  initial,required TResult Function( PlacesLoading value)  loading,required TResult Function( PlacesLoaded value)  loaded,required TResult Function( PlacesEmpty value)  empty,required TResult Function( PlacesError value)  error,}){
final _that = this;
switch (_that) {
case PlacesInitial():
return initial(_that);case PlacesLoading():
return loading(_that);case PlacesLoaded():
return loaded(_that);case PlacesEmpty():
return empty(_that);case PlacesError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PlacesInitial value)?  initial,TResult? Function( PlacesLoading value)?  loading,TResult? Function( PlacesLoaded value)?  loaded,TResult? Function( PlacesEmpty value)?  empty,TResult? Function( PlacesError value)?  error,}){
final _that = this;
switch (_that) {
case PlacesInitial() when initial != null:
return initial(_that);case PlacesLoading() when loading != null:
return loading(_that);case PlacesLoaded() when loaded != null:
return loaded(_that);case PlacesEmpty() when empty != null:
return empty(_that);case PlacesError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( String query,  String region)?  loading,TResult Function( List<Place> places,  String query,  String region,  bool usingSampleData)?  loaded,TResult Function( String query,  String region)?  empty,TResult Function( String message,  String query,  String region,  String? debugDetails)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PlacesInitial() when initial != null:
return initial();case PlacesLoading() when loading != null:
return loading(_that.query,_that.region);case PlacesLoaded() when loaded != null:
return loaded(_that.places,_that.query,_that.region,_that.usingSampleData);case PlacesEmpty() when empty != null:
return empty(_that.query,_that.region);case PlacesError() when error != null:
return error(_that.message,_that.query,_that.region,_that.debugDetails);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( String query,  String region)  loading,required TResult Function( List<Place> places,  String query,  String region,  bool usingSampleData)  loaded,required TResult Function( String query,  String region)  empty,required TResult Function( String message,  String query,  String region,  String? debugDetails)  error,}) {final _that = this;
switch (_that) {
case PlacesInitial():
return initial();case PlacesLoading():
return loading(_that.query,_that.region);case PlacesLoaded():
return loaded(_that.places,_that.query,_that.region,_that.usingSampleData);case PlacesEmpty():
return empty(_that.query,_that.region);case PlacesError():
return error(_that.message,_that.query,_that.region,_that.debugDetails);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( String query,  String region)?  loading,TResult? Function( List<Place> places,  String query,  String region,  bool usingSampleData)?  loaded,TResult? Function( String query,  String region)?  empty,TResult? Function( String message,  String query,  String region,  String? debugDetails)?  error,}) {final _that = this;
switch (_that) {
case PlacesInitial() when initial != null:
return initial();case PlacesLoading() when loading != null:
return loading(_that.query,_that.region);case PlacesLoaded() when loaded != null:
return loaded(_that.places,_that.query,_that.region,_that.usingSampleData);case PlacesEmpty() when empty != null:
return empty(_that.query,_that.region);case PlacesError() when error != null:
return error(_that.message,_that.query,_that.region,_that.debugDetails);case _:
  return null;

}
}

}

/// @nodoc


class PlacesInitial implements PlacesState {
  const PlacesInitial();







@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PlacesState.initial()';
}


}




/// @nodoc


class PlacesLoading implements PlacesState {
  const PlacesLoading({required this.query, required this.region});


 final  String query;
 final  String region;

/// Create a copy of PlacesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacesLoadingCopyWith<PlacesLoading> get copyWith => _$PlacesLoadingCopyWithImpl<PlacesLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesLoading&&(identical(other.query, query) || other.query == query)&&(identical(other.region, region) || other.region == region));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,region);
}

@override
String toString() {
    return 'PlacesState.loading(query: $query, region: $region)';
}


}

/// @nodoc
abstract mixin class $PlacesLoadingCopyWith<$Res> implements $PlacesStateCopyWith<$Res> {
  factory $PlacesLoadingCopyWith(PlacesLoading value, $Res Function(PlacesLoading) _then) = _$PlacesLoadingCopyWithImpl;
@useResult
$Res call({
 String query, String region
});




}
/// @nodoc
class _$PlacesLoadingCopyWithImpl<$Res>
    implements $PlacesLoadingCopyWith<$Res> {
  _$PlacesLoadingCopyWithImpl(this._self, this._then);

  final PlacesLoading _self;
  final $Res Function(PlacesLoading) _then;

/// Create a copy of PlacesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,Object? region = null,}) {
  return _then(PlacesLoading(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PlacesLoaded implements PlacesState {
  const PlacesLoaded({required  List<Place> places, required this.query, required this.region, required this.usingSampleData}): _places = places;


 final  List<Place> _places;
 List<Place> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}

 final  String query;
 final  String region;
 final  bool usingSampleData;

/// Create a copy of PlacesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacesLoadedCopyWith<PlacesLoaded> get copyWith => _$PlacesLoadedCopyWithImpl<PlacesLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesLoaded&&const DeepCollectionEquality().equals(other.places, _places)&&(identical(other.query, query) || other.query == query)&&(identical(other.region, region) || other.region == region)&&(identical(other.usingSampleData, usingSampleData) || other.usingSampleData == usingSampleData));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_places),query,region,usingSampleData);
}

@override
String toString() {
    return 'PlacesState.loaded(places: $places, query: $query, region: $region, usingSampleData: $usingSampleData)';
}


}

/// @nodoc
abstract mixin class $PlacesLoadedCopyWith<$Res> implements $PlacesStateCopyWith<$Res> {
  factory $PlacesLoadedCopyWith(PlacesLoaded value, $Res Function(PlacesLoaded) _then) = _$PlacesLoadedCopyWithImpl;
@useResult
$Res call({
 List<Place> places, String query, String region, bool usingSampleData
});




}
/// @nodoc
class _$PlacesLoadedCopyWithImpl<$Res>
    implements $PlacesLoadedCopyWith<$Res> {
  _$PlacesLoadedCopyWithImpl(this._self, this._then);

  final PlacesLoaded _self;
  final $Res Function(PlacesLoaded) _then;

/// Create a copy of PlacesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? places = null,Object? query = null,Object? region = null,Object? usingSampleData = null,}) {
  return _then(PlacesLoaded(
places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,usingSampleData: null == usingSampleData ? _self.usingSampleData : usingSampleData // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class PlacesEmpty implements PlacesState {
  const PlacesEmpty({required this.query, required this.region});


 final  String query;
 final  String region;

/// Create a copy of PlacesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacesEmptyCopyWith<PlacesEmpty> get copyWith => _$PlacesEmptyCopyWithImpl<PlacesEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesEmpty&&(identical(other.query, query) || other.query == query)&&(identical(other.region, region) || other.region == region));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,region);
}

@override
String toString() {
    return 'PlacesState.empty(query: $query, region: $region)';
}


}

/// @nodoc
abstract mixin class $PlacesEmptyCopyWith<$Res> implements $PlacesStateCopyWith<$Res> {
  factory $PlacesEmptyCopyWith(PlacesEmpty value, $Res Function(PlacesEmpty) _then) = _$PlacesEmptyCopyWithImpl;
@useResult
$Res call({
 String query, String region
});




}
/// @nodoc
class _$PlacesEmptyCopyWithImpl<$Res>
    implements $PlacesEmptyCopyWith<$Res> {
  _$PlacesEmptyCopyWithImpl(this._self, this._then);

  final PlacesEmpty _self;
  final $Res Function(PlacesEmpty) _then;

/// Create a copy of PlacesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,Object? region = null,}) {
  return _then(PlacesEmpty(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PlacesError implements PlacesState {
  const PlacesError({required this.message, required this.query, required this.region, this.debugDetails});


 final  String message;
 final  String query;
 final  String region;
 final  String? debugDetails;

/// Create a copy of PlacesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlacesErrorCopyWith<PlacesError> get copyWith => _$PlacesErrorCopyWithImpl<PlacesError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PlacesError&&(identical(other.message, message) || other.message == message)&&(identical(other.query, query) || other.query == query)&&(identical(other.region, region) || other.region == region)&&(identical(other.debugDetails, debugDetails) || other.debugDetails == debugDetails));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,query,region,debugDetails);
}

@override
String toString() {
    return 'PlacesState.error(message: $message, query: $query, region: $region, debugDetails: $debugDetails)';
}


}

/// @nodoc
abstract mixin class $PlacesErrorCopyWith<$Res> implements $PlacesStateCopyWith<$Res> {
  factory $PlacesErrorCopyWith(PlacesError value, $Res Function(PlacesError) _then) = _$PlacesErrorCopyWithImpl;
@useResult
$Res call({
 String message, String query, String region, String? debugDetails
});




}
/// @nodoc
class _$PlacesErrorCopyWithImpl<$Res>
    implements $PlacesErrorCopyWith<$Res> {
  _$PlacesErrorCopyWithImpl(this._self, this._then);

  final PlacesError _self;
  final $Res Function(PlacesError) _then;

/// Create a copy of PlacesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,Object? query = null,Object? region = null,Object? debugDetails = freezed,}) {
  return _then(PlacesError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,debugDetails: freezed == debugDetails ? _self.debugDetails : debugDetails // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
