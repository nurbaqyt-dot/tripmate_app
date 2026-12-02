# TripMate

TripMate — планировщик путешествий с фото-обложками, поездками, бюджетом, чек-листом, странами для посещения, погодой, документами и синхронизацией Firebase. Интерфейс приложения на английском, проектная документация на русском.

## Скриншот

<div align="center">
  <img src="Снимок экрана — 2026-12-02 в 13.04.36.png" alt="TripMate: список поездок" width="280"/>
</div>

## Версии и запуск

- Flutter **3.47.9 stable**, Dart **3.13.7**.
- Android application ID и iOS bundle ID: `com.tripmate.app`.
- Без Firebase-конфигурации приложение запускается автономно: Guest, локальные аккаунты, SQLite, настройки и демонстрационные данные. SQLite используется Android/iOS/macOS; Windows/Linux применяют память, Web предназначен для предпросмотра.

```sh
flutter pub get
dart run build_runner build
flutter run
```

Проверки:

```sh
dart format --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
```

Unit/widget тесты проверяют валидацию, модели, use case, форму поездки и состояние кнопки. Интеграционный сценарий находится в `integration_test/guest_trip_flow_test.dart`:

```sh
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/guest_trip_flow_test.dart -d <deviceId>
```

Команда проверки, что presentation не импортирует HTTP/SQLite/Firebase/геолокацию:

```sh
grep -RInE 'package:(http|sqflite|cloud_firestore|firebase_auth|geolocator)' lib/features/*/presentation || true
```

Сгенерированные `*.g.dart` и `*.freezed.dart` включены в репозиторий; повторно запустите build_runner после изменения исходных моделей или provider-ов.

## Пакеты по блокам курса

Зафиксированные версии из `pubspec.lock` для Flutter 3.47.9 / Dart 3.13.7:

| Блок | Пакеты |
|---|---|
| 6 — даты и ID | `intl 0.20.3` (локальный `trip_utils`), `uuid 4.6.0` |
| 7 — HTTP и JSON | `http 1.6.0`, `json_annotation 4.12.0`, `json_serializable 6.15.2`, `build_runner 2.17.1` |
| 8 — Provider | `provider 6.1.5+1` |
| 9 — хранение | `path 1.9.1`, `path_provider 2.1.6`, `shared_preferences 2.5.6`, `sqflite 2.4.6` |
| 10 — геолокация | `geolocator 14.1.2` |
| 11 — BLoC/Cubit | `flutter_bloc 8.1.6`, `bloc 8.1.4`, `equatable 2.1.0` |
| 12 — DI | `get_it 9.3.0` |
| 13 — WebView | `webview_flutter 4.14.1` |
| 14 — Freezed | `freezed_annotation 3.1.0`, `freezed 4.0.3` |
| 16 — тесты | `mocktail 1.0.5`, `integration_test` и `flutter_test` (Flutter SDK) |
| 17 — Riverpod | `flutter_riverpod 3.5.0`, `riverpod_annotation 4.0.8`, `riverpod_generator 4.0.10` |
| 19 — Firebase | `firebase_core 5.2.0`, `firebase_auth 7.1.0`, `cloud_firestore 7.2.0`, `google_sign_in 7.2.0` |

Дополнительные runtime-пакеты курса не добавлялись. `ScopedModel` пропущен как устаревший подход; его учебную роль поясняют State lab и README.

## Возможности

- Onboarding, email/password auth, Google sign-in при подключённом Firebase и Continue as guest.
- CRUD поездок; фильтры, поиск, сортировка, pull-to-refresh и Undo удаления.
- Чек-лист с категориями, созданием, отметкой, редактированием, удалением, сортировкой и сохранением порядка.
- Explore: поиск стран REST Countries v5, регионы, избранное и добавление страны в поездку.
- Open-Meteo: погода по городу, поездке и местоположению, недельный прогноз и повтор запроса.
- Documents: WebView со ссылками Visa/Tickets/Maps и локальным HTML, который передаёт действие через JavaScript-канал.
- Profile: тема, валюта USD/EUR/KZT, JSON preview/copy/export/import и состояние аккаунта.
- State lab, Streams lab, Keys lab, адаптивный интерфейс, светлая/тёмная тема, reduced motion, launcher icon и нативный splash.

