// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_forecast.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeatherForecast {

 String get city; String get country; double get latitude; double get longitude; String get timezone; String get currentTime; double get temperatureC; double get pressureHpa; double get precipitationMm; double get windSpeedKmh; int get weatherCode; List<WeatherDay> get days;
/// Create a copy of WeatherForecast
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherForecastCopyWith<WeatherForecast> get copyWith => _$WeatherForecastCopyWithImpl<WeatherForecast>(this as WeatherForecast, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WeatherForecast;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherForecast&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.currentTime, _this.currentTime) || other.currentTime == _this.currentTime)&&(identical(other.temperatureC, _this.temperatureC) || other.temperatureC == _this.temperatureC)&&(identical(other.pressureHpa, _this.pressureHpa) || other.pressureHpa == _this.pressureHpa)&&(identical(other.precipitationMm, _this.precipitationMm) || other.precipitationMm == _this.precipitationMm)&&(identical(other.windSpeedKmh, _this.windSpeedKmh) || other.windSpeedKmh == _this.windSpeedKmh)&&(identical(other.weatherCode, _this.weatherCode) || other.weatherCode == _this.weatherCode)&&const DeepCollectionEquality().equals(other.days, _this.days));
}


@override
int get hashCode {
  final _this = this as WeatherForecast;
  return Object.hash(runtimeType,_this.city,_this.country,_this.latitude,_this.longitude,_this.timezone,_this.currentTime,_this.temperatureC,_this.pressureHpa,_this.precipitationMm,_this.windSpeedKmh,_this.weatherCode,const DeepCollectionEquality().hash(_this.days));
}

@override
String toString() {
  final _this = this as WeatherForecast;
  return 'WeatherForecast(city: ${_this.city}, country: ${_this.country}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, timezone: ${_this.timezone}, currentTime: ${_this.currentTime}, temperatureC: ${_this.temperatureC}, pressureHpa: ${_this.pressureHpa}, precipitationMm: ${_this.precipitationMm}, windSpeedKmh: ${_this.windSpeedKmh}, weatherCode: ${_this.weatherCode}, days: ${_this.days})';
}


}

/// @nodoc
abstract mixin class $WeatherForecastCopyWith<$Res>  {
  factory $WeatherForecastCopyWith(WeatherForecast value, $Res Function(WeatherForecast) _then) = _$WeatherForecastCopyWithImpl;
@useResult
$Res call({
 String city, String country, double latitude, double longitude, String timezone, String currentTime, double temperatureC, double pressureHpa, double precipitationMm, double windSpeedKmh, int weatherCode, List<WeatherDay> days
});




}
/// @nodoc
class _$WeatherForecastCopyWithImpl<$Res>
    implements $WeatherForecastCopyWith<$Res> {
  _$WeatherForecastCopyWithImpl(this._self, this._then);

  final WeatherForecast _self;
  final $Res Function(WeatherForecast) _then;

/// Create a copy of WeatherForecast
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? city = null,Object? country = null,Object? latitude = null,Object? longitude = null,Object? timezone = null,Object? currentTime = null,Object? temperatureC = null,Object? pressureHpa = null,Object? precipitationMm = null,Object? windSpeedKmh = null,Object? weatherCode = null,Object? days = null,}) {
  return _then(WeatherForecast(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,currentTime: null == currentTime ? _self.currentTime : currentTime // ignore: cast_nullable_to_non_nullable
as String,temperatureC: null == temperatureC ? _self.temperatureC : temperatureC // ignore: cast_nullable_to_non_nullable
as double,pressureHpa: null == pressureHpa ? _self.pressureHpa : pressureHpa // ignore: cast_nullable_to_non_nullable
as double,precipitationMm: null == precipitationMm ? _self.precipitationMm : precipitationMm // ignore: cast_nullable_to_non_nullable
as double,windSpeedKmh: null == windSpeedKmh ? _self.windSpeedKmh : windSpeedKmh // ignore: cast_nullable_to_non_nullable
as double,weatherCode: null == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<WeatherDay>,
  ));
}

}


