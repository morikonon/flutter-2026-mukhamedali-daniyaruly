# Travel Planner — Final Project

A student plans a trip abroad, keeps its budget, and sees how much is left while travelling.

**Endterm and Final are the same project:** it is submitted for the Endterm and defended at the Final.

The final project is Lab 2 grown into a product: the same layers and core, plus a **budget per trip** (expenses feature) and **server-side search and paging** of trips.

Browse every country, open one, plan a trip to it (dates, budget, notes, rating), then log what you spend on it.
Trips and expenses live on one **MockAPI.io** project (two resources); the country list keeps working offline from a file cache.

| ![Countries](docs/screenshot_catalogue.png) | ![My trips](docs/screenshot_trips.png) |
|---|---|
| _screenshot placeholder — add `docs/screenshot_catalogue.png`_ | _screenshot placeholder — add `docs/screenshot_trips.png`_ |

## Run it
```
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define=USE_FAKES=true --dart-define=FAKE_FAIL=true
flutter run -d chrome --release --dart-define=FAKE_COLLECTION=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=releases/1.1.0+3/symbols --dart-define-from-file=env/prod.json
```
1. offline demo (defence machine): deterministic fake countries, 12 trips (two pages) and expenses for Italy, no network
2. the same, but every request fails — shows the error states with Retry
3. real countries from countries.dev, fake trips and expenses (until the MockAPI project exists); in Chrome use `--release`
4. real APIs; put your MockAPI host into `env/local.json` first (see TEAM.md → Backend)
5. signed release APK (needs `android/key.properties` + the keystore, both gitignored)

Login: any email with `@` and a password of 8+ characters; `wrongpass` shows the server-error message.

## Architecture (five lines)
- `lib/features/<catalogue|trips|expenses|auth|settings>/` — model, repository (interface + `Http…` + `Fake…`), ChangeNotifier, screens; one class per file.
- `lib/core/api/` — `ApiClient`: `Uri.https`, 10 s timeout, Bearer token from secure storage, debug-only `log(name: 'api')`; sealed `ApiException` (6 subclasses).
- `lib/core/storage/` (token), `lib/core/env.dart` (the only `fromEnvironment`), `lib/core/widgets/` (shared loading / error / empty views), `lib/core/routes.dart`.
- `lib/main.dart` is the only composition root: reads settings + token before `runApp`, picks `Http…` or `Fake…` by `USE_FAKES`.
- Storage: token → flutter_secure_storage; settings + photo path → shared_preferences; countries cache + photo → documents directory.

## What is new compared to Lab 2
- **expenses** (new feature): `Expense` model, `ExpenseRepository` (Http + Fake, MockAPI `/api/v1/expenses?tripId=`), `ExpensesModel` that joins the trip budget with its expenses (total, left, over budget, per category), the expenses screen (budget card + list, side by side at 600 px) and the expense form.
- **trips search and paging** (F4): `getPage(query, page)` sends `search`, `page`, `limit=10`, `sortBy=startDate` to MockAPI; `TripsModel.search` waits 400 ms after the last key; the list loads the next page near the bottom.
- Nine screens: login, countries, country detail, my trips, trip form, **expenses**, **expense form**, settings, about.

## Tests
`flutter test` — **74 tests**, offline, about 20 s: fromJson valid / wrong type / round trip for both models, ApiClient mappings (401, 404, 422, 500, SocketException, not-JSON, POST≠201), repositories with `MockClient` (cache fallback, 404-as-empty, field name in `BadResponseException`), two+ rules per ChangeNotifier, validators, `durationDays` / `daysLeft`, widget tests for all three lists (error + Retry), expenses model (total / left / over budget / by category), trips paging and debounce, the form (PopScope, Save returns the trip) and the auth gate.

## Team
Made by a team of four for the Endterm / Final:

| Student | ID | Owns | Reviews |
|---|---|---|---|
| Mukhamedali Daniyaruly | 23B031269 | catalogue, `core/api`, `core/widgets`, `main.dart` / `app.dart`, release | trips |
| Suleimen Madi | 23B030398 | trips: CRUD, form, validators, server search and paging | expenses |
| Zhaxybayev Aibar | 23B030353 | expenses: model, repositories, budget screen, expense form | auth, settings |
| Tursynkhan Alikhan | 23B030407 | auth, settings, `core/storage`, `env`, tests and `tool/check_layers.sh` | catalogue, core |