Демо-поездки показываются при первой установке и удаляются обычным CRUD. Без ключа REST Countries Explore объясняет, что показывает sample data. Фото Picsum имеют цветовой fallback, поэтому сетевые картинки не блокируют Guest сценарий.

## Архитектура

```text
lib/
  app.dart, main.dart
  core/                 темы, маршруты, DI, состояние, storage, виджеты
  features/
    auth/               domain, local/Firebase data sources, presentation
    trips/              domain, SQLite/Firestore, поездки и чек-лист
    places/             REST Countries, избранное и поиск
    weather/            Open-Meteo, геолокация, WeatherCubit
    documents/           WebView и JavaScript bridge
    profile/             настройки, backup и учебные лаборатории
packages/trip_utils/    локальное форматирование intl
assets/                 HTML checklist и брендовая иконка
fonts/                  Bricolage Grotesque, Instrument Sans и OFL
test/                    unit и widget тесты
integration_test/        Guest → trip → checklist сценарий
docs/                    спецификации, QA, чек-листы, архитектура и demo
firestore.rules          правила владельца документов
```

Экран обращается к состоянию Riverpod, state вызывает use case, use case зависит от repository-интерфейса, а repository выбирает data source. Presentation не импортирует HTTP, SQLite или Firebase. GetIt собирает источники, repository, use case-ы и BLoC/Cubit. Riverpod управляет общим состоянием и показывает `select`, `family`, `autoDispose`, Future/Stream providers, observer и code generation. Provider остаётся в State lab для раннего блока; PlacesBloc и WeatherCubit показывают потоковый подход.

`TripsRepositoryImpl` использует Firestore для активного Firebase-пользователя и SQLite для Guest/локального режима. При явном входе Guest-поездки и избранные страны объединяются с облаком по ID/названию; существующие cloud записи не перезаписываются. При ошибке синхронизации локальная копия остаётся на устройстве. Подробный путь Save trip: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Три примера изменения по ТЗ: [docs/CHANGE_REQUESTS.md](docs/CHANGE_REQUESTS.md).

## Локальные данные

SQLite `tripmate_local.db`, схема **v4**: `trips`, `packing_items`, `favorites`, `places_cache`, `local_accounts`. Поездка и её список вещей сохраняются в транзакции. Guest и локальная учебная сессия переживают перезапуск; настройки хранятся через `SharedPreferencesAsync`. JSON backup сохраняется в Documents. Salted SHA-256 пароль локального учебного аккаунта не заменяет production-аутентификацию; для облачного входа используется Firebase Auth.

Схема и миграции: [docs/LOCAL_STORAGE.md](docs/LOCAL_STORAGE.md).

## API

