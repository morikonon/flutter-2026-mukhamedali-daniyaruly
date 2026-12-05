# Packages (R33)

Versions are the ones resolved in `pubspec.lock` (committed). Publisher and platforms are as known when the project was set up;
**release date, pub points and likes: check on pub.dev before the defence** and fill in the blanks — they change with every release.

| Package | Locked | Publisher | Platforms | Release date / points | Direct deps (main) | Verdict |
|---|---|---|---|---|---|---|
| http | 1.6.0 | dart.dev | all | check on pub.dev before defence | async, http_parser, meta, web | Keep: the course's one HTTP client, with `MockClient` for tests; lives only in core/api and repositories. |
| provider | 6.1.5+1 | dash-overflow.net (Remi Rousselet) | all | check on pub.dev before defence | collection, nested | Keep: `watch`/`read`/`select` over `ChangeNotifier`, nothing more is needed for this app. |
| shared_preferences | 2.5.6 | flutter.dev | all | check on pub.dev before defence | platform implementations | Keep: small settings (dark mode, filter, goal, onboarding, photo path) via `SharedPreferencesAsync`, read before `runApp`. |
| flutter_secure_storage | 11.2.0 | steenbakker.dev | android, ios, linux, macos, web, windows | check on pub.dev before defence | platform implementations | Keep: the token belongs in Keychain/Keystore, never in prefs. |
| path_provider | 2.1.6 | flutter.dev | all | check on pub.dev before defence | platform implementations | Keep: `getApplicationDocumentsDirectory()` for the search cache and the profile photo. |
| image_picker | 1.2.4 | flutter.dev | android, ios, linux, macos, web, windows | check on pub.dev before defence | platform implementations | Keep: camera/gallery for the profile photo, Cancel returns null. |
| permission_handler | 13.0.2 | baseflow.com | android, ios, windows, web | check on pub.dev before defence | platform implementations | Keep: the camera permission flow including `permanentlyDenied → openAppSettings()`. |
| url_launcher | 6.3.3 | flutter.dev | all | check on pub.dev before defence | platform implementations | Keep: "Open in browser" and work links; the returned bool is checked. |
| package_info_plus | 10.2.2 | fluttercommunity.dev | all | check on pub.dev before defence | ffi, http, meta, path, web… | Keep: version and build number on the About screen. |
| flutter_lints (dev) | 6.0.0 | flutter.dev | all | check on pub.dev before defence | lints | Keep: the lint baseline plus `unawaited_futures` and `avoid_print`. |
| flutter_launcher_icons (dev) | 0.14.4 | fluttercommunity.dev | dev tool | check on pub.dev before defence | image, yaml, args… | Keep: generates the adaptive icon from `assets/icon/`; not shipped in the app. |
| flutter_native_splash (dev) | 2.4.8 | jonhanson.net | dev tool | check on pub.dev before defence | image, yaml, html… | Keep: generates the native and Android 12 splash; not shipped in the app. |
| shared_preferences_platform_interface (dev) | 2.4.2 | flutter.dev | dev/test | check on pub.dev before defence | plugin_platform_interface | Keep: `InMemorySharedPreferencesAsync` makes widget tests run without a device. |

`cupertino_icons` was removed from the template: the app uses only Material icons.
