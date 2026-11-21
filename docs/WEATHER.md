# Погода и геолокация

Блок 10 добавил модель `WeatherForecast`/`WeatherDay` и запросы Open-Meteo. Итоговая реализация проходит через `WeatherCubit`, use case-ы, `WeatherRepositoryImpl` и `WeatherRemoteDataSource`. Карточка `TripWeatherCard` используется на экране Weather и в деталях поездки; при открытии деталей она загружает город и страну из текущей поездки.

## Источники данных

- Геокодирование: `GET https://geocoding-api.open-meteo.com/v1/search` с `name`, `count=1`, `language=en` и `format=json`.
- Прогноз: `GET https://api.open-meteo.com/v1/forecast` с координатами, `timezone=auto` и `forecast_days=7`.
- Текущие поля: `temperature_2m`, `precipitation`, `weather_code`, `pressure_msl`, `wind_speed_10m`.
- Суточные поля: `weather_code`, `temperature_2m_max`, `temperature_2m_min`, `precipitation_sum`.
- Значения отображаются в °C, hPa, mm и km/h. Дата и время берутся из часового пояса выбранного места.
- HTTP-запрос ограничен 10 секундами; получение геопозиции — 15 секундами. Город без результатов, отказ сети, таймаут и ошибка формата показываются как отдельные понятные состояния. Подробности ответа сервера доступны только в debug-сборке.

Open-Meteo не требует ключа для этих запросов. API описан в [документации прогноза](https://open-meteo.com/en/docs) и [документации геокодирования](https://open-meteo.com/en/docs/geocoding-api).

## Разрешения платформ

Зависимость приложения: `geolocator 14.1.2`.

- Android: `ACCESS_COARSE_LOCATION` и `ACCESS_FINE_LOCATION` в `AndroidManifest.xml`. Разрешение запрашивается только по нажатию My location; фоновый доступ не используется. Для сетевых запросов также заявлено `INTERNET`.
- iOS: `NSLocationWhenInUseUsageDescription` объясняет, что местоположение нужно для погоды рядом. Always/background permission не запрашивается.
- Web: браузер может запросить доступ к геопозиции; приложение обрабатывает отказ или недоступность браузерного API и оставляет поиск города доступным.

Проверьте на устройстве или симуляторе: открыть детали поездки и убедиться, что подставлен её город; ввести известный город и выполнить поиск; проверить пустой запрос/несуществующий город, выключенную сеть, таймаут; нажать My location и проверить как успешное разрешение, так и отказ. Последний успешно загруженный город записывается через настройки приложения.
