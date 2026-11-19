# TripMate

TripMate собирает планы поездки в одном месте: направления, даты, бюджет и список вещей. Визуальная идея проекта — **Photo-first Atlas**: крупные фотографии, цветовой акцент у каждого направления и выразительная типографика.

## Текущий этап

Сейчас готовы этапы 1–12 курса:

- трёхэкранный onboarding с переходом на список поездок;
- адаптивный список поездок с карточкой ближайшей поездки и группировкой по месяцам;
- модели `Trip`, `PackingItem`, `Place`, `CoverPreset`, вычисляемые сроки/прогресс и ручной `copyWith`;
- именованные маршруты, `onGenerateRoute`, передача `Trip` в экран деталей и возврат выбранной обложки;
- экран выбора обложки из восьми пресетов;
- формы входа/регистрации с проверкой email, пароля и повтора пароля; Continue as guest;
- форма New trip с городом, страной, датами, бюджетом, заметкой и выбором обложки;
- добавление, изменение и удаление поездок с локальным сохранением; список вещей редактируется и сохраняется вместе с поездкой;
- пакет `trip_utils` для форматирования дат и подсчёта длительности, UUID для новых поездок;
- страны из REST Countries v5, ручной JSON-разбор `Place`, поиск, регионы и избранное;
- JSON-сериализация `Trip` и `PackingItem` через `json_serializable`;
- Provider-состояние пользователя, настроек, поездок и стран; экран State lab сравнивает `setState`, `InheritedWidget` и Provider;
- SQLite для поездок, вещей, избранных стран и кэша; экспорт и импорт резервной копии JSON;
- локальная регистрация и вход, восстановление сессии Guest/пользователя и сохранение темы, валюты, города и onboarding;
- прогноз погоды на неделю по городу поездки, поиску и текущей геолокации;
- экран Streams lab: `PlacesBloc` обрабатывает поиск и регионы, `WeatherCubit` загружает прогноз;
- Clean Architecture по фичам: domain-контракты и use case-ы, data-источники и репозитории, presentation-состояние без прямого доступа к сети и БД;
- GetIt собирает источники, репозитории, use case-ы и экранное состояние в `core/di/service_locator.dart`;
- светлая и тёмная темы, локальные шрифты и базовые общие виджеты.

Поездки, пункты списка, избранное, настройки и сессия сохраняются между запусками на поддерживаемых мобильных платформах. Для Explore без API-ключа показывается список из 31 образца; страны кэшируются локально. Локальная учётная запись нужна для учебного примера и не заменяет production-аутентификацию. Погода загружается из Open-Meteo; последний выбранный город сохраняется в настройках.

## Требования и запуск

- Flutter 3.47.9 stable
- Dart 3.13.7
- Пакеты этапов 6–12: `intl 0.20.3`, `uuid 4.6.0`, `http 1.6.0`, `json_annotation 4.12.0`, `provider 6.1.5+1`, `path 1.9.1`, `path_provider 2.1.6`, `shared_preferences 2.5.6`, `sqflite 2.4.6`, `geolocator 14.1.2`, `flutter_bloc 8.1.6`, `bloc 8.1.4`, `equatable 2.1.0`, `get_it 9.3.0` и локальный `trip_utils 1.0.0` (`packages/trip_utils`). Инструменты генерации: `json_serializable 6.15.2`, `build_runner 2.17.1`. `flutter_test` оставлен как SDK-инструмент; тесты появятся на этапе 16.

