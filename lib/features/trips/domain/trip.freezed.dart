// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Trip {

 String get id; String get title; String get country; String get city; DateTime get startDate; DateTime get endDate; double get budget; String get coverId; String? get note; List<PackingItem> get packingItems;@JsonKey(fromJson: _placesFromJson, toJson: _placesToJson) List<Place> get places;
/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripCopyWith<Trip> get copyWith => _$TripCopyWithImpl<Trip>(this as Trip, _$identity);

  /// Serializes this Trip to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Trip;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Trip&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.endDate, _this.endDate) || other.endDate == _this.endDate)&&(identical(other.budget, _this.budget) || other.budget == _this.budget)&&(identical(other.coverId, _this.coverId) || other.coverId == _this.coverId)&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.packingItems, _this.packingItems)&&const DeepCollectionEquality().equals(other.places, _this.places));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Trip;
  return Object.hash(runtimeType,_this.id,_this.title,_this.country,_this.city,_this.startDate,_this.endDate,_this.budget,_this.coverId,_this.note,const DeepCollectionEquality().hash(_this.packingItems),const DeepCollectionEquality().hash(_this.places));
}

@override
String toString() {
  final _this = this as Trip;
  return 'Trip(id: ${_this.id}, title: ${_this.title}, country: ${_this.country}, city: ${_this.city}, startDate: ${_this.startDate}, endDate: ${_this.endDate}, budget: ${_this.budget}, coverId: ${_this.coverId}, note: ${_this.note}, packingItems: ${_this.packingItems}, places: ${_this.places})';
}


}

/// @nodoc
abstract mixin class $TripCopyWith<$Res>  {
  factory $TripCopyWith(Trip value, $Res Function(Trip) _then) = _$TripCopyWithImpl;
@useResult
$Res call({
 String id, String title, String country, String city, DateTime startDate, DateTime endDate, double budget, String coverId, String? note, List<PackingItem> packingItems,@JsonKey(fromJson: _placesFromJson, toJson: _placesToJson) List<Place> places
});




}
/// @nodoc
class _$TripCopyWithImpl<$Res>
    implements $TripCopyWith<$Res> {
  _$TripCopyWithImpl(this._self, this._then);

  final Trip _self;
  final $Res Function(Trip) _then;

/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? country = null,Object? city = null,Object? startDate = null,Object? endDate = null,Object? budget = null,Object? coverId = null,Object? note = freezed,Object? packingItems = null,Object? places = null,}) {
  return _then(Trip(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,budget: null == budget ? _self.budget : budget // ignore: cast_nullable_to_non_nullable
as double,coverId: null == coverId ? _self.coverId : coverId // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,packingItems: null == packingItems ? _self.packingItems : packingItems // ignore: cast_nullable_to_non_nullable
as List<PackingItem>,places: null == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,
  ));
}

}


