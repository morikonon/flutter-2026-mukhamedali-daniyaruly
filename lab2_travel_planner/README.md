# Travel Planner — Lab 2: a production-ready REST API client

Browse every country from the public **REST Countries** API, open one, and plan a trip to it: dates, budget, notes, rating.
Trips live on a **MockAPI.io** CRUD backend; the country list keeps working offline from a file cache.

| ![Countries](docs/screenshot_catalogue.png) | ![My trips](docs/screenshot_trips.png) |
|---|---|
| _screenshot placeholder — add `docs/screenshot_catalogue.png`_ | _screenshot placeholder — add `docs/screenshot_trips.png`_ |

## Run it
```
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define=USE_FAKES=true --dart-define=FAKE_FAIL=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=releases/1.0.1+2/symbols --dart-define-from-file=env/prod.json
```
1. offline demo (defence machine): deterministic fake countries and trips, no network
2. the same, but every request fails — shows the error states with Retry
3. real APIs; put your MockAPI host into `env/local.json` first (see TEAM.md → Backend)
4. signed release APK (needs `android/key.properties` + the keystore, both gitignored)

Login: any email with `@` and a password of 8+ characters; `wrongpass` shows the server-error message.

## Architecture (five lines)
- `lib/features/<catalogue|trips|auth|settings>/` — model, repository (interface + `Http…` + `Fake…`), ChangeNotifier, screens; one class per file.
- `lib/core/api/` — `ApiClient`: `Uri.https`, 10 s timeout, Bearer token from secure storage, debug-only `log(name: 'api')`; sealed `ApiException` (6 subclasses).
- `lib/core/storage/` (token), `lib/core/env.dart` (the only `fromEnvironment`), `lib/core/widgets/` (shared loading / error / empty views), `lib/core/routes.dart`.
- `lib/main.dart` is the only composition root: reads settings + token before `runApp`, picks `Http…` or `Fake…` by `USE_FAKES`.
- Storage: token → flutter_secure_storage; settings + photo path → shared_preferences; countries cache + photo → documents directory.

## Tests
`flutter test` — **53 tests**, offline, ~3 s of test time: fromJson valid / wrong type / round trip for both models, ApiClient mappings (401, 404, 422, 500, SocketException, not-JSON, POST≠201), repositories with `MockClient` (cache fallback, 404-as-empty, field name in `BadResponseException`), two+ rules per ChangeNotifier, validators, `durationDays` / `daysLeft`, widget tests for both lists (error + Retry), the form (PopScope, Save returns the trip) and the auth gate.

## Team
| Area | Owner | Reviewer |
|---|---|---|
| catalogue, core/api, core/widgets, settings | Mukhamedali Daniyaruly | [partner] |
| trips, auth, core/storage, tests | [partner] | Mukhamedali Daniyaruly |
| release | both | each other |

Full table, workflow and contributions: [TEAM.md](TEAM.md).

## Decisions
- The catalogue searches through the API's own `/name/{query}` endpoint on the keyboard's Search/Done, never by filtering a list fetched whole. — Mukhamedali Daniyaruly
- REST Countries shut down v1–v4 (v5 needs an account and a key), so the app downloads the same v3.1 dataset from the project's own source repo (`gitlab.com/restcountries/...countriesV3.1.json`, 250 countries, no key) and filters by name/region in `HttpCountryRepository`. — Mukhamedali Daniyaruly
- A 404 from a name search is mapped to an empty list in the repository, so the user sees "No countries match" instead of an error. — Mukhamedali Daniyaruly
- `ApiException` is sealed and `ErrorView.messageFor` switches on it without a `default`, so a new subclass does not compile until it has a message. — Mukhamedali Daniyaruly
- `fromJson` reads every field through `json.read<T>('field')`, which throws a `TypeError` naming the field, and the repository turns it into `BadResponseException('resource: field …')`. — Mukhamedali Daniyaruly
- Only the countries list is cached to a file and the banner appears only when `fromCache` is true; trips show an honest offline error instead of a stale editable list. — Mukhamedali Daniyaruly
- Settings are read in `main()` before `runApp`, so the dark theme never flashes light on start. — Mukhamedali Daniyaruly
- The trips list changes only after the server answers: create and update insert the object the server returned, delete removes the row after 200/204. — [partner]
- `durationDays` and `daysLeftFrom(today)` live in `Trip`; `today` is a parameter so the test does not depend on the clock. — [partner]
- Every form rule (end after start, budget ≥ 0, two-letter code) is a static method in `TripValidators` with its own unit test. — [partner]
- The fake repositories keep the same rules as the server (ids from the "server", 404 on an unknown id) and can fail on demand with `fail` / `FAKE_FAIL`. — [partner]

## Pre-release checklist (14 boxes)
- [x] 1. applicationId `kz.mukhamedali.travelplanner`, namespace the same — `android/app/build.gradle.kts`
- [x] 2. versionCode / versionName / minSdk / targetSdk from `flutter.*` — `build.gradle.kts`
- [x] 3. version bumped to `1.0.1+2` — `pubspec.yaml`, `CHANGELOG.md`
- [ ] 4. upload keystore generated, kept outside the project, backed up — _to do: copy `android/key.properties` + the `.jks`_
- [x] 5. `*.jks`, `*.keystore`, `android/key.properties`, `env/*.local.json`, `releases/**/symbols/` ignored — `.gitignore`
- [ ] 6. release signed with our key (`keytool -printcert -jarfile` output in `docs/`) — _to do after the build_
- [x] 7. hosts baked in at build time — `--dart-define-from-file=env/prod.json`, `lib/core/env.dart`
- [x] 8. no developer-only UI in release; logs only under `kDebugMode` — `api_client.dart`
- [x] 9. INTERNET (+ CAMERA) in the main manifest, iOS usage strings — `src/main/AndroidManifest.xml`, `Info.plist`
- [x] 10. own adaptive icon — `assets/icon/`, `dart run flutter_launcher_icons`
- [x] 11. own splash incl. Android 12 — `dart run flutter_native_splash:create`
- [x] 12. display name "Travel Planner" — `android:label`, `CFBundleDisplayName`
- [ ] 13. `--obfuscate --split-debug-info` build, symbols archived per version — _to do: `releases/1.0.1+2/symbols/`_
- [ ] 14. installed from the APK on a real phone over mobile data, About shows `1.0.1 (2) · release · prod` — _to do: `docs/screenshot_about_release.png`_

## Quality
```
$ dart format .
Formatted 62 files (0 changed) in 0.10 seconds.
$ flutter analyze
No issues found! (ran in 7.7s)
$ flutter test
00:03 +53: All tests passed!
$ ./tool/check_layers.sh
(no output)
```
`grep -rn "catch (e) {}" lib` → nothing; `grep -rln fromEnvironment lib` → `lib/core/env.dart` only.

More: [docs/trace.md](docs/trace.md) (annotated planted crash), [docs/packages.md](docs/packages.md) (package verdicts), [CHANGELOG.md](CHANGELOG.md).