/// Adds pattern-matching-related methods to [WeatherForecast].
extension WeatherForecastPatterns on WeatherForecast {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeatherForecast value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeatherForecast() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeatherForecast value)  $default,){
final _that = this;
switch (_that) {
case _WeatherForecast():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeatherForecast value)?  $default,){
final _that = this;
switch (_that) {
case _WeatherForecast() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String city,  String country,  double latitude,  double longitude,  String timezone,  String currentTime,  double temperatureC,  double pressureHpa,  double precipitationMm,  double windSpeedKmh,  int weatherCode,  List<WeatherDay> days)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeatherForecast() when $default != null:
return $default(_that.city,_that.country,_that.latitude,_that.longitude,_that.timezone,_that.currentTime,_that.temperatureC,_that.pressureHpa,_that.precipitationMm,_that.windSpeedKmh,_that.weatherCode,_that.days);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String city,  String country,  double latitude,  double longitude,  String timezone,  String currentTime,  double temperatureC,  double pressureHpa,  double precipitationMm,  double windSpeedKmh,  int weatherCode,  List<WeatherDay> days)  $default,) {final _that = this;
switch (_that) {
case _WeatherForecast():
return $default(_that.city,_that.country,_that.latitude,_that.longitude,_that.timezone,_that.currentTime,_that.temperatureC,_that.pressureHpa,_that.precipitationMm,_that.windSpeedKmh,_that.weatherCode,_that.days);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String city,  String country,  double latitude,  double longitude,  String timezone,  String currentTime,  double temperatureC,  double pressureHpa,  double precipitationMm,  double windSpeedKmh,  int weatherCode,  List<WeatherDay> days)?  $default,) {final _that = this;
switch (_that) {
case _WeatherForecast() when $default != null:
return $default(_that.city,_that.country,_that.latitude,_that.longitude,_that.timezone,_that.currentTime,_that.temperatureC,_that.pressureHpa,_that.precipitationMm,_that.windSpeedKmh,_that.weatherCode,_that.days);case _:
  return null;

}
}

}

/// @nodoc


class _WeatherForecast extends WeatherForecast {
  const _WeatherForecast({required this.city, required this.country, required this.latitude, required this.longitude, required this.timezone, required this.currentTime, required this.temperatureC, required this.pressureHpa, required this.precipitationMm, required this.windSpeedKmh, required this.weatherCode, required  List<WeatherDay> days}): _days = days,super._();


@override final  String city;
@override final  String country;
@override final  double latitude;
@override final  double longitude;
@override final  String timezone;
@override final  String currentTime;
@override final  double temperatureC;
@override final  double pressureHpa;
@override final  double precipitationMm;
@override final  double windSpeedKmh;
@override final  int weatherCode;
 final  List<WeatherDay> _days;
@override List<WeatherDay> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}


/// Create a copy of WeatherForecast
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeatherForecastCopyWith<_WeatherForecast> get copyWith => __$WeatherForecastCopyWithImpl<_WeatherForecast>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeatherForecast&&(identical(other.city, city) || other.city == city)&&(identical(other.country, country) || other.country == country)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.currentTime, currentTime) || other.currentTime == currentTime)&&(identical(other.temperatureC, temperatureC) || other.temperatureC == temperatureC)&&(identical(other.pressureHpa, pressureHpa) || other.pressureHpa == pressureHpa)&&(identical(other.precipitationMm, precipitationMm) || other.precipitationMm == precipitationMm)&&(identical(other.windSpeedKmh, windSpeedKmh) || other.windSpeedKmh == windSpeedKmh)&&(identical(other.weatherCode, weatherCode) || other.weatherCode == weatherCode)&&const DeepCollectionEquality().equals(other.days, _days));
}


@override
int get hashCode {
    return Object.hash(runtimeType,city,country,latitude,longitude,timezone,currentTime,temperatureC,pressureHpa,precipitationMm,windSpeedKmh,weatherCode,const DeepCollectionEquality().hash(_days));
}

