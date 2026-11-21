import 'package:get_it/get_it.dart';

import '../storage/app_preferences.dart';
import '../storage/local_database.dart';
import '../../features/auth/data/datasources/local_auth_data_source.dart';
import '../../features/auth/data/datasources/firebase_auth_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/repositories/local_session_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/domain/session_repository.dart';
import '../../features/auth/domain/usecases/create_local_account.dart';
import '../../features/auth/domain/usecases/load_user_session.dart';
import '../../features/auth/domain/usecases/save_user_session.dart';
import '../../features/auth/domain/usecases/sign_in_local_account.dart';
import '../../features/auth/domain/usecases/restore_remote_session.dart';
import '../../features/auth/domain/usecases/sign_in_with_google.dart';
import '../../features/auth/domain/usecases/sign_out_remote.dart';
import '../../features/auth/presentation/user_provider.dart';
import '../../features/places/data/datasources/places_local_data_source.dart';
import '../../features/places/data/datasources/firestore_favorites_remote_data_source.dart';
import '../../features/places/data/datasources/places_remote_data_source.dart';
import '../../features/places/data/repositories/places_repository_impl.dart';
import '../../features/places/domain/places_repository.dart';
import '../../features/places/domain/usecases/get_favorite_places.dart';
import '../../features/places/domain/usecases/search_places.dart';
import '../../features/places/domain/usecases/set_place_favorite.dart';
import '../../features/places/presentation/bloc/places_bloc.dart';
import '../../features/places/presentation/places_provider.dart';
import '../../features/profile/presentation/settings_provider.dart';
import '../../features/trips/data/datasources/trips_local_data_source.dart';
import '../../features/trips/data/datasources/firestore_trips_remote_data_source.dart';
import '../../features/trips/data/repositories/trips_repository_impl.dart';
import '../../features/trips/data/trip_file_service.dart';
import '../../features/trips/domain/trips_repository.dart';
import '../../features/trips/domain/trip_backup_repository.dart';
import '../../features/trips/domain/usecases/delete_trip.dart';
import '../../features/trips/domain/usecases/export_trip_backup.dart';
import '../../features/trips/domain/usecases/import_trip_backup.dart';
import '../../features/trips/domain/usecases/list_trip_backups.dart';
import '../../features/trips/domain/usecases/merge_guest_trips.dart';
import '../../features/trips/domain/usecases/load_trips.dart';
import '../../features/trips/domain/usecases/replace_trips.dart';
import '../../features/trips/domain/usecases/save_trip.dart';
import '../../features/trips/presentation/trips_provider.dart';
import '../../features/weather/data/datasources/weather_location_data_source.dart';
import '../../features/weather/data/datasources/weather_remote_data_source.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../../features/weather/domain/usecases/get_weather_for_city.dart';
import '../../features/weather/domain/usecases/get_weather_for_coordinates.dart';
import '../../features/weather/domain/usecases/get_weather_for_current_location.dart';
import '../../features/weather/domain/usecases/open_weather_location_settings.dart';
import '../../features/weather/domain/weather_repository.dart';
import '../../features/weather/presentation/cubit/weather_cubit.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies({bool firebaseEnabled = false}) {
  getIt.registerLazySingleton<AppPreferences>(AppPreferences.new);
  getIt.registerLazySingleton<LocalDatabase>(
    createLocalDatabase,
    dispose: (database) => database.close(),
  );

  getIt.registerLazySingleton<PlacesRemoteDataSource>(
    PlacesRemoteDataSource.new,
    dispose: (source) => source.dispose(),
  );
  getIt.registerLazySingleton<PlacesLocalDataSource>(
    () => PlacesLocalDataSource(getIt<LocalDatabase>()),
  );
  getIt.registerLazySingleton<TripsLocalDataSource>(
    () => TripsLocalDataSource(getIt<LocalDatabase>()),
  );
  getIt.registerLazySingleton<LocalAuthDataSource>(
    () => LocalAuthDataSource(getIt<LocalDatabase>()),
  );
  if (firebaseEnabled) {
    getIt.registerLazySingleton<FirebaseAuthDataSource>(
      FirebaseAuthDataSource.new,
    );
    getIt.registerLazySingleton<FirestoreTripsRemoteDataSource>(
      FirestoreTripsRemoteDataSource.new,
    );
    getIt.registerLazySingleton<FirestoreFavoritesRemoteDataSource>(
      FirestoreFavoritesRemoteDataSource.new,
    );
  }
  getIt.registerLazySingleton<WeatherRemoteDataSource>(
    WeatherRemoteDataSource.new,
    dispose: (source) => source.dispose(),
  );
  getIt.registerLazySingleton<WeatherLocationDataSource>(
    GeolocatorWeatherLocationDataSource.new,
  );

  getIt.registerLazySingleton<PlacesRepository>(
    () => PlacesRepositoryImpl(
      remoteDataSource: getIt<PlacesRemoteDataSource>(),
      localDataSource: getIt<PlacesLocalDataSource>(),
      favoritesRemoteDataSource: firebaseEnabled
          ? getIt<FirestoreFavoritesRemoteDataSource>()
          : null,
    ),
  );
  getIt.registerLazySingleton<TripsRepository>(
    () => TripsRepositoryImpl(
      localDataSource: getIt<TripsLocalDataSource>(),
      preferences: getIt<AppPreferences>(),
      remoteDataSource: firebaseEnabled
          ? getIt<FirestoreTripsRemoteDataSource>()
          : null,
    ),
  );
  getIt.registerLazySingleton<TripBackupRepository>(TripFileService.new);
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      getIt<LocalAuthDataSource>(),
      remoteDataSource: firebaseEnabled
          ? getIt<FirebaseAuthDataSource>()
          : null,
    ),
  );
  getIt.registerLazySingleton<SessionRepository>(
    () => LocalSessionRepository(getIt<AppPreferences>()),
  );
  getIt.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(
      remoteDataSource: getIt<WeatherRemoteDataSource>(),
      locationDataSource: getIt<WeatherLocationDataSource>(),
    ),
  );

  getIt.registerFactory(() => SearchPlaces(getIt<PlacesRepository>()));
  getIt.registerFactory(() => GetFavoritePlaces(getIt<PlacesRepository>()));
  getIt.registerFactory(() => SetPlaceFavorite(getIt<PlacesRepository>()));
  getIt.registerFactory(() => LoadTrips(getIt<TripsRepository>()));
  getIt.registerFactory(() => SaveTrip(getIt<TripsRepository>()));
  getIt.registerFactory(() => DeleteTrip(getIt<TripsRepository>()));
  getIt.registerFactory(() => ReplaceTrips(getIt<TripsRepository>()));
  getIt.registerFactory(() => ExportTripBackup(getIt<TripBackupRepository>()));
  getIt.registerFactory(() => ListTripBackups(getIt<TripBackupRepository>()));
  getIt.registerFactory(() => ImportTripBackup(getIt<TripBackupRepository>()));
  getIt.registerFactory(() => MergeGuestTrips(getIt<TripsRepository>()));
  getIt.registerFactory(() => CreateLocalAccount(getIt<AuthRepository>()));
  getIt.registerFactory(() => SignInLocalAccount(getIt<AuthRepository>()));
  getIt.registerFactory(() => LoadUserSession(getIt<SessionRepository>()));
  getIt.registerFactory(() => RestoreRemoteSession(getIt<AuthRepository>()));
  getIt.registerFactory(() => SignInWithGoogle(getIt<AuthRepository>()));
  getIt.registerFactory(() => SignOutRemote(getIt<AuthRepository>()));
  getIt.registerFactory(() => SaveUserSession(getIt<SessionRepository>()));
  getIt.registerFactory(() => GetWeatherForCity(getIt<WeatherRepository>()));
  getIt.registerFactory(
    () => GetWeatherForCoordinates(getIt<WeatherRepository>()),
  );
  getIt.registerFactory(
    () => GetWeatherForCurrentLocation(getIt<WeatherRepository>()),
  );
  getIt.registerFactory(
    () => OpenWeatherLocationSettings(getIt<WeatherRepository>()),
  );

  getIt.registerFactory(
    () => PlacesProvider(
      searchPlaces: getIt<SearchPlaces>(),
      getFavoritePlaces: getIt<GetFavoritePlaces>(),
      setPlaceFavorite: getIt<SetPlaceFavorite>(),
    ),
  );
  getIt.registerFactory(() => PlacesBloc(searchPlaces: getIt<SearchPlaces>()));
  getIt.registerFactory(
    () => WeatherCubit(
      getWeatherForCity: getIt<GetWeatherForCity>(),
      getWeatherForCurrentLocation: getIt<GetWeatherForCurrentLocation>(),
      openLocationSettings: getIt<OpenWeatherLocationSettings>(),
    ),
  );
  getIt.registerFactory(
    () => TripsProvider(
      loadTrips: getIt<LoadTrips>(),
      saveTrip: getIt<SaveTrip>(),
      deleteTrip: getIt<DeleteTrip>(),
      replaceTrips: getIt<ReplaceTrips>(),
      exportTripBackup: getIt<ExportTripBackup>(),
      listTripBackups: getIt<ListTripBackups>(),
      importTripBackup: getIt<ImportTripBackup>(),
      mergeGuestTrips: getIt<MergeGuestTrips>(),
    ),
  );
  getIt.registerFactory(
    () => UserProvider(
      createAccount: getIt<CreateLocalAccount>(),
      signIn: getIt<SignInLocalAccount>(),
      loadSession: getIt<LoadUserSession>(),
      saveSession: getIt<SaveUserSession>(),
      restoreRemoteSession: getIt<RestoreRemoteSession>(),
      signInWithGoogle: getIt<SignInWithGoogle>(),
      signOutRemote: getIt<SignOutRemote>(),
    ),
  );
  getIt.registerFactory(() => SettingsProvider(getIt<AppPreferences>()));
}
