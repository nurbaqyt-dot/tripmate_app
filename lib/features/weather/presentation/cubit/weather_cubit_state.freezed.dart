// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'weather_cubit_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WeatherCubitState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherCubitState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherCubitState()';
}


}

/// @nodoc
class $WeatherCubitStateCopyWith<$Res>  {
$WeatherCubitStateCopyWith(WeatherCubitState _, $Res Function(WeatherCubitState) __);
}


/// Adds pattern-matching-related methods to [WeatherCubitState].
extension WeatherCubitStatePatterns on WeatherCubitState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WeatherCubitInitial value)?  initial,TResult Function( WeatherCubitLoading value)?  loading,TResult Function( WeatherCubitLoaded value)?  loaded,TResult Function( WeatherCubitEmpty value)?  empty,TResult Function( WeatherCubitError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WeatherCubitInitial() when initial != null:
return initial(_that);case WeatherCubitLoading() when loading != null:
return loading(_that);case WeatherCubitLoaded() when loaded != null:
return loaded(_that);case WeatherCubitEmpty() when empty != null:
return empty(_that);case WeatherCubitError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WeatherCubitInitial value)  initial,required TResult Function( WeatherCubitLoading value)  loading,required TResult Function( WeatherCubitLoaded value)  loaded,required TResult Function( WeatherCubitEmpty value)  empty,required TResult Function( WeatherCubitError value)  error,}){
final _that = this;
switch (_that) {
case WeatherCubitInitial():
return initial(_that);case WeatherCubitLoading():
return loading(_that);case WeatherCubitLoaded():
return loaded(_that);case WeatherCubitEmpty():
return empty(_that);case WeatherCubitError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WeatherCubitInitial value)?  initial,TResult? Function( WeatherCubitLoading value)?  loading,TResult? Function( WeatherCubitLoaded value)?  loaded,TResult? Function( WeatherCubitEmpty value)?  empty,TResult? Function( WeatherCubitError value)?  error,}){
final _that = this;
switch (_that) {
case WeatherCubitInitial() when initial != null:
return initial(_that);case WeatherCubitLoading() when loading != null:
return loading(_that);case WeatherCubitLoaded() when loaded != null:
return loaded(_that);case WeatherCubitEmpty() when empty != null:
return empty(_that);case WeatherCubitError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( String city)?  loading,TResult Function( WeatherForecast forecast)?  loaded,TResult Function()?  empty,TResult Function( String message,  String? debugDetails,  WeatherLocationAction locationAction)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WeatherCubitInitial() when initial != null:
return initial();case WeatherCubitLoading() when loading != null:
return loading(_that.city);case WeatherCubitLoaded() when loaded != null:
return loaded(_that.forecast);case WeatherCubitEmpty() when empty != null:
return empty();case WeatherCubitError() when error != null:
return error(_that.message,_that.debugDetails,_that.locationAction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( String city)  loading,required TResult Function( WeatherForecast forecast)  loaded,required TResult Function()  empty,required TResult Function( String message,  String? debugDetails,  WeatherLocationAction locationAction)  error,}) {final _that = this;
switch (_that) {
case WeatherCubitInitial():
return initial();case WeatherCubitLoading():
return loading(_that.city);case WeatherCubitLoaded():
return loaded(_that.forecast);case WeatherCubitEmpty():
return empty();case WeatherCubitError():
return error(_that.message,_that.debugDetails,_that.locationAction);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( String city)?  loading,TResult? Function( WeatherForecast forecast)?  loaded,TResult? Function()?  empty,TResult? Function( String message,  String? debugDetails,  WeatherLocationAction locationAction)?  error,}) {final _that = this;
switch (_that) {
case WeatherCubitInitial() when initial != null:
return initial();case WeatherCubitLoading() when loading != null:
return loading(_that.city);case WeatherCubitLoaded() when loaded != null:
return loaded(_that.forecast);case WeatherCubitEmpty() when empty != null:
return empty();case WeatherCubitError() when error != null:
return error(_that.message,_that.debugDetails,_that.locationAction);case _:
  return null;

}
}

}

/// @nodoc


class WeatherCubitInitial implements WeatherCubitState {
  const WeatherCubitInitial();







@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherCubitInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherCubitState.initial()';
}


}




/// @nodoc


class WeatherCubitLoading implements WeatherCubitState {
  const WeatherCubitLoading(this.city);


 final  String city;

/// Create a copy of WeatherCubitState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherCubitLoadingCopyWith<WeatherCubitLoading> get copyWith => _$WeatherCubitLoadingCopyWithImpl<WeatherCubitLoading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherCubitLoading&&(identical(other.city, city) || other.city == city));
}


@override
int get hashCode {
    return Object.hash(runtimeType,city);
}

@override
String toString() {
    return 'WeatherCubitState.loading(city: $city)';
}


}

