# TEAM — Travel Planner (Final Project)

Pair: **Mukhamedali Daniyaruly** and **[partner]** (replace `[partner]` with the real name everywhere before the first PR).

Split: **by feature** — Mukhamedali owns catalogue + `core/api`; [partner] owns trips + auth + `core/storage`; settings and release are shared.

## Owners
| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/catalogue/` + `test/features/catalogue/` | Mukhamedali Daniyaruly | [partner] |
| `lib/features/trips/` + `test/features/trips/` | [partner] | Mukhamedali Daniyaruly |
| `lib/features/expenses/` + `test/features/expenses/` | [partner] | Mukhamedali Daniyaruly |
| `lib/features/auth/` + `test/features/auth/` | [partner] | Mukhamedali Daniyaruly |
| `lib/features/settings/` + `test/features/settings/` | Mukhamedali Daniyaruly | [partner] |
| `lib/core/api/` + `test/core/api/` | Mukhamedali Daniyaruly | [partner] |
| `lib/core/storage/`, `lib/core/env.dart`, `env/` | [partner] | Mukhamedali Daniyaruly |
| `lib/core/widgets/`, `lib/core/routes.dart`, `lib/main.dart`, `lib/app.dart`, `test/app_test.dart` | Mukhamedali Daniyaruly | [partner] |
| tests overall, `tool/check_layers.sh` | [partner] | Mukhamedali Daniyaruly |
| release (signing, icon, splash, versions, GitHub Releases) | Mukhamedali Daniyaruly + [partner] | each other |

Each person owns one feature end-to-end (model, repository, ChangeNotifier, screens, tests): catalogue — Mukhamedali, trips — [partner].

## Workflow
- Branches: `feature/<name>` (e.g. `feature/trips-crud`, `feature/catalogue-cache`), one feature or fix per branch.
- Every change reaches `main` through a pull request; the **other** person reviews and leaves at least one comment on every PR that changed something.
- The reviewer merges after approval; nobody merges their own PR. `main` is protected (no direct pushes).
- Commit messages name the change (`add offline cache for countries`), never `fix`, `wip`, `final`.
- Before a PR: `dart format .`, `flutter analyze`, `flutter test`, `./tool/check_layers.sh` — all clean.

## Contributions
Paste the output of `git shortlog -sn` here on the day of the defence (neither name below 35 %):
```
(placeholder — run: git shortlog -sn)
```

## Decisions
1. REST Countries as the catalogue and MockAPI.io as the collection backend — public, HTTPS, no setup on the phone. — Mukhamedali Daniyaruly
2. One `ApiClient` per host (countries, trips) sharing one `SecureStore`; the token is added only there. — Mukhamedali Daniyaruly
3. `ApiException` is sealed with six subclasses; `ErrorView.messageFor` switches on it with no `default`. — Mukhamedali Daniyaruly
4. 404 from `/name/{query}` means "nothing found" and becomes an empty list in the repository. — Mukhamedali Daniyaruly
5. Only the countries list is cached in a file; trips show an honest error offline, because a stale editable list would lie. — Mukhamedali Daniyaruly
6. The trips list changes only after the server answers (create/update use the returned object, delete removes after 200/204). — [partner]
7. `Trip.durationDays` / `daysLeftFrom(today)` live in the model; `today` is a parameter so tests do not depend on the clock. — [partner]
8. Form rules live in `TripValidators` so every rule has a unit test. — [partner]
9. Fake sign-in: any email + password ≥ 8 chars; `wrongpass` simulates a server rejection. — [partner]
10. Settings (dark mode, default region, photo path) in shared_preferences, read in `main()` before `runApp`. — Mukhamedali Daniyaruly

## Backend
- **Catalogue:** REST Countries v3.1 dataset — `https://gitlab.com/restcountries/restcountries/-/raw/master/src/main/resources/countriesV3.1.json` (read-only, no key; the old `restcountries.com/v3.1` API was shut down).
- **Collection:** MockAPI.io — `https://<YOUR_ID>.mockapi.io/api/v1/trips` and `https://<YOUR_ID>.mockapi.io/api/v1/expenses` (one project, two resources).

### Setting up MockAPI (must be done once by the team)
1. Sign in at mockapi.io → **New project**, API prefix `/api/v1`.
2. **New resource** named `trips` with fields: `countryCode` (String), `countryName` (String), `startDate` (String), `endDate` (String), `budget` (Number), `notes` (String), `rating` (Number), `status` (String). `id` is created automatically.
3. **Second resource** named `expenses` with fields: `tripId` (String), `title` (String), `amount` (Number), `category` (String: food / transport / stay / fun / other), `date` (String, `yyyy-MM-dd`), `note` (String).
4. Copy the project host (e.g. `65f1a2b3c4d5e6f7a8b9c0d1.mockapi.io`) into `env/prod.json` and `env/local.json` as `TRIPS_HOST`.
5. Delete any faker-generated rows or make sure `status` is `planned` or `done` and dates are `yyyy-MM-dd` — otherwise the app shows "Unexpected response" (that is `BadResponseException` doing its job).
6. Take Postman screenshots of GET / POST / PUT / DELETE on `trips`, GET `expenses?tripId=1` and of `GET https://gitlab.com/restcountries/restcountries/-/raw/master/src/main/resources/countriesV3.1.json` into `docs/`.
