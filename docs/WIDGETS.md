# Общие виджеты — этапы 1–8

| Виджет | Параметры | Где используется сейчас |
|---|---|---|
| `AppButton` | `label`, `onPressed`, `style`, `icon`, `expand` | onboarding, выбор обложки; будет использоваться в формах и пустых состояниях |
| `TripPhoto` | `seed`, `child`, `alignment` | onboarding, карточки списка, ближайшая поездка и детали |
| `GlassButton` | `icon`, `tooltip`, `onPressed` | возврат с фото-экрана; позже — действия на обложках |
| `SectionTitle` | `title`, `actionLabel`, `onAction` | список поездок и детали |
| `NextUpCard` | `trip`, `onTap` | Trips |
| `TripRow` | `trip`, `onTap` | месячный список/сетка Trips |
| `CoverPresetTile` | `preset`, `isSelected`, `onTap` | сетка Choose cover |
| `AppTextField` | `controller`, `label`, `validator`, фокус, клавиатура, иконка и ограничения ввода | Auth и New trip |
| `CountryRow` | `place`, `isSaved`, `onTap`, `onFavorite` | Explore |
| `LoadStateView` | `state`, `title`, `message`, `onRetry`, `debugDetails` | Explore и Trips |

Все общие виджеты находятся в `lib/core/widgets/`. `TripRow` и `NextUpCard` принимают типизированный `Trip`; `TripPhoto` использует `CoverPreset`. `AppTextField` задаёт общий радиус, границы, фокусный стиль, валидацию и передачу фокуса следующему полю. `LoadStateView` централизует loading/empty/error и debug-информацию, не раскрывая тело ответа в release-сборке.
