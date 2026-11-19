# TripMate

TripMate собирает планы поездки в одном месте: направления, даты, бюджет и список вещей. Визуальная идея проекта — **Photo-first Atlas**: крупные фотографии, цветовой акцент у каждого направления и выразительная типографика.

## Текущий этап

Сейчас готовы этапы 1–8 курса:

- трёхэкранный onboarding с переходом на список поездок;
- адаптивный список поездок с карточкой ближайшей поездки и группировкой по месяцам;
- модели `Trip`, `PackingItem`, `Place`, `CoverPreset`, вычисляемые сроки/прогресс и ручной `copyWith`;
- именованные маршруты, `onGenerateRoute`, передача `Trip` в экран деталей и возврат выбранной обложки;
- экран выбора обложки из восьми пресетов;
- формы входа/регистрации с проверкой email, пароля и повтора пароля; Continue as guest;
- форма New trip с городом, страной, датами, бюджетом, заметкой и выбором обложки;
- добавление созданной поездки в список в памяти и возврат результата формы по маршруту;
- пакет `trip_utils` для форматирования дат и подсчёта длительности, UUID для новых поездок;
- страны из REST Countries v5, ручной JSON-разбор `Place`, поиск, регионы и избранное;
- JSON-сериализация `Trip` и `PackingItem` через `json_serializable`;
- Provider-состояние пользователя, настроек, поездок и стран; экран State lab сравнивает `setState`, `InheritedWidget` и Provider;
- светлая и тёмная темы, локальные шрифты и базовые общие виджеты.

Поездки и настройки пока находятся только в памяти. Аккаунт демонстрационный, без сохранения сессии. Для Explore без API-ключа показывается список из 31 образца; избранное тоже сбросится после закрытия приложения. Сохранение настроек, поездок, сессии и избранного появится на этапе 9. Погода будет подключена на этапе 10.

## Требования и запуск

- Flutter 3.47.9 stable
- Dart 3.13.7
- Зависимости этапов 6–8: `intl 0.20.3`, `uuid 4.6.0`, `http 1.6.0`, `json_annotation 4.12.0`, `provider 6.1.5+1` и локальный `trip_utils 1.0.0` (`packages/trip_utils`). Инструменты генерации: `json_serializable 6.15.2`, `build_runner 2.17.1`. `flutter_test` оставлен как SDK-инструмент; тесты появятся на этапе 16.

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

Этапы курса: onboarding и дизайн-система (1–2), модели (3), маршруты (4), формы (5), пакеты дат и ID (6), HTTP/JSON (7), Provider (8). Сейчас поездки после закрытия приложения не сохраняются.

## Problem → Solution → Audience → Why unique

- **Problem:** планы поездок разбросаны по заметкам, перепискам и вкладкам браузера.
- **Solution:** TripMate собирает даты, бюджет, места и чек-лист в карточке каждой поездки.
- **Audience:** люди, которые планируют несколько поездок в год.
- **Why unique:** фото-ориентированный атлас с отдельным акцентным цветом для каждой поездки.

## План Git-этапов

Папка проекта пока не является Git-репозиторием, поэтому историю коммитов нужно начать локально, не приписывая проекту несуществующую историю:

```sh
git init
git add .
git commit -m "feat(onboarding): add photo-first introduction"
git checkout -b block-02-layout
git add .
git commit -m "feat(trips): add responsive trip list and detail view"
```

Каждый следующий этап курса можно оформлять отдельной веткой `block-03-null-safety` … `block-19-animations`, затем `final`, с Conventional Commit сообщениями. После этапа 9 и 17 предусмотрены теги `block-09-provider` и `block-18-riverpod`.

Для текущих изменений также подходят коммиты:

```sh
git checkout -b block-03-models
git add .
git commit -m "feat(trips): add typed trip and packing models"
git checkout -b block-04-navigation
git add .
git commit -m "feat(navigation): add named routes and cover picker"
git checkout -b block-05-forms
git add .
git commit -m "feat(forms): add auth and new trip forms"
git checkout -b block-06-date-utilities
git add .
git commit -m "feat(trips): add date utilities and UUIDs"
git checkout -b block-07-country-api
git add .
git commit -m "feat(places): load and parse countries"
git checkout -b block-08-provider
git add .
git commit -m "feat(state): manage app state with provider"
git tag block-09-provider
```
