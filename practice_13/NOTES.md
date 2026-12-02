# Practice 13 — Where Things Go

## Level 1 — Layers
- `tool/check_layers.sh` prints nothing: `package:http` lives only in `core/api/api_client.dart` (`ApiClient` creates its own `http.Client` unless a test passes one), `package:flutter/material` never appears in a model or repository.
- Break it on purpose: `import 'package:http/http.dart' as http;` in `users_screen.dart` compiles and runs, but the script prints `lib//features/users/users_screen.dart`. The compiler has no opinion about layers — the script does.

## Level 2 — Interfaces and fakes
- `grep -rn "HttpUserRepository(" lib/` → the call is only in `main.dart:26`; the other line is the constructor declaration in `user_repository.dart`.
- Against the old model that built its own repository, the first line I cannot write is the **arrange** step: `UsersModel(FakeUserRepository(fail: true))` — the old constructor took no repository, so there is nowhere to pass the fake, and the test would hit the real network.

## Level 4 — Widgets, not methods
- A widget can be `const` (skipped on rebuild), has its own `BuildContext` and rebuild scope, shows up by name in DevTools, and can be pumped alone in a test.
- A `_buildHeader()` method is just part of the parent's `build`: it rebuilds every time the parent does and is invisible to DevTools and tests.

## Level 5 — The planted trace
Planted: user 2 in `FakeUserRepository` with `"geo": {"lat": -37.3159, ...}` (a number, not a string). Real output:
```
type 'double' is not a subtype of type 'String' in type cast           ← 1. the message
#0      new Geo.fromJson (package:practice_13/features/users/user.dart:65:35)   ← 2. first frame: line 65, column 35
#1      new Address.fromJson (package:practice_13/features/users/user.dart:51:14)
#2      new User.fromJson (package:practice_13/features/users/user.dart:28:22)
#3      FakeUserRepository._users (package:practice_13/features/users/fake_user_repository.dart:40:40)
<asynchronous suspension>
#4      FakeUserRepository.getAll (package:practice_13/features/users/fake_user_repository.dart:45:15)
<asynchronous suspension>
#5      UsersModel.load (package:practice_13/features/users/users_model.dart:22:22)   ← 3. the path ends in the model
<asynchronous suspension>
```
- Data that went in: field `address.geo.lat` of user id 2 ("Timur Bekov") — `-37.3159` as a JSON number; column 35 is `json['lat'] as String`.
- `#0` is the right place to **throw** — the cast is a claim about the JSON, and it failed exactly where the claim is made. It is the wrong place to **fix** — `Geo` cannot know what the screen should show; the repository is the boundary with the server, so `HttpUserRepository._parse` turns the `TypeError` into `BadResponseException` and the screen shows "Unexpected response" instead of crashing.
- Reproduced: `user_test.dart` → `Geo.fromJson` with a numeric lat `throwsA(isA<TypeError>())`; fixed behaviour: `user_repository_test.dart` → `lat as a number → BadResponseException`.
