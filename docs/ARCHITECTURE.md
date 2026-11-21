# Архитектура TripMate

TripMate разделяет экран, бизнес-правила и способы хранения данных. UI получает состояние через Riverpod; учебные экраны показывают Provider, BLoC и Cubit. Domain не зависит от Flutter-плагинов и сетевых клиентов.

## Слои и направление данных

```mermaid
flowchart LR
  Screen[Экран Flutter] --> Riverpod[Riverpod state]
  Riverpod --> UseCase[Use case]
  UseCase --> Contract[Интерфейс repository · domain]
  Contract -. реализация .-> Repository[Repository · data]
  Repository --> Local[SQLite / preferences]
  Repository --> Cloud[Firestore / Firebase Auth]
  Repository --> API[REST Countries / Open-Meteo]
  DI[GetIt · composition root] -. собирает .-> Riverpod
  DI -. собирает .-> Repository
  DI -. собирает .-> Local
  DI -. собирает .-> Cloud
```

| Слой | Содержимое TripMate |
|---|---|
| `domain` | `Trip`, `PackingItem`, `Place`, `WeatherForecast`, repository-интерфейсы, ошибки и use case-ы |
| `data` | REST/Weather/Firebase data source, SQLite data source, модели JSON, реализации repository |
| `presentation` | экран, Riverpod state, BLoC/Cubit, формы и виджеты; нет прямых HTTP/SQL/Firebase вызовов |
| `core/di` | GetIt composition root; регистрирует data source, repository и use case до запуска MaterialApp |

`core/state/app_providers.dart` — точка доступа экранов к состоянию Riverpod. Riverpod владеет временем жизни основных контроллеров и наблюдает только нужные значения через `select`. `provider` оставлен для учебного счётчика State lab. BLoC управляет событийным поиском Places, Cubit — загрузкой Weather. GetIt отвечает за сборку зависимостей, а не за состояние экрана.

## Сценарий Save trip

1. `NewTripScreen` проверяет форму и возвращает иммутабельный `Trip` по маршруту.
2. `TripHomeScreen` вызывает `TripsProvider.addTrip`; Riverpod уведомляет экран и передаёт запись use case-у `SaveTrip`.
3. Use case зависит только от `TripsRepository` из domain.
4. `TripsRepositoryImpl` выбирает источник по режиму: Guest или локальный аккаунт использует `TripsLocalDataSource`; Firebase-пользователь — `FirestoreTripsRemoteDataSource`.
5. Локальная реализация сохраняет Trip и packing items транзакцией в SQLite. Удалённая реализация записывает поездку в `users/{uid}/trips/{tripId}`, а пункты списка — во вложенную `packingItems`.
6. Результат возвращается через repository и use case. Riverpod подписанные экраны показывают обновлённый список. Сбой записи отображается сообщением состояния.

```mermaid
sequenceDiagram
  actor User as Пользователь
  participant UI as NewTripScreen
  participant State as Riverpod / TripsProvider
  participant UC as SaveTrip
  participant Repo as TripsRepositoryImpl
  participant Source as SQLite или Firestore source
  User->>UI: Create trip
  UI->>State: addTrip(trip)
  State->>UC: call(trip)
  UC->>Repo: saveTrip(trip)
  Repo->>Source: сохранить Trip и packing items
  Source-->>Repo: завершено
  Repo-->>UC: завершено
  UC-->>State: завершено
  State-->>UI: уведомить слушателей
```

## Auth и синхронизация

`FirebaseAuthDataSource` — единственная часть, которая импортирует Firebase Auth, Cloud Firestore и Google Sign-In. `AuthRepositoryImpl` использует удалённый источник, когда Firebase запущен с локальными platform options. Без конфигурации приложение остаётся в автономном режиме: локальная регистрация и Guest работают на устройстве, а Continue with Google показывает, где настроить Firebase.

После смены аккаунта `AuthScreen` перечитывает поездки и избранное через те же repository. Поэтому список не показывает кеш предыдущего пользователя. Firestore scope всегда строится по UID из текущего `FirebaseAuth.currentUser`; правила в корне репозитория дополнительно проверяют владельца каждого пути.

Если пользователь явно входит из активного Guest-сеанса, `AuthScreen` сначала сохраняет снимки локальных поездок и избранных стран. `MergeGuestTrips` добавляет поездки с ещё не занятыми ID, а `PlacesProvider.syncGuestFavorites` — страны, которых ещё нет по имени. Совпавшие облачные документы остаются прежними. При ошибке частичного upload вход продолжается, исходные локальные записи сохраняются, а повторная попытка пропускает уже синхронизированные элементы.

## Places и Weather

Explore вызывает `SearchPlaces` и `GetFavoritePlaces`. `PlacesRepositoryImpl` преобразует REST Countries v5 через `PlaceModel`, кеширует ответ в SQLite и при сетевой ошибке пробует кеш. Пустой API key включает демонстрационные страны. Избранное хранится локально в Guest или в `users/{uid}/favorites` для Firebase-пользователя.

`PlacesBloc` показывает цикл `PlacesQueryChanged` / `PlacesRegionSelected` → Loading → Loaded / Empty / Error. `WeatherCubit` вызывает `GetWeatherForCity` или `GetWeatherForCurrentLocation`; repository объединяет Open-Meteo и data source геолокации. В экране поездки город и страна берутся из самой поездки.

## Пакеты по этапам курса

- Блоки 6–7: `intl`, `uuid`, `http`, `json_annotation`, `json_serializable`, `build_runner`.
- Блоки 8–9: `provider`, `path`, `path_provider`, `shared_preferences`, `sqflite`.
- Блоки 10–12: `geolocator`, `bloc`, `flutter_bloc`, `equatable`, `get_it`.
- Блок 13–14: `webview_flutter`, `freezed`, `freezed_annotation`.
- Блоки 16–18: `mocktail`, `integration_test`, `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`.
- Финал: `firebase_core`, `firebase_auth`, `cloud_firestore`, `google_sign_in`.

## Проверка границы presentation

```sh
grep -RInE 'package:(http|sqflite|cloud_firestore|firebase_auth|geolocator)' lib/features/*/presentation || true
```

Успешный результат — пустой вывод. Генерируемые файлы `*.g.dart`, `*.freezed.dart` хранятся в репозитории: сборка использует их напрямую, а после изменения моделей обновляются `dart run build_runner build`.

## Скрипт объяснения на защите — 3 минуты

«Сначала я разделил проект на domain, data и presentation. Модель поездки не знает, где лежит база. Экран вызывает Riverpod controller, который передаёт действие use case-у. Use case зависит от repository-интерфейса, а GetIt выбирает конкретную реализацию до запуска приложения.

Для Guest данные остаются в SQLite. Если включён Firebase и пользователь вошёл в аккаунт, тот же repository переключает поездки и избранные страны на Firestore. UID берётся только из Firebase Auth, а правила Firestore разрешают доступ только владельцу. Firebase-код скрыт в data source, поэтому экран деталей не импортирует Firebase.

Погода и страны показывают два учебных стиля потокового состояния. PlacesBloc реагирует на события поиска и регионов. WeatherCubit запускает прогноз по названию города или геопозиции. Riverpod хранит общее состояние приложения и слушает только нужные поля. GetIt используется для зависимостей, не для UI-состояния. В State lab рядом показаны setState, InheritedWidget, Provider, BLoC/Cubit и Riverpod».
