# Practice 13 — Where Things Go

The users app from Practices 11–12 with feature-first folders, repositories behind interfaces, extracted widgets and tests.

```
lib/
  main.dart                         composition root: the only HttpUserRepository(...) call
  app.dart
  core/api/        api_client.dart, api_exception.dart
  core/storage/    secure_store.dart
  features/users/  user.dart (User, Address, Geo), user_repository.dart (interface + Http),
                   fake_user_repository.dart, users_cache.dart, users_model.dart,
                   users_screen.dart, user_detail_screen.dart,
                   widgets/ users_header, offline_banner, error_view, empty_view, user_tile
  features/auth/     auth_model.dart, login_screen.dart
  features/settings/ settings_model.dart, settings_screen.dart
  features/profile/  profile_screen.dart
test/
  fakes/fake_user_repository.dart
  features/users/ user_test, users_model_test, user_repository_test, users_screen_test
tool/check_layers.sh
```

Demo mode (no network): in `main.dart` swap the `repo` line for the commented `FakeUserRepository()` line and import `features/users/fake_user_repository.dart`.

## Quality checklist
```
$ flutter analyze
Analyzing practice_13...
No issues found!

$ dart format .
Formatted 27 files (0 changed)

$ flutter test
00:00 +10: All tests passed!

$ tool/check_layers.sh
(nothing)
```
