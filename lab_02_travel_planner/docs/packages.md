# Package verdicts (R33)

Order of every verdict: publisher → last release → platforms → pub points → dependencies → why we keep it.
Resolved version is the one in the committed `pubspec.lock`.

> Release month and pub points change — **check each on pub.dev before the defence** and fix the line if it moved.
> Nothing below invents a date or a score that was not checked.

## dependencies
- **http 1.6.0** — verified publisher dart.dev (the Dart team), release date: check on pub.dev, all six platforms, high pub points (check), depends only on small dart.dev packages (`async`, `http_parser`, `meta`, `web`); the course's HTTP layer, and `package:http/testing.dart` gives us `MockClient` for free.
- **provider 6.1.5+1** — verified publisher dash-overflow.net (Remi Rousselet, community, recommended in the Flutter docs), release date: check on pub.dev, all six platforms, pub points: check, depends only on `collection` and `nested`; the one state library the course allows — `watch` / `read` / `select` over a `ChangeNotifier`.
- **shared_preferences 2.5.6** — verified publisher flutter.dev, recent release (check month), all six platforms, pub points: check, depends only on its own platform implementations; dark mode, default region and the photo path — small settings, not secrets.
- **flutter_secure_storage 11.2.0** — publisher steenbakker.dev (verified community maintainer, not Google), release date: check, all six platforms, pub points: check, depends on its Keychain / Keystore platform packages; the only place the token lives.
- **path_provider 2.1.6** — verified publisher flutter.dev, release date: check, all six platforms, pub points: check, only its platform implementations; gives `getApplicationDocumentsDirectory()` for the countries cache and the profile photo.
- **image_picker 1.2.4** — verified publisher flutter.dev, release date: check, Android / iOS / web / macOS / Windows / Linux, pub points: check, only platform implementations; camera and gallery for the profile photo.
- **permission_handler 13.0.2** — verified publisher baseflow.com (a company), release date: check, Android / iOS / Windows / web, pub points: check, only its platform implementations; the camera permission flow including `permanentlyDenied → openAppSettings()`. On iOS it also needs the `PERMISSION_CAMERA=1` macro in the Podfile (see ПОДСКАЗКИ.md).
- **url_launcher 6.3.3** — verified publisher flutter.dev, release date: check, all six platforms, pub points: check, only platform implementations; opens the Google Maps link from the country detail.
- **package_info_plus 10.2.2** — verified publisher fluttercommunity.dev (Flutter Community "plus" plugins), release date: check, all six platforms, pub points: check, small dependency set (`http`, `path`, `web`, `win32` on Windows — check); version and build number on the About screen.

## dev_dependencies
- **flutter_test** (SDK) — ships with Flutter, no pub.dev page; unit and widget tests.
- **flutter_lints 6.0.0** — verified publisher flutter.dev, release date: check, platform-independent, depends only on `lints`; the lint set behind `flutter analyze: 0 issues`.
- **flutter_launcher_icons 0.14.4** — publisher fluttercommunity.dev, release date: check, a build-time tool (runs on the dev machine, not in the app), pub points: check, depends on `image`, `yaml`, `args`…; generates the adaptive Android icon and the iOS icon set from `assets/icon/`.
- **flutter_native_splash 2.4.8** — publisher jonhanson.net (verified, community), release date: check, build-time tool for Android / iOS / web, pub points: check, depends on `image`, `xml`, `yaml`…; generates the splash including the Android 12 variant.
- **shared_preferences_platform_interface 2.4.2** — verified publisher flutter.dev, release date: check, platform-independent; only for `InMemorySharedPreferencesAsync` in tests, so settings tests run without a device.

## Not added on purpose
- `dio`, `retrofit`, `json_serializable`, `freezed`, `riverpod`, `bloc` — the brief asks for `http` + hand-written `fromJson` + `ChangeNotifier`; codegen and extra state libraries would hide exactly the code we defend.
- `intl` — the only date format we need is `yyyy-MM-dd` (`Trip.formatDate`).