@override
String toString() {
    return 'WeatherForecast(city: $city, country: $country, latitude: $latitude, longitude: $longitude, timezone: $timezone, currentTime: $currentTime, temperatureC: $temperatureC, pressureHpa: $pressureHpa, precipitationMm: $precipitationMm, windSpeedKmh: $windSpeedKmh, weatherCode: $weatherCode, days: $days)';
}


}

/// @nodoc
abstract mixin class _$WeatherForecastCopyWith<$Res> implements $WeatherForecastCopyWith<$Res> {
  factory _$WeatherForecastCopyWith(_WeatherForecast value, $Res Function(_WeatherForecast) _then) = __$WeatherForecastCopyWithImpl;
@override @useResult
$Res call({
 String city, String country, double latitude, double longitude, String timezone, String currentTime, double temperatureC, double pressureHpa, double precipitationMm, double windSpeedKmh, int weatherCode, List<WeatherDay> days
});




}
/// @nodoc
class __$WeatherForecastCopyWithImpl<$Res>
    implements _$WeatherForecastCopyWith<$Res> {
  __$WeatherForecastCopyWithImpl(this._self, this._then);

  final _WeatherForecast _self;
  final $Res Function(_WeatherForecast) _then;

/// Create a copy of WeatherForecast
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? city = null,Object? country = null,Object? latitude = null,Object? longitude = null,Object? timezone = null,Object? currentTime = null,Object? temperatureC = null,Object? pressureHpa = null,Object? precipitationMm = null,Object? windSpeedKmh = null,Object? weatherCode = null,Object? days = null,}) {
  return _then(_WeatherForecast(
city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,currentTime: null == currentTime ? _self.currentTime : currentTime // ignore: cast_nullable_to_non_nullable
as String,temperatureC: null == temperatureC ? _self.temperatureC : temperatureC // ignore: cast_nullable_to_non_nullable
as double,pressureHpa: null == pressureHpa ? _self.pressureHpa : pressureHpa // ignore: cast_nullable_to_non_nullable
as double,precipitationMm: null == precipitationMm ? _self.precipitationMm : precipitationMm // ignore: cast_nullable_to_non_nullable
as double,windSpeedKmh: null == windSpeedKmh ? _self.windSpeedKmh : windSpeedKmh // ignore: cast_nullable_to_non_nullable
as double,weatherCode: null == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<WeatherDay>,
  ));
}


}

/// @nodoc
mixin _$WeatherDay {

/// ISO date returned in the forecast location's timezone.
 String get date; int get weatherCode; double get highC; double get lowC; double get precipitationMm;
/// Create a copy of WeatherDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherDayCopyWith<WeatherDay> get copyWith => _$WeatherDayCopyWithImpl<WeatherDay>(this as WeatherDay, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WeatherDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherDay&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.weatherCode, _this.weatherCode) || other.weatherCode == _this.weatherCode)&&(identical(other.highC, _this.highC) || other.highC == _this.highC)&&(identical(other.lowC, _this.lowC) || other.lowC == _this.lowC)&&(identical(other.precipitationMm, _this.precipitationMm) || other.precipitationMm == _this.precipitationMm));
}


@override
int get hashCode {
  final _this = this as WeatherDay;
  return Object.hash(runtimeType,_this.date,_this.weatherCode,_this.highC,_this.lowC,_this.precipitationMm);
}

@override
String toString() {
  final _this = this as WeatherDay;
  return 'WeatherDay(date: ${_this.date}, weatherCode: ${_this.weatherCode}, highC: ${_this.highC}, lowC: ${_this.lowC}, precipitationMm: ${_this.precipitationMm})';
}


}

