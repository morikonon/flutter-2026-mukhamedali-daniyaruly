# Users — a Flutter REST client

A users directory for the jsonplaceholder API that keeps working offline: cached list, secure sign-in, profile photo, signed release APK.

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|

## Run it
```
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```
1. defaults: `local`, public host
2. demo mode: two fake users, no network needed
3. local environment from a file
4. production release build

Release APK (arm64): see **Releases** → v1.0.1 — install on any Android phone.

Full release command (Level 5):
```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

## Architecture (five lines)
- `features/<name>/` — screen, ChangeNotifier, repository, per feature
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException; `core/env.dart` — the only `fromEnvironment`
- repositories behind interfaces (`HttpUserRepository`, `FakeUserRepository`); `main.dart` is the only composition root
- storage: shared_preferences (settings, dev host), secure storage (token), file cache (users.json)
- `flutter test`: 12 tests — models, error mapping, cache fallback, one widget test

## Team
| Area | Owner | Reviewer |
|---|---|---|
| users, settings, release | Mukhamedali Daniyaruly | [name] |

## Pre-release checklist (14 boxes)
- [x] 1. applicationId `kz.mukhamedali.users`, namespace the same — `android/app/build.gradle.kts`
- [x] 2. versionCode / versionName / minSdk / targetSdk from `flutter.*` — `build.gradle.kts`
- [x] 3. version bumped to `1.0.1+2` — `pubspec.yaml`
- [ ] 4. upload key outside the project, backed up — `~/upload-keystore.jks`, backup location in NOTES.md
- [x] 5. `*.jks`, `*.keystore`, `android/key.properties` ignored — `.gitignore`
- [ ] 6. release signed with my key, not debug — `keytool -printcert` output in NOTES.md
- [x] 7. host baked in at build time — `--dart-define-from-file=env/prod.json`
- [x] 8. developer-only UI hidden in release — `kDebugMode` in `settings_screen.dart`
- [x] 9. INTERNET in the main manifest — `src/main/AndroidManifest.xml`
- [x] 10. own adaptive icon — `assets/icon/`, `dart run flutter_launcher_icons`
- [x] 11. own splash incl. Android 12 — `dart run flutter_native_splash:create`
- [x] 12. display name "Users" — `android:label`, `CFBundleDisplayName`
- [ ] 13. obfuscated build, symbols archived — `releases/1.0.1+2/`
- [ ] 14. installed from file on a real phone over mobile data — `screenshot_about_release.png`

## Quality
```
$ flutter analyze
No issues found!
$ dart format .
Formatted 24 files (0 changed)
$ flutter test
00:04 +12: All tests passed!
$ tool/check_layers.sh
(nothing)
```