/// Adds pattern-matching-related methods to [Trip].
extension TripPatterns on Trip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Trip value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Trip() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Trip value)  $default,){
final _that = this;
switch (_that) {
case _Trip():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Trip value)?  $default,){
final _that = this;
switch (_that) {
case _Trip() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String country,  String city,  DateTime startDate,  DateTime endDate,  double budget,  String coverId,  String? note,  List<PackingItem> packingItems, @JsonKey(fromJson: _placesFromJson, toJson: _placesToJson)  List<Place> places)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Trip() when $default != null:
return $default(_that.id,_that.title,_that.country,_that.city,_that.startDate,_that.endDate,_that.budget,_that.coverId,_that.note,_that.packingItems,_that.places);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String country,  String city,  DateTime startDate,  DateTime endDate,  double budget,  String coverId,  String? note,  List<PackingItem> packingItems, @JsonKey(fromJson: _placesFromJson, toJson: _placesToJson)  List<Place> places)  $default,) {final _that = this;
switch (_that) {
case _Trip():
return $default(_that.id,_that.title,_that.country,_that.city,_that.startDate,_that.endDate,_that.budget,_that.coverId,_that.note,_that.packingItems,_that.places);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String country,  String city,  DateTime startDate,  DateTime endDate,  double budget,  String coverId,  String? note,  List<PackingItem> packingItems, @JsonKey(fromJson: _placesFromJson, toJson: _placesToJson)  List<Place> places)?  $default,) {final _that = this;
switch (_that) {
case _Trip() when $default != null:
return $default(_that.id,_that.title,_that.country,_that.city,_that.startDate,_that.endDate,_that.budget,_that.coverId,_that.note,_that.packingItems,_that.places);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _Trip extends Trip {
  const _Trip({required this.id, required this.title, required this.country, required this.city, required this.startDate, required this.endDate, required this.budget, required this.coverId, this.note,  List<PackingItem> packingItems = const <PackingItem>[], @JsonKey(fromJson: _placesFromJson, toJson: _placesToJson)  List<Place> places = const <Place>[]}): _packingItems = packingItems,_places = places,super._();
  factory _Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);

@override final  String id;
@override final  String title;
@override final  String country;
@override final  String city;
@override final  DateTime startDate;
@override final  DateTime endDate;
@override final  double budget;
@override final  String coverId;
@override final  String? note;
 final  List<PackingItem> _packingItems;
@override@JsonKey() List<PackingItem> get packingItems {
  if (_packingItems is EqualUnmodifiableListView) return _packingItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_packingItems);
}

 final  List<Place> _places;
@override@JsonKey(fromJson: _placesFromJson, toJson: _placesToJson) List<Place> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}


/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripCopyWith<_Trip> get copyWith => __$TripCopyWithImpl<_Trip>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Trip&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.country, country) || other.country == country)&&(identical(other.city, city) || other.city == city)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.endDate, endDate) || other.endDate == endDate)&&(identical(other.budget, budget) || other.budget == budget)&&(identical(other.coverId, coverId) || other.coverId == coverId)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.packingItems, _packingItems)&&const DeepCollectionEquality().equals(other.places, _places));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,country,city,startDate,endDate,budget,coverId,note,const DeepCollectionEquality().hash(_packingItems),const DeepCollectionEquality().hash(_places));
}

@override
String toString() {
    return 'Trip(id: $id, title: $title, country: $country, city: $city, startDate: $startDate, endDate: $endDate, budget: $budget, coverId: $coverId, note: $note, packingItems: $packingItems, places: $places)';
}


}

/// @nodoc
abstract mixin class _$TripCopyWith<$Res> implements $TripCopyWith<$Res> {
  factory _$TripCopyWith(_Trip value, $Res Function(_Trip) _then) = __$TripCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String country, String city, DateTime startDate, DateTime endDate, double budget, String coverId, String? note, List<PackingItem> packingItems,@JsonKey(fromJson: _placesFromJson, toJson: _placesToJson) List<Place> places
});




}
/// @nodoc
class __$TripCopyWithImpl<$Res>
    implements _$TripCopyWith<$Res> {
  __$TripCopyWithImpl(this._self, this._then);

  final _Trip _self;
  final $Res Function(_Trip) _then;

/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? country = null,Object? city = null,Object? startDate = null,Object? endDate = null,Object? budget = null,Object? coverId = null,Object? note = freezed,Object? packingItems = null,Object? places = null,}) {
  return _then(_Trip(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,endDate: null == endDate ? _self.endDate : endDate // ignore: cast_nullable_to_non_nullable
as DateTime,budget: null == budget ? _self.budget : budget // ignore: cast_nullable_to_non_nullable
as double,coverId: null == coverId ? _self.coverId : coverId // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,packingItems: null == packingItems ? _self._packingItems : packingItems // ignore: cast_nullable_to_non_nullable
as List<PackingItem>,places: null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<Place>,
  ));
}


}

// dart format on