**REST Countries v5.** Актуальный формат и endpoint-ы: [официальная документация](https://restcountries.com/docs/countries). Для полного поиска создайте API key на [restcountries.com](https://restcountries.com), скопируйте `lib/core/config/api_keys.example.dart` в игнорируемый файл `lib/core/config/api_keys.dart` и заполните ключ. Без ключа используется локальный список стран.

**Open-Meteo.** Погода и геокодирование не требуют ключа. Перед изменением параметров запроса сверяйтесь с [Forecast API](https://open-meteo.com/en/docs) и [Geocoding API](https://open-meteo.com/en/docs/geocoding-api). Платформенные разрешения и ручная проверка: [docs/WEATHER.md](docs/WEATHER.md).

## Firebase, Google Sign-In и Firestore

Создайте Firebase project, Android приложение `com.tripmate.app` и iOS приложение `com.tripmate.app`. Включите Email/Password и Google в Authentication. Конфиги и секреты не хранятся в Git: `.gitignore` исключает локальные dart-defines, `google-services.json`, `GoogleService-Info.plist`, keystore и `key.properties`.

1. Скопируйте `lib/core/config/firebase_options.example.json` в `lib/core/config/firebase_options.android.local.json` или `firebase_options.ios.local.json`.
2. Впишите API key, platform-specific Firebase app ID, sender ID, project ID, bucket и Google Web/iOS OAuth client IDs.
3. Скачайте `google-services.json` в `android/app/`. Получите SHA-1 и SHA-256 debug/release fingerprints (`cd android && ./gradlew signingReport`), добавьте их в Firebase Android app и обновите конфиг.
4. Добавьте `GoogleService-Info.plist` в Runner target в Xcode и замените `REPLACE_WITH_REVERSED_CLIENT_ID` в `ios/Runner/Info.plist` на `REVERSED_CLIENT_ID` из plist.
5. Запустите приложение с локальными dart-defines:

```sh
flutter run --dart-define-from-file=lib/core/config/firebase_options.android.local.json
flutter run -d <ios-device-id> --dart-define-from-file=lib/core/config/firebase_options.ios.local.json
```

Без обязательных значений `main()` оставляет приложение в локальном режиме. Инструкции: [Firebase Flutter setup](https://firebase.google.com/docs/flutter/setup), [Firebase Auth for Flutter](https://firebase.google.com/docs/auth/flutter/start), [Android setup](https://firebase.google.com/docs/android/setup).

Пути: профиль `users/{uid}`, поездки `users/{uid}/trips/{tripId}` с вложенной `packingItems`, избранное `users/{uid}/favorites/{countryName}`. Разверните правила:

```sh
firebase deploy --only firestore:rules
```

Проверьте чтение владельцем и запрет чужого UID через Firebase Rules Playground или Emulator Suite. `firestore.rules` проверяет владельца и обязательные поля/типы документов.

## Сборка и публикация

```sh
flutter build apk --release
flutter build appbundle --release
```

Если `android/key.properties` отсутствует, release APK подписывается debug-ключом только для локальной проверки. Для публикации создайте upload keystore вне Git и локальный `android/key.properties`:

```properties
storePassword=<store-password>
keyPassword=<key-password>
keyAlias=<key-alias>
storeFile=<path-to-upload-keystore>
```

После этого Gradle автоматически выберет release signing config. Перед Play Console настройте version в `pubspec.yaml`, release fingerprints Firebase и хранение ключей. Для iOS откройте `ios/Runner.xcworkspace`, назначьте Team/Distribution signing и создайте Archive в Xcode. App Store требует Apple Developer аккаунт, policy конфиденциальности, production Firebase/OAuth и удаление учебных данных.

Иконка в `assets/brand/tripmate_icon.png`; native Android/iOS ресурсы подготовлены. Splash выполнен нативными ресурсами. Рекомендуемые 5 store screens и подписи: [docs/FINAL_DEMO.md](docs/FINAL_DEMO.md).

## Дизайн

Концепция Photo-first Atlas: крупные фотографии, отдельный цвет поездки и выразительная типографика. Токены: `lib/core/theme/app_colors.dart`, `app_theme.dart`.

| Токен | Светлая | Тёмная |
|---|---|---|
| Фон / поверхность | `#F5F6FA` / `#FFFFFF` | `#0D0F24` / `#171A38` |
| Поднятая поверхность / граница | `#ECEFF7` / `#E1E5F0` | `#1F2347` / `#2A2F5A` |
| Текст / вторичный | `#14173B` / `#5B6079` | `#F2F3FA` / `#A5AACB` |
| Бренд / нажатие | `#2D50F5` / `#2441D6` | `#7C93FF` |
| Солнечный / успех / ошибка | `#FFC53D` / `#1F9D6B` / `#E5484D` | `#FFC53D` / `#1F9D6B` / `#E5484D` |
| Типографика | Display 40/44, Title Large 28/32, Title 20/26, Body 15/22, Caption 12/16 | те же размеры |

Локальные семейства — Bricolage Grotesque и Instrument Sans; лицензии SIL OFL лежат в `fonts/`. Чтобы обновить их, скачайте variable TTF из каталогов [Bricolage](https://github.com/google/fonts/tree/main/ofl/bricolagegrotesque) и [Instrument Sans](https://github.com/google/fonts/tree/main/ofl/instrumentsans), замените файлы в `fonts/` и пути в `pubspec.yaml`. Свои фото можно положить в `assets/images/`, зарегистрировать в `flutter.assets` и переключить `TripPhoto` на `Image.asset`.

Breakpoints: compact `<600`, medium `600–840`, expanded `>840`. Контрольные размеры и масштаб текста до 130% описаны в [docs/DESIGN_SPEC.md](docs/DESIGN_SPEC.md).

## Этапы курса и рубрики

| Этап / блок | Что реализовано | Показать преподавателю |
|---|---|---|
| 1–2 / 1–3 | Тема, фото onboarding, карточки и адаптивность | Onboarding, Trips на телефоне и планшете |
| 3 / 4 | Null-safe модели и прогресс | Trip details и unit test модели |
| 4 / 5 | Именованные маршруты и возврат выбора | Cover picker → New trip |
| 5 / 6 | Валидация и формы | Auth, затем New trip |
| 6 / 7 | intl, UUID, локальный `trip_utils` | Создать trip и показать длительность |
| 7 / 8 | HTTP, JSON и генерация моделей | Explore и тест парсера |
| 8 / 9 | Provider и типы состояния | State lab |
| 9 / 10 | SQLite, preferences, Guest, backup | CRUD, restart, export/import |
| 10 / 11 | Погода и геолокация | Weather → My location |
| 11 / 12 | BLoC и Cubit | Streams lab |
| 12 / 13 | Clean Architecture и GetIt | Диаграмма Save trip |
| 13 / 14 | WebView и JS bridge | Documents → Add to checklist |
| 14 / 15 | Freezed models и union states | Код модели и генерация |
| 15 / 16 | Keys и ReorderableListView | Keys lab и порядок списка |
| 16 / 17 | Unit, widget, integration tests | `flutter test`, `flutter drive` |
| 17 / 18 | Riverpod и code generation | State lab → Riverpod |
| 18 / 19 | Каскад, Hero, прогресс, favorite motion | Trips с reduced motion |
| 19 / 20 | Firebase, Firestore rules, release | Sign-in, UID path и Rules Playground |

Реальные изменения проекта сохранены в текущей Git-истории; прошлые этапы не были искусственно пересозданы коммитами. В [docs/GIT_PLAN.md](docs/GIT_PLAN.md) есть список 40 Conventional Commit сообщений и команды для учебных веток.

## Самопроверка по рубрикам

| Критерий | Где реализовано | Как показать |
|---|---|---|
| UI, цвета, типографика, layout | `docs/DESIGN_SPEC.md`, `core/theme`, все экраны | Сверить спецификацию; открыть Trips на телефоне и планшете |
| Reusable widgets | `core/widgets`, `docs/WIDGETS.md` | Показать общие поля, кнопки, карточки, состояния и навигацию |
| Loading/Error/Empty и API | Places/Weather/Trips state и экраны | Офлайн, пустой поиск, Try again |
| Auth/Guest, CRUD, storage | `features/auth`, `features/trips`, SQLite | Guest, trip, checklist, Undo и перезапуск |
| Architecture и разделение слоёв | `features/*/{domain,data,presentation}`, `ARCHITECTURE.md` | Выполнить grep-команду, проследить Save trip |
| State management и тесты | State/Streams labs, `test/`, `integration_test/` | Открыть labs, запустить unit/widget и integration |
| Firebase и безопасность | remote data sources, `firestore.rules` | Войти со своими credentials и проверить чужой UID |
| Pitch, Q&A, Git и final demo | `docs/PITCH.md`, `QA.md`, `GIT_PLAN.md`, `FINAL_DEMO.md` | Пройти demo за 5 минут, ответить на QA |
| Release и брендирование | Android/iOS, icon, splash, README | Собрать APK/AAB и проверить подпись |

Перед защитой пройдите 40 пунктов [docs/MANUAL_CHECKLIST.md](docs/MANUAL_CHECKLIST.md). Соответствие всех размеров и Firebase-сценариям требует ручного прогона на настроенных устройствах. Подробный дизайн-review: [docs/DESIGN_REVIEW.md](docs/DESIGN_REVIEW.md).

## Что студент изучил

Я научился собирать экраны из небольших Flutter-виджетов и поддерживать единую систему дизайна. Я построил адаптивную навигацию и передавал данные между маршрутами. Я создал null-safe модели поездок и чек-листа с вычисляемым прогрессом. Я валидировал формы входа и создания поездки. Я разбирал JSON REST Countries и Open-Meteo и показывал загрузку, пустой ответ и ошибку. Я сохранял поездки и настройки локально через SQLite и shared preferences. Я разделил проект на domain, data и presentation, чтобы UI не зависел от API или базы данных. Я сравнил Provider, BLoC, Cubit и Riverpod на рабочих экранах. Я добавил WebView, JavaScript bridge, Flutter keys, Freezed и анимации с reduced-motion. Я написал unit и widget тесты и подготовил integration сценарий. Я подключил Firebase Auth, Firestore и правила доступа владельца. Теперь я могу объяснить архитектуру и подготовить Android/iOS сборку к публикации.
