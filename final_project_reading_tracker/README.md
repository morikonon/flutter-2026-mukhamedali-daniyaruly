# KBTU Reading Tracker

> **A KBTU student finds a book, puts it on their shelf and tracks pages read toward a weekly goal.**

Flutter app (Android + iOS) · catalogue from [Open Library](https://openlibrary.org/developers/api) · own collection on MockAPI.io · version **1.1.0+3**.

## Screenshots

| Books search | Book detail | My shelf | Weekly goal |
|---|---|---|---|
| ![books](docs/screenshots/books.png) | ![detail](docs/screenshots/detail.png) | ![shelf](docs/screenshots/shelf.png) | ![goal](docs/screenshots/goal.png) |

_Placeholders — real screenshots are added from the release build. Screen recording of the main flow: `docs/demo.mp4` (to be added)._

## Run

```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter test
./tool/check_layers.sh
```

- `USE_FAKES=true` — the whole app offline against deterministic `Fake…Repository` classes (this is how it is shown on the exam machine). In this mode Settings has a "Demo: fakes fail with" switch for no connection / 503 / 404 / 401 / bad response.
- `env/local.json` / `env/prod.json` — `ENV`, `BOOKS_HOST`, `SHELF_HOST`. Replace `YOUR_ID.mockapi.io` with your MockAPI project host.

## Build the release

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=releases/1.1.0/symbols --dart-define-from-file=env/prod.json
```

Signing reads `android/key.properties` (gitignored; `storeFile`, `storePassword`, `keyAlias`, `keyPassword`).

## Architecture in five lines

1. `lib/core/` — `ApiClient` (Uri.https, 10 s timeout, status checks, JSON decode, Bearer, debug log), sealed `ApiException`, `SecureStore`, `Env`, routes, shared view widgets.
2. `lib/features/<name>/` — each feature has its model(s), an `abstract interface` repository with `Http…` and `Fake…`, one `ChangeNotifier`, its screens.
3. Screens `watch` notifiers in `build`, `read` them in callbacks, `select` small values (shelf badge, filter chips, "on shelf" mark); notifiers never see `BuildContext`.
4. `main.dart` is the only composition root: reads settings and the token before `runApp`, picks `Http…` or `Fake…` by `USE_FAKES`.
5. The auth gate in `app.dart`: onboarding → login → tabs (Books · My shelf · Goal); a 401 or sign-out rebuilds the navigator to login.

## Tests

**64 tests, all green, offline, ~6 s** (`flutter test`): fromJson valid / wrong type for every model, two+ rules per ChangeNotifier, MockClient 404 / 500 / SocketException / 401, debounce and paging, the join (F5), the progress getter, the cross-field validator, one widget test per feature and the auth gate.

## Team

| Person | Owns | Demos |
|---|---|---|
| Mukhamedali Daniyaruly | `books`, `goals`, core/api, core/widgets, tests infrastructure | search → detail → weekly goal |
| [partner] | `shelf`, `auth`, `settings`, storage, release | login → add to shelf → edit → delete |

Details: [TEAM.md](TEAM.md) · Proposal: [PROPOSAL.md](PROPOSAL.md) · **Decisions: [docs/decisions.md](docs/decisions.md)** · Packages: [docs/packages.md](docs/packages.md) · Stack trace: [docs/trace.md](docs/trace.md) · [CHANGELOG.md](CHANGELOG.md)

## Pre-release checklist (14 boxes)

Ticked only what is really done in this repository; the rest needs the device / GitHub / the partner.

- [x] 1. `flutter analyze` — 0 issues (output below)
- [x] 2. `dart format .` — no changes (output below)
- [x] 3. `flutter test` — 64 green offline (output below)
- [x] 4. `tool/check_layers.sh` prints nothing (output below)
- [x] 5. `applicationId kz.mukhamedali.readingtracker`, versionCode/Name from `flutter.*`, version bumped to 1.1.0+3
- [x] 6. Release signing reads `android/key.properties`; `*.jks`, `*.keystore`, `key.properties` gitignored
- [ ] 7. Own keystore generated and `keytool -printcert` output in `docs/`
- [x] 8. Own icon (adaptive), splash (incl. Android 12), app name "Reading Tracker"
- [x] 9. INTERNET + CAMERA in the main manifest; iOS usage strings
- [x] 10. `env/prod.json`; About shows version (build), mode, `Env.name`, `Env.host`
- [ ] 11. Release APK built with `--obfuscate --split-debug-info`, symbols archived in `releases/<version>/symbols/`
- [ ] 12. APK installed on a real phone over mobile data; `docs/screenshot_about_release.png`
- [ ] 13. GitHub Releases v1.0.0 and v1.1.0 with the arm64 APK, matching CHANGELOG
- [ ] 14. `git shortlog -sn` in TEAM.md, both names ≥ 35 %, every change through a reviewed PR

## Proof (pasted output)

```
$ dart format .
Formatted 89 files (0 changed) in 0.13 seconds.

$ flutter analyze
Analyzing final_project_reading_tracker...
No issues found! (ran in 8.8s)

$ flutter test
00:06 +64: All tests passed!

$ ./tool/check_layers.sh
$
```