/// @nodoc
abstract mixin class $WeatherDayCopyWith<$Res>  {
  factory $WeatherDayCopyWith(WeatherDay value, $Res Function(WeatherDay) _then) = _$WeatherDayCopyWithImpl;
@useResult
$Res call({
 String date, int weatherCode, double highC, double lowC, double precipitationMm
});




}
/// @nodoc
class _$WeatherDayCopyWithImpl<$Res>
    implements $WeatherDayCopyWith<$Res> {
  _$WeatherDayCopyWithImpl(this._self, this._then);

  final WeatherDay _self;
  final $Res Function(WeatherDay) _then;

/// Create a copy of WeatherDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? weatherCode = null,Object? highC = null,Object? lowC = null,Object? precipitationMm = null,}) {
  return _then(WeatherDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,weatherCode: null == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as int,highC: null == highC ? _self.highC : highC // ignore: cast_nullable_to_non_nullable
as double,lowC: null == lowC ? _self.lowC : lowC // ignore: cast_nullable_to_non_nullable
as double,precipitationMm: null == precipitationMm ? _self.precipitationMm : precipitationMm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [WeatherDay].
extension WeatherDayPatterns on WeatherDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeatherDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeatherDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeatherDay value)  $default,){
final _that = this;
switch (_that) {
case _WeatherDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeatherDay value)?  $default,){
final _that = this;
switch (_that) {
case _WeatherDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  int weatherCode,  double highC,  double lowC,  double precipitationMm)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeatherDay() when $default != null:
return $default(_that.date,_that.weatherCode,_that.highC,_that.lowC,_that.precipitationMm);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  int weatherCode,  double highC,  double lowC,  double precipitationMm)  $default,) {final _that = this;
switch (_that) {
case _WeatherDay():
return $default(_that.date,_that.weatherCode,_that.highC,_that.lowC,_that.precipitationMm);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  int weatherCode,  double highC,  double lowC,  double precipitationMm)?  $default,) {final _that = this;
switch (_that) {
case _WeatherDay() when $default != null:
return $default(_that.date,_that.weatherCode,_that.highC,_that.lowC,_that.precipitationMm);case _:
  return null;

}
}

}

/// @nodoc


class _WeatherDay implements WeatherDay {
  const _WeatherDay({required this.date, required this.weatherCode, required this.highC, required this.lowC, required this.precipitationMm});


/// ISO date returned in the forecast location's timezone.
@override final  String date;
@override final  int weatherCode;
@override final  double highC;
@override final  double lowC;
@override final  double precipitationMm;

/// Create a copy of WeatherDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeatherDayCopyWith<_WeatherDay> get copyWith => __$WeatherDayCopyWithImpl<_WeatherDay>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeatherDay&&(identical(other.date, date) || other.date == date)&&(identical(other.weatherCode, weatherCode) || other.weatherCode == weatherCode)&&(identical(other.highC, highC) || other.highC == highC)&&(identical(other.lowC, lowC) || other.lowC == lowC)&&(identical(other.precipitationMm, precipitationMm) || other.precipitationMm == precipitationMm));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date,weatherCode,highC,lowC,precipitationMm);
}

@override
String toString() {
    return 'WeatherDay(date: $date, weatherCode: $weatherCode, highC: $highC, lowC: $lowC, precipitationMm: $precipitationMm)';
}


}

/// @nodoc
abstract mixin class _$WeatherDayCopyWith<$Res> implements $WeatherDayCopyWith<$Res> {
  factory _$WeatherDayCopyWith(_WeatherDay value, $Res Function(_WeatherDay) _then) = __$WeatherDayCopyWithImpl;
@override @useResult
$Res call({
 String date, int weatherCode, double highC, double lowC, double precipitationMm
});




}
/// @nodoc
class __$WeatherDayCopyWithImpl<$Res>
    implements _$WeatherDayCopyWith<$Res> {
  __$WeatherDayCopyWithImpl(this._self, this._then);

  final _WeatherDay _self;
  final $Res Function(_WeatherDay) _then;

/// Create a copy of WeatherDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? weatherCode = null,Object? highC = null,Object? lowC = null,Object? precipitationMm = null,}) {
  return _then(_WeatherDay(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,weatherCode: null == weatherCode ? _self.weatherCode : weatherCode // ignore: cast_nullable_to_non_nullable
as int,highC: null == highC ? _self.highC : highC // ignore: cast_nullable_to_non_nullable
as double,lowC: null == lowC ? _self.lowC : lowC // ignore: cast_nullable_to_non_nullable
as double,precipitationMm: null == precipitationMm ? _self.precipitationMm : precipitationMm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
