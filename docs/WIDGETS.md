# Общие виджеты TripMate

Все компоненты находятся в `lib/core/widgets/`. Общие параметры вынесены в конструкторы, размеры и цвета берутся из темы; ключевые интерактивные действия имеют tooltip/semantics.

| Виджет | Основные параметры | Где повторно используется |
|---|---|---|
| `AppButton` | `label`, `onPressed`, `style`, `icon`, `expand`, `isLoading` | Onboarding, Auth, New trip, Explore, Profile |
| `AppTextField` | controller, label, validator, focus, keyboard, formatter, suffix, maxLength | Auth, New trip, Documents |
| `TripPhoto` | seed, child, alignment | Onboarding, Trips, Next up, Trip details, Choose cover |
| `GlassButton` | icon, tooltip, onPressed | Next up, Trip details |
| `NextUpCard` | `trip`, `onTap` | Trips, Profile |
| `TripRow` | `trip`, callbacks edit/delete/tap/long press | Trips, Profile |
| `CountryRow` | place, isSaved, onTap/onFavorite | Explore, Trip details → Places |
| `CoverPresetTile` | preset, selected, onTap | New trip, Choose cover |
| `SegmentedTabs` | labels, selectedIndex, onChanged | Trips filters, Trip details sections |
| `StatTile` | icon, label, value, accent | Profile, Trip details |
| `SectionTitle` | title, optional action label/callback | Trips, Trip details, Streams lab |
| `ProgressRing` | progress, color, size, track/text color | Next up, Trip details |
| `ProgressLine` | progress, color, background | Next up, TripRow, Trip details checklist |
| `EmptyState` | title, message, icon, action | Trips/Explore through `LoadStateView` |
| `ErrorState` | title, message, details, retry | Trips/Explore through `LoadStateView` |
| `SkeletonBox` | width, height, radius | Trips/Explore through `LoadStateView` |
| `AppSheet` | child, padding | Explore place details, Trips actions, Profile export |
| `FloatingNavBar` | selectedIndex, destination callback | Trips, Explore, Weather, Profile through `AdaptiveScaffold` |
| `AdaptiveScaffold` | body, appBar, selectedIndex, navigation callback | Trips, Explore, Weather, Profile |
| `CascadeReveal` | child, list index | Onboarding, Trips list |

## Layout behaviour

`AdaptiveScaffold` switches from the frosted bottom navigation to `NavigationRail` above 840 logical px. `TripHomeScreen` shows a two-column grid from 600 px and a side-by-side list/detail workspace above 840 px. `TripDetailScreen` uses a split layout at medium and expanded widths. `CascadeReveal` staggers the onboarding and trip rows; it checks the OS reduced-motion preference and completes immediately when motion is disabled. `ProgressRing` animates to updated progress with the same reduced-motion handling.

`LoadStateView` composes three reusable states: `SkeletonBox` for loading, `EmptyState` for no results and `ErrorState` with retry/debug details for failures. This composition is used for the Trips list and country search so loading feedback stays consistent.
