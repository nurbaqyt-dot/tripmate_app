# План Git по блокам курса

В исходной истории уже есть отдельные коммиты до архитектурного этапа, ветки хранения/погоды/BLoC/архитектуры и тег `block-09-provider`. До начала этой работы рабочая ветка `block-14-webview` содержала незавершённые изменения; их содержимое сохранено. Ниже — готовые Conventional Commit сообщения и команды для истории этапов. История прошлого студенческого времени не подменяется искусственными коммитами.

## 40 сообщений

| № | Блок курса | Conventional Commit |
|---:|---|---|
| 1 | 1 | `chore(app): create TripMate Flutter project` |
| 2 | 2 | `feat(theme): add Photo-first Atlas design tokens` |
| 3 | 2 | `feat(onboarding): add three photo introduction slides` |
| 4 | 3 | `feat(trips): add immutable trip and packing models` |
| 5 | 3 | `feat(trips): group plans by month and packing progress` |
| 6 | 4 | `feat(navigation): add named app routes and typed arguments` |
| 7 | 4 | `feat(covers): return selected cover from picker route` |
| 8 | 5 | `feat(auth): validate sign-up and sign-in forms` |
| 9 | 5 | `feat(trips): add date budget and note form` |
| 10 | 6 | `feat(dates): format ranges and durations with intl` |
| 11 | 6 | `feat(trips): generate unique trip identifiers` |
| 12 | 7 | `feat(places): fetch and parse country search results` |
| 13 | 7 | `feat(models): generate trip and checklist JSON codecs` |
| 14 | 8 | `feat(state): add Provider controllers and state lab` |
| 15 | 9 | `feat(storage): persist trips and checklists in SQLite` |
| 16 | 9 | `feat(auth): restore Guest and local account sessions` |
| 17 | 9 | `feat(backup): export and import trip JSON files` |
| 18 | 10 | `feat(weather): load forecasts by city and location` |
| 19 | 11 | `feat(state): add Places BLoC and Weather Cubit` |
| 20 | 12 | `refactor(architecture): add feature repositories and use cases` |
| 21 | 12 | `chore(di): register dependencies with GetIt` |
| 22 | 13 | `feat(documents): add embedded traveler checklist web view` |
| 23 | 13 | `feat(documents): bridge checklist actions through JavaScript` |
| 24 | 14 | `refactor(models): migrate Trip and Place to Freezed` |
| 25 | 14 | `refactor(state): add Freezed async unions` |
| 26 | 15 | `feat(labs): demonstrate Flutter keys and element reuse` |
| 27 | 16 | `test(auth): cover sign-up validators` |
| 28 | 16 | `test(trips): cover progress and JSON round trips` |
| 29 | 16 | `test(ui): verify trip form and loading button states` |
| 30 | 16 | `test(integration): cover account trip and checklist flow` |
| 31 | 17 | `refactor(state): migrate app subscriptions to Riverpod` |
| 32 | 17 | `feat(state): add generated Riverpod app version provider` |
| 33 | 17 | `feat(labs): demonstrate Riverpod providers and lifecycle` |
| 34 | 18 | `feat(motion): add reduced-motion-aware entrance cascade` |
| 35 | 18 | `feat(motion): animate trip progress and saved places` |
| 36 | 19 | `feat(auth): add Firebase email and Google sign-in` |
| 37 | 19 | `feat(sync): store user trips and favorites in Firestore` |
| 38 | 19 | `feat(security): validate owner-scoped Firestore documents` |
| 39 | 19 | `feat(branding): add TripMate launcher icon and splash` |
| 40 | final | `docs: complete TripMate release and demo guide` |

## Ветки и команды

Для нового учебного проекта можно делать короткие ветки `block-01-intro` … `block-19-firebase`, затем `final`. В текущем репозитории продолжайте существующую историю, не создавая коммиты задним числом.

```sh
git log --oneline --decorate -12
git switch -c block-18-riverpod
git add lib/core/state lib/features
git commit -m "refactor(state): migrate app subscriptions to Riverpod"
git switch main
git merge --no-ff block-18-riverpod
git tag block-18-riverpod
```

До публикации проверяйте staged files: credentials, подпись и локальные config-файлы должны оставаться под `.gitignore`.