/// @nodoc
abstract mixin class $WeatherCubitLoadingCopyWith<$Res> implements $WeatherCubitStateCopyWith<$Res> {
  factory $WeatherCubitLoadingCopyWith(WeatherCubitLoading value, $Res Function(WeatherCubitLoading) _then) = _$WeatherCubitLoadingCopyWithImpl;
@useResult
$Res call({
 String city
});




}
/// @nodoc
class _$WeatherCubitLoadingCopyWithImpl<$Res>
    implements $WeatherCubitLoadingCopyWith<$Res> {
  _$WeatherCubitLoadingCopyWithImpl(this._self, this._then);

  final WeatherCubitLoading _self;
  final $Res Function(WeatherCubitLoading) _then;

/// Create a copy of WeatherCubitState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? city = null,}) {
  return _then(WeatherCubitLoading(
null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class WeatherCubitLoaded implements WeatherCubitState {
  const WeatherCubitLoaded(this.forecast);


 final  WeatherForecast forecast;

/// Create a copy of WeatherCubitState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherCubitLoadedCopyWith<WeatherCubitLoaded> get copyWith => _$WeatherCubitLoadedCopyWithImpl<WeatherCubitLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherCubitLoaded&&(identical(other.forecast, forecast) || other.forecast == forecast));
}


@override
int get hashCode {
    return Object.hash(runtimeType,forecast);
}

@override
String toString() {
    return 'WeatherCubitState.loaded(forecast: $forecast)';
}


}

/// @nodoc
abstract mixin class $WeatherCubitLoadedCopyWith<$Res> implements $WeatherCubitStateCopyWith<$Res> {
  factory $WeatherCubitLoadedCopyWith(WeatherCubitLoaded value, $Res Function(WeatherCubitLoaded) _then) = _$WeatherCubitLoadedCopyWithImpl;
@useResult
$Res call({
 WeatherForecast forecast
});


$WeatherForecastCopyWith<$Res> get forecast;

}
/// @nodoc
class _$WeatherCubitLoadedCopyWithImpl<$Res>
    implements $WeatherCubitLoadedCopyWith<$Res> {
  _$WeatherCubitLoadedCopyWithImpl(this._self, this._then);

  final WeatherCubitLoaded _self;
  final $Res Function(WeatherCubitLoaded) _then;

/// Create a copy of WeatherCubitState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? forecast = null,}) {
  return _then(WeatherCubitLoaded(
null == forecast ? _self.forecast : forecast // ignore: cast_nullable_to_non_nullable
as WeatherForecast,
  ));
}

/// Create a copy of WeatherCubitState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeatherForecastCopyWith<$Res> get forecast {

  return $WeatherForecastCopyWith<$Res>(_self.forecast, (value) {
    return _then(_self.copyWith(forecast: value));
  });
}
}

/// @nodoc


class WeatherCubitEmpty implements WeatherCubitState {
  const WeatherCubitEmpty();







@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherCubitEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WeatherCubitState.empty()';
}


}




/// @nodoc


class WeatherCubitError implements WeatherCubitState {
  const WeatherCubitError(this.message, {this.debugDetails, this.locationAction = WeatherLocationAction.none});


 final  String message;
 final  String? debugDetails;
@JsonKey() final  WeatherLocationAction locationAction;

/// Create a copy of WeatherCubitState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeatherCubitErrorCopyWith<WeatherCubitError> get copyWith => _$WeatherCubitErrorCopyWithImpl<WeatherCubitError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WeatherCubitError&&(identical(other.message, message) || other.message == message)&&(identical(other.debugDetails, debugDetails) || other.debugDetails == debugDetails)&&(identical(other.locationAction, locationAction) || other.locationAction == locationAction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,debugDetails,locationAction);
}

@override
String toString() {
    return 'WeatherCubitState.error(message: $message, debugDetails: $debugDetails, locationAction: $locationAction)';
}


}

/// @nodoc
abstract mixin class $WeatherCubitErrorCopyWith<$Res> implements $WeatherCubitStateCopyWith<$Res> {
  factory $WeatherCubitErrorCopyWith(WeatherCubitError value, $Res Function(WeatherCubitError) _then) = _$WeatherCubitErrorCopyWithImpl;
@useResult
$Res call({
 String message, String? debugDetails, WeatherLocationAction locationAction
});




}
/// @nodoc
class _$WeatherCubitErrorCopyWithImpl<$Res>
    implements $WeatherCubitErrorCopyWith<$Res> {
  _$WeatherCubitErrorCopyWithImpl(this._self, this._then);

  final WeatherCubitError _self;
  final $Res Function(WeatherCubitError) _then;

/// Create a copy of WeatherCubitState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,Object? debugDetails = freezed,Object? locationAction = null,}) {
  return _then(WeatherCubitError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,debugDetails: freezed == debugDetails ? _self.debugDetails : debugDetails // ignore: cast_nullable_to_non_nullable
as String?,locationAction: null == locationAction ? _self.locationAction : locationAction // ignore: cast_nullable_to_non_nullable
as WeatherLocationAction,
  ));
}


}

// dart format on
