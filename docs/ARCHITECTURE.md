# Clean Architecture в TripMate

Архитектура разделяет правила приложения, способы хранения данных и интерфейс. Направление зависимостей идёт внутрь: `presentation` знает о use case-ах, `domain` задаёт интерфейсы репозиториев, а `data` реализует эти интерфейсы и работает с API и SQLite.

## Слои

```mermaid
flowchart TD
  UI[Экран и виджеты] --> State[Provider / BLoC / Cubit]
  State --> UC[Use case]
  UC --> RI[Repository interface · domain]
  RI -. реализация .-> REPO[Repository implementation · data]
  REPO --> Remote[Remote data source]
  REPO --> Local[Local data source]
  Remote --> API[REST Countries / Open-Meteo]
  Local --> DB[SQLite / preferences]
  DI[GetIt · composition root] -. создаёт зависимости .-> State
  DI -. создаёт зависимости .-> REPO
  DI -. создаёт зависимости .-> Remote
  DI -. создаёт зависимости .-> Local
```

| Слой | Что содержит | Примеры |
|---|---|---|
| `domain` | Сущности `Equatable`, интерфейсы репозиториев, ошибки домена и use case-ы | `Trip`, `Place`, `WeatherForecast`, `LoadTrips`, `SearchPlaces` |
| `data` | Модели ответов, источники данных и реализации интерфейсов | `PlaceModel`, `WeatherForecastModel`, `PlacesRemoteDataSource`, `TripsRepositoryImpl` |
| `presentation` | Состояние, экраны и взаимодействие с use case-ами | `TripsProvider`, `PlacesBloc`, `WeatherCubit`, `ExploreScreen` |
| `core/di` | Сборку приложения и регистрацию зависимостей в GetIt | `service_locator.dart` |

`main()` вызывает `configureDependencies()` один раз. GetIt создаёт долгоживущие API-клиенты, локальную базу, источники и репозитории; use case-ы и состояние экранов создаются фабриками. `app.dart` получает через locator только провайдеры верхнего уровня, а `AppRouter` создаёт состояние экранов Explore и Streams lab.

## Сценарий: Save trip

1. Пользователь нажимает Save в `NewTripScreen`; форма создаёт объект `Trip` и передаёт его в `TripsProvider.addTrip()`.
2. `TripsProvider` обновляет список для немедленного отображения и вызывает use case `SaveTrip`.
3. `SaveTrip` зависит от интерфейса `TripsRepository` из `domain`.
4. GetIt передал use case-у реализацию `TripsRepositoryImpl` из `data`.
5. Репозиторий вызывает `TripsLocalDataSource`, который обращается к контракту `LocalDatabase`.
6. На Android/iOS/macOS реализация SQLite сохраняет поездку и её пункты в транзакции. В web preview используется реализация в памяти.
7. Успешное завершение возвращается по цепочке. Provider уведомляет подписанные виджеты; при ошибке показывает сообщение о несохранённых изменениях.

```mermaid
sequenceDiagram
  actor User as Пользователь
  participant Screen as NewTripScreen
  participant State as TripsProvider
  participant UseCase as SaveTrip
  participant Repo as TripsRepositoryImpl
  participant Source as TripsLocalDataSource
  participant DB as LocalDatabase / SQLite
  User->>Screen: Save
  Screen->>State: addTrip(trip)
  State->>UseCase: call(trip)
  UseCase->>Repo: saveTrip(trip)
  Repo->>Source: saveTrip(trip)
  Source->>DB: сохранить поездку и пункты
  DB-->>Source: завершено
  Source-->>Repo: завершено
  Repo-->>UseCase: завершено
  UseCase-->>State: завершено
  State-->>Screen: уведомить слушателей
```

## Сценарий: поиск страны

`ExploreScreen` отправляет текст в `PlacesProvider`. Provider вызывает `SearchPlaces`; use case использует интерфейс `PlacesRepository`. `PlacesRepositoryImpl` обращается к удалённому источнику, преобразует ответ через `PlaceModel` и кэширует результат через локальный источник. При ошибке сети репозиторий пробует кэш и возвращает доменную `PlacesFailure`, которую Provider отображает как состояние Error. Экран Streams lab использует тот же use case через `PlacesBloc`.

## Сценарий: погода

`TripWeatherCard` вызывает методы `WeatherCubit`. Cubit использует `GetWeatherForCity` или `GetWeatherForCurrentLocation`. Реализация репозитория объединяет `WeatherRemoteDataSource` и `WeatherLocationDataSource`; модель `WeatherForecastModel` проверяет и переводит JSON Open-Meteo в сущность. В presentation нет импортов `http`, `sqflite` или `geolocator`.

## Auth и Trips

Auth разделён на `AuthRepository`/`SessionRepository`, use case-ы, локальный источник и `AuthRepositoryImpl`. Хеширование пароля выполняется в реализации репозитория; UI получает `AppUser` и доменную ошибку. Trips разделён на интерфейс, use case-ы, `TripsRepositoryImpl` и SQLite-источник. Экспорт, список резервных копий и импорт также доступны через backup use case-ы; экран Profile не создаёт file-сервис напрямую. `SettingsProvider` продолжает работать с `AppPreferences`, зарегистрированным в GetIt.

## Как проверить границу presentation

Из корня репозитория выполните:

```sh
grep -RInE 'package:(http|sqflite|cloud_firestore|firebase_auth|geolocator)' lib/features/*/presentation || true
```

Пустой результат означает, что presentation-файлы фич не импортируют сетевые, SQL, Firebase или геолокационные пакеты напрямую. Разрешённые импорты идут к use case-ам и доменным типам.

## Объяснение на защите за 3 минуты

«Сначала я выделил domain: сущности, интерфейсы репозиториев, ошибки и небольшие use case-ы. Этот слой не выбирает, откуда брать данные. В data находятся реализации репозиториев и источники. Для Places и Weather JSON сначала попадает в data-модель, а затем преобразуется в entity. SQLite и preferences также скрыты за локальными источниками.

В presentation остались экран и управление состоянием. Например, на Save экран вызывает TripsProvider, тот вызывает SaveTrip, use case обращается к интерфейсу TripsRepository, а GetIt предоставил реализацию TripsRepositoryImpl. Она передаёт данные в TripsLocalDataSource и SQLite. После записи результат возвращается к Provider, который уведомляет экран.

GetIt используется в composition root, чтобы собрать зависимости до запуска MaterialApp. Provider хранит состояние поездок и настроек, BLoC демонстрирует события поиска, а Cubit управляет погодой. Поэтому переход с REST на локальный JSON или с SQLite на Firestore можно сделать заменой data-реализации в DI, сохранив контракты и интерфейс пользователя».
