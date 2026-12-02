# Interview prep — twenty questions in three sentences

Format: definition · where it lives in my code · one level deeper. ⭐ = took over 40 s or started with "it depends" (fill after pair practice).
Code paths refer to `practice_14/lib/`.

1. **StatelessWidget vs StatefulWidget.** A StatelessWidget is a pure function of its constructor and inherited data; a StatefulWidget keeps a `State` object that survives rebuilds. `UsersScreen` is stateless (state lives in `UsersModel`), `LoginScreen` is stateful because it owns controllers and `_busy`. The widget is recreated on every rebuild, the `State` is not — that is why controllers live in `State`.
2. **BuildContext.** It is the widget's location in the element tree, used to look things up above it. `context.watch<UsersModel>()` in `users_screen.dart` walks up to the `MultiProvider` from `main.dart`. A context below a `Navigator.push` cannot see providers placed inside the previous route — so providers go above `MaterialApp`.
3. **When does build() run?** On first insert, on `setState`/`notifyListeners` of something it watches, and when an inherited dependency (theme, MediaQuery) changes. `App.build` in `app.dart` reruns when `SettingsModel.dark` changes. It can run 60 times a second, so no I/O and no `Future` creation inside it.
4. **setState.** It marks the `State` dirty and schedules a rebuild on the next frame; the closure only mutates fields. `_LoginScreenState._submit` sets `_busy` before and after the await. Calling it after `dispose` throws — that is what the `mounted` check prevents.
5. **Keys.** A key tells Flutter which element belongs to which widget when siblings of the same type move. `GlobalKey<FormState>` in `login_screen.dart` reaches the form's state to call `validate()`. In a reorderable list without `ValueKey(id)` the state (a checkbox, a text field) sticks to the position, not the item.
6. **const constructors.** A const widget is built once at compile time and is identical on every rebuild. `const SettingsScreen()`, `const Text('Retry')` across the screens. Flutter skips rebuilding a subtree whose widget is the identical instance — free performance, which is why the analyzer has `prefer_const_constructors`.
7. **Future vs Stream, async/await.** A Future is one value later, a Stream is many values over time; `await` pauses the function, not the app. `UsersModel.load` awaits `_repo.getAll()`. An unawaited Future swallows its error — `unawaited_futures` is enabled in `analysis_options.yaml` to catch that.
8. **FutureBuilder and why the future is a field.** FutureBuilder rebuilds on the future's states (waiting / data / error). In `about_screen.dart` `_info = PackageInfo.fromPlatform()` is a `State` field. Created inside `build`, every rebuild would start a new future and the screen would flicker back to "waiting" forever.
9. **Provider and ChangeNotifier.** A ChangeNotifier holds state and calls `notifyListeners()`; Provider puts it into the tree so any widget below can read it. `UsersModel`, `SettingsModel`, `AuthModel` in `main.dart`'s `MultiProvider`. The model has no `BuildContext` and no Flutter widgets, so it is unit-tested without a screen (`users_model_test.dart`).
10. **watch / read / select.** `watch` subscribes and rebuilds on every notify; `read` takes the value once without subscribing; `select` rebuilds only when one picked field changes. `context.watch<SettingsModel>()` in `build`, `context.read<AuthModel>().logout()` in `onTap` in `settings_screen.dart`. `watch` in a callback throws (outside build), `read` in build means the screen never updates.
11. **Navigator.** A stack of routes: `push` adds a screen, `pop` returns (optionally with a value). `SettingsScreen._push` opens About; Sign out calls `popUntil((r) => r.isFirst)`. `showDialog<String>` is also a route, so `Navigator.pop(ctx, host)` returns the picked host to `_pickHost`.
12. **Hot reload vs hot restart.** Reload injects new code and keeps the state; restart reruns `main()` with fresh state. Changing `pubspec` version or the dev host needs a restart because they are read in `main()`. `--dart-define` values need a full rebuild — they are compiled in.
13. **HTTP and errors.** `http.get` returns a Response; you check `statusCode` yourself, the package does not throw on 404. `ApiClient._check` maps 401/404/5xx to a `sealed ApiException`, and `SocketException`/timeout to `NoConnectionException`. Because it is sealed, the `switch` in `users_screen.dart` fails to compile if a new case is not handled.
14. **JSON int vs double.** `jsonDecode` gives `int` for `1` and `double` for `1.0` — the type depends on how the server wrote the number. In `user.dart` I cast `json['id'] as num` and call `.toInt()`, never `as int` on a field that could be `1.0`. A `TypeError` from a cast is turned into `BadResponseException` in `HttpUserRepository._parse`, so the screen shows an error instead of a red crash.
15. **Null safety.** Types are non-nullable by default; `?` allows null, `!` asserts not-null and crashes if wrong. `User.phone` is `String?` and the detail screen shows the tile only `if (phone != null)`. I avoid `!` after an `await` on a device API — the result may legitimately be null (Cancel in `image_picker`).
16. **Where to store what.** Settings → `shared_preferences`, secrets → `flutter_secure_storage`, data → a file in the documents directory. `SettingsModel`, `SecureStore`, `UsersCache`. Prefs are a plain XML/plist — a token there is readable from a backup.
17. **mounted.** After an `await` the widget may be gone; `mounted` (or `context.mounted`) says whether `context` is still safe. `_pickHost` in `settings_screen.dart` checks it twice, after each await. Without it you get "setState called after dispose" or a SnackBar on a dead context.
18. **Unit vs widget test.** A unit test runs a function or class with no UI; a widget test pumps a widget in a fake environment without an emulator. `users_model_test.dart` vs `users_screen_test.dart`. Both work only because dependencies come through constructors — `FakeUserRepository` and `MockClient` replace the network.
19. **dispose.** It releases what a `State` owns: controllers, subscriptions, focus nodes. `_LoginScreenState.dispose` disposes both `TextEditingController`s. Forgetting it leaks listeners; disposing something you did not create (e.g. a model from Provider) breaks other screens.
20. **Debug, profile, release.** Debug = JIT, asserts, hot reload, slow; profile = AOT with DevTools; release = AOT, no asserts, obfuscatable. `about_screen.dart` shows the mode via `kReleaseMode`/`kProfileMode`; the dev host tile exists only under `kDebugMode`. Release also drops the debug manifest — which is why `INTERNET` must be in the main manifest.

## Recording notes (5 answers)
- Change 1: [ ]
- Change 2: [ ]

## Stories

### A bug (five beats)
- **Symptom:** after taking a new profile photo the avatar still showed the old picture — until the app was restarted.
- **Wrong first guess:** the file was not saved; I added a `print` after `copy` — the file on disk was new.
- **What found it:** the path was the same every time (`avatar.jpg`), and Flutter's `ImageCache` keys `FileImage` by path, so it returned the cached old bytes.
- **Fix:** `await FileImage(saved).evict()` before updating the model (`profile_screen.dart`).
- **Habit:** when the data is right but the screen is wrong, look for a cache between them first.

### A design decision
`ApiClient` takes `http.Client` (optional) and `HttpUserRepository` takes `ApiClient` through the constructor. The alternative was calling `http.get` directly inside the repository — shorter, but then a test needs the real network. With injection, `MockClient` returns a 404 or throws `SocketException` in milliseconds, and there are six repository tests that run offline.

### What I would do differently
I would write `FakeUserRepository` and the `UserRepository` interface on day one. In Practices 11–12 `UsersModel` depended on the concrete class, so early tests had to fake the cache and the HTTP client instead of the repository, and demo mode only appeared in Practice 14 as `USE_FAKES`.