Версии новых пакетов этапа 9 сверены с [path](https://pub.dev/packages/path), [path_provider](https://pub.dev/packages/path_provider), [shared_preferences](https://pub.dev/packages/shared_preferences) и [sqflite](https://pub.dev/packages/sqflite).

Для геолокации используется `geolocator 14.1.2`; версия совместима с текущим Dart SDK. Прогноз и геокодирование работают через Open-Meteo без API-ключа. Описание endpoint-ов и платформенных разрешений приведено в [документации по погоде](docs/WEATHER.md).

```sh
flutter pub get
flutter run
```

`intl` подключён из `packages/trip_utils/pubspec.yaml`; пакет форматирует диапазоны дат и считает дни без учёта времени суток. `uuid` создаёт уникальный ID при добавлении поездки. Версии сверены с [intl на pub.dev](https://pub.dev/packages/intl) и [uuid на pub.dev](https://pub.dev/packages/uuid).

Классы `Trip` и `PackingItem` размечены `@JsonSerializable`; их файлы `*.g.dart` нужны для сборки и остаются в проекте. После изменения моделей запустите генератор:

```sh
dart run build_runner build
```

### Поиск стран и ключ API

Источник стран — REST Countries v5. Формат ответа, поля и текущие endpoint-ы описаны в [официальной документации REST Countries](https://restcountries.com/docs/countries). Для своего ключа создайте аккаунт на [restcountries.com](https://restcountries.com), откройте раздел API Keys и выпустите ключ. Скопируйте `lib/core/config/api_keys.example.dart` в `lib/core/config/api_keys.dart` и вставьте ключ в `restCountriesApiKey`. Файл с ключом уже исключён из Git; сам ключ не добавляйте в коммиты.

Приложение запрашивает `GET /countries/v5?limit=30` и `/countries/v5/name?q=<текст>&limit=30`, отправляя `Authorization: Bearer <ключ>`. Из ответа используются `data.objects[]`, `names.common`, `capitals`, `region`, `flag.url_png` и `population`. При пустом ключе или значении `rc_live_demo` используется локальный список из 31 страны и сообщение «Using sample data. Add your API key to search all countries». Поиск запускается после паузы 500 мс. Запрос ограничен 10 секундами; 404 показывает пустой результат, 429 — отдельное сообщение о частоте запросов, остальные HTTP-ошибки и неожиданный JSON показывают понятную ошибку и кнопку Try again. В debug UI дополнительно показывает доступные сведения об ошибке или ответе.

### Provider и состояния

`UserProvider`, `SettingsProvider`, `TripsProvider` и `PlacesProvider` — `ChangeNotifier`. Экраны подписываются через `watch`, команды вызывают через `read`, небольшие участки используют `Consumer`/`Selector`. Для провайдера, созданного экраном Explore, применяется `ChangeNotifierProvider`; экран State lab использует `ChangeNotifierProvider.value` для уже созданного счётчика и сам освобождает его в `dispose`.

Списки используют состояния `loading`, `loaded`, `empty` и `error`. В Explore загрузка выполняется через `FutureBuilder`, ошибки имеют кнопку Try again. `ScopedModel` здесь не добавлен: пакет считается устаревшим; его роль показана современным `ChangeNotifier`/Provider, а экран State lab наглядно сравнивает Provider с `setState` и `InheritedWidget`.

### BLoC, Cubit и потоки

Этап 11 показывает два способа выдавать состояние через поток. В BLoC UI отправляет событие (например, `PlacesQueryChanged`), `PlacesBloc` обрабатывает его и выдаёт `PlacesLoading`, затем `PlacesLoaded`, `PlacesEmpty` или `PlacesError`. `BlocBuilder` подписывается на состояния и строит результат. `WeatherCubit` использует прямой вызов `loadCity()`, а также выдаёт начальное, загрузочное, успешное, пустое или ошибочное состояние. На этапе 12 оба получают данные через use case-ы и не создают сетевые клиенты сами.

Для курса закреплена ветка `flutter_bloc 8`: версии — [`flutter_bloc 8.1.6`](https://pub.dev/packages/flutter_bloc/versions/8.1.6), [`bloc 8.1.4`](https://pub.dev/packages/bloc/versions/8.1.4), [`equatable 2.1.0`](https://pub.dev/packages/equatable/versions/2.1.0). `Equatable` задаёт сравнение событий и состояний по значениям. Теперь Explore использует use case-ы через `PlacesProvider`, а `TripWeatherCard` и Streams lab используют `WeatherCubit`.

### Clean Architecture и внедрение зависимостей

На этапе 12 каждая основная фича разделена на `domain`, `data` и `presentation`. Domain содержит сущности, интерфейсы репозиториев и use case-ы. В Data находятся модели ответов Places/Open-Meteo, локальные и удалённые источники и реализации репозиториев. Presentation вызывает только use case-ы через Provider, BLoC или Cubit. Поток данных и сценарий Save trip показаны в [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md); три учебных запроса на изменения — в [docs/CHANGE_REQUESTS.md](docs/CHANGE_REQUESTS.md).

`get_it 9.3.0` зарегистрирован в `lib/core/di/service_locator.dart`. `main()` настраивает зависимости перед `runApp()`, после чего UI получает состояние и зависимости экранов через locator. Так проще заменить реализацию репозитория, не привязывая экран к HTTP, SQLite или будущему Firebase.

Проверить, что сетевые, SQL, Firebase и геолокационные импорты не попали в presentation:

```sh
grep -RInE 'package:(http|sqflite|cloud_firestore|firebase_auth|geolocator)' lib/features/*/presentation || true
```

GetIt выбран как простой composition root и Service Locator для растущего числа зависимостей. Это не заменяет управление состоянием: Provider остаётся для общего состояния Trips/Auth/настроек, BLoC/Cubit — для событийного поиска и погодных запросов. Версия сверена с [get_it 9.3.0 на pub.dev](https://pub.dev/packages/get_it/versions/9.3.0).

### Локальные данные и Guest

Настройки читаются и записываются через `SharedPreferencesAsync`: тема, валюта, последний город, завершение onboarding, активная сессия и флаг первоначальной загрузки примеров. Пароли не хранятся открытым текстом: учебная локальная запись содержит соль и SHA-256 хеш. Это упрощённая демонстрация локальной авторизации, не production-механизм; для реального сервиса предусмотрен Firebase Auth на этапе 19.

На Android/iOS/macOS используется SQLite-файл `tripmate_local.db` через `sqflite`. Схема сейчас версии 3: `trips`, `packing_items`, `favorites`, `places_cache`, `local_accounts`. Миграция v2 добавила места поездки, избранное, кэш и таблицу локальных аккаунтов; v3 добавила соль, хеш пароля и время создания аккаунта. На веб, Windows и Linux используется временное хранилище в памяти: веб-сборка остаётся доступной для предпросмотра, а постоянная SQLite-сессия предназначена для Android/iOS/macOS.

`TripsLocalDataSource` читает и сохраняет поездки вместе с пунктами списка в транзакции. Первые демонстрационные поездки заносятся один раз; после удаления всех поездок пустой список не заполняется заново. Explore сохраняет избранные страны и кэш результатов. Профиль экспортирует JSON в папку Documents приложения. Импорт показывает найденные JSON-файлы из этой папки, проверяет содержимое и только после отдельного подтверждения заменяет текущие поездки. На iOS папка Documents доступна через Files.

Подробности схемы, миграций и ручной проверки — в [docs/LOCAL_STORAGE.md](docs/LOCAL_STORAGE.md).

## Шрифты

В `fonts/` добавлены локальные variable-файлы **Bricolage Grotesque** для заголовков и **Instrument Sans** для основного текста. Файлы получены из официального репозитория [Google Fonts](https://github.com/google/fonts/tree/main/ofl); лицензии SIL Open Font License 1.1 лежат рядом в `fonts/OFL-Bricolage.txt` и `fonts/OFL-Instrument.txt`. При замене шрифта сохраните эти семейства либо измените `fonts` в `pubspec.yaml` и имена семейств в `lib/core/theme/app_theme.dart`.

Чтобы обновить файлы вручную, откройте каталоги [Bricolage Grotesque](https://github.com/google/fonts/tree/main/ofl/bricolagegrotesque) и [Instrument Sans](https://github.com/google/fonts/tree/main/ofl/instrumentsans). Скачайте `BricolageGrotesque[opsz,wdth,wght].ttf` и `InstrumentSans[wdth,wght].ttf`, переименуйте в `BricolageGrotesque-Variable.ttf` и `InstrumentSans-Variable.ttf` и положите в `fonts/`. Сохраните лицензии `OFL.txt` рядом с файлами и выполните `flutter pub get`.

Подключение семейств уже настроено в `pubspec.yaml`:

```yaml
flutter:
  fonts:
    - family: BricolageGrotesque
      fonts:
        - asset: fonts/BricolageGrotesque-Variable.ttf
          weight: 400
    - family: InstrumentSans
      fonts:
        - asset: fonts/InstrumentSans-Variable.ttf
          weight: 400
```

## Фотографии

Обложки сейчас загружаются с Picsum по seed-названию направления. При ошибке сети виден акцентный градиент, поэтому карточки остаются оформленными и офлайн. Для локальных фотографий положите файлы в `assets/images/`, добавьте папку в `flutter.assets` в `pubspec.yaml`, затем замените `Image.network` в `lib/core/widgets/trip_photo.dart` на `Image.asset`.

## Дизайн и этапы курса

- [Спецификация дизайна](docs/DESIGN_SPEC.md) — размеры, цвета, типографика и поведение готовых экранов.
- [Разбор макета](docs/DESIGN_REVIEW.md) — соответствие виджетов спецификации и короткий сценарий защиты.
- [Общие виджеты](docs/WIDGETS.md) — параметры компонентов и их текущее использование.

Этапы курса: onboarding и дизайн-система (1–2), модели (3), маршруты (4), формы (5), пакеты дат и ID (6), HTTP/JSON (7), Provider (8), локальное хранение (9), погода и геолокация (10), BLoC и Cubit (11), Clean Architecture и GetIt (12).

## Problem → Solution → Audience → Why unique

- **Problem:** планы поездок разбросаны по заметкам, перепискам и вкладкам браузера.
- **Solution:** TripMate собирает даты, бюджет, места и чек-лист в карточке каждой поездки.
- **Audience:** люди, которые планируют несколько поездок в год.
- **Why unique:** фото-ориентированный атлас с отдельным акцентным цветом для каждой поездки.

## План Git-этапов

Первый Git-снимок проекта включает готовые этапы 1–8: коммит `a1ae289` с тегом `block-09-provider`. Этап локального хранения уже оформлен отдельной веткой `block-10-storage`, коммитом `bb8d2e9` и merge-коммитом в `main`. История начинается с исходного снимка, а не изображает отдельные коммиты для более ранних этапов.

Этап 11 выполнен в ветке `block-12-bloc`; этап 12 продолжается в `block-13-clean-architecture`. Следующие этапы оформляйте отдельными ветками `block-14-webview` … `block-19-animations`, затем `final`, с Conventional Commit сообщениями. Тег `block-09-provider` отмечает завершение этапа Provider; в плане также предусмотрен тег `block-18-riverpod` после миграции на Riverpod.

```sh
git add .
git commit -m "refactor(architecture): add feature repositories and use cases"
```

После проверки этапа вернитесь на `main` и объедините ветку:

```sh
git switch main
git merge --no-ff block-13-clean-architecture
```