Full table, workflow and contributions: [TEAM.md](TEAM.md).

## Decisions
Full list with rejected alternatives: [docs/decisions.md](docs/decisions.md).

- REST Countries shut down v1–v4 and v5 needs a key, so the catalogue uses **countries.dev**: the same kind of public API with server-side search (`/name/{q}`, `/region/{r}`); only the repository and `Country.fromJson` changed. — Mukhamedali Daniyaruly
- A 404 from a name search is mapped to an empty list in the repository, so the user sees "No countries match" instead of an error. — Mukhamedali Daniyaruly
- `ApiException` is sealed and `ErrorView.messageFor` switches on it without a `default`, so a new subclass does not compile until it has a message. — Mukhamedali Daniyaruly
- `fromJson` reads every field through `json.read<T>('field')`, which throws a `TypeError` naming the field, and the repository turns it into `BadResponseException('resource: field …')`. — Mukhamedali Daniyaruly
- Only the countries list is cached to a file and the banner appears only when `fromCache` is true; trips show an honest offline error instead of a stale editable list. — Mukhamedali Daniyaruly
- Settings are read in `main()` before `runApp`, so the dark theme never flashes light on start. — Tursynkhan Alikhan
- Trips are searched and paged by MockAPI itself (`search`, `page`, `limit`, `sortBy`); the app never filters a list it fetched whole. — Suleimen Madi
- `ExpensesModel` gets the `Trip` and computes total / left / progress from both resources, so the join has unit tests and the screen only shows numbers. — Zhaxybayev Aibar
- The trips list changes only after the server answers: create and update insert the object the server returned, delete removes the row after 200/204. — Suleimen Madi
- `durationDays` and `daysLeftFrom(today)` live in `Trip`; `today` is a parameter so the test does not depend on the clock. — Suleimen Madi
- Every form rule (end after start, budget ≥ 0, two-letter code) is a static method in `TripValidators` with its own unit test. — Suleimen Madi
- The fake repositories keep the same rules as the server (ids from the "server", 404 on an unknown id) and can fail on demand with `fail` / `FAKE_FAIL`. — Tursynkhan Alikhan

## Pre-release checklist (14 boxes)
- [x] 1. applicationId `kz.mukhamedali.travelplanner`, namespace the same — `android/app/build.gradle.kts`
- [x] 2. versionCode / versionName / minSdk / targetSdk from `flutter.*` — `build.gradle.kts`
- [x] 3. version bumped to `1.1.0+3` — `pubspec.yaml`, `CHANGELOG.md`
- [ ] 4. upload keystore generated, kept outside the project, backed up — _to do: copy `android/key.properties` + the `.jks`_
- [x] 5. `*.jks`, `*.keystore`, `android/key.properties`, `env/*.local.json`, `releases/**/symbols/` ignored — `.gitignore`
- [ ] 6. release signed with our key (`keytool -printcert -jarfile` output in `docs/`) — _to do after the build_
- [x] 7. hosts baked in at build time — `--dart-define-from-file=env/prod.json`, `lib/core/env.dart`
- [x] 8. no developer-only UI in release; logs only under `kDebugMode` — `api_client.dart`
- [x] 9. INTERNET (+ CAMERA) in the main manifest, iOS usage strings — `src/main/AndroidManifest.xml`, `Info.plist`
- [x] 10. own adaptive icon — `assets/icon/`, `dart run flutter_launcher_icons`
- [x] 11. own splash incl. Android 12 — `dart run flutter_native_splash:create`
- [x] 12. display name "Travel Planner" — `android:label`, `CFBundleDisplayName`
- [ ] 13. `--obfuscate --split-debug-info` build, symbols archived per version — _to do: `releases/1.1.0+3/symbols/`_
- [ ] 14. installed from the APK on a real phone over mobile data, About shows `1.1.0 (3) · release · prod` — _to do: `docs/screenshot_about_release.png`_

## Quality
```
$ dart format .
Formatted 79 files (0 changed).
$ flutter analyze
No issues found! (ran in 7.7s)
$ flutter test
00:19 +74: All tests passed!
$ ./tool/check_layers.sh
(no output)
```
`grep -rn "catch (e) {}" lib` → nothing; `grep -rln fromEnvironment lib` → `lib/core/env.dart` only.

More: [docs/trace.md](docs/trace.md) (annotated planted crash), [docs/packages.md](docs/packages.md) (package verdicts), [CHANGELOG.md](CHANGELOG.md).
