# TEAM — Travel Planner (Final Project)

Team of two. Endterm and Final are the same project: it is submitted for the Endterm and defended at the Final.

Split: **by feature** — every person owns one area end to end (model, repository, ChangeNotifier, screens, tests) and reviews another person's area.

## Members
| Student | ID | Owns | Reviews |
|---|---|---|---|
| Mukhamedali Daniyaruly | 23B031269 | catalogue, trips (CRUD, form, validators, server search and paging), `core/api`, `core/widgets`, `main.dart` / `app.dart`, release | expenses, auth, settings |
| Tursynkhan Alikhan | 23B030407 | expenses (model, repositories, budget screen, form), auth, settings, `core/storage`, `env`, tests and `tool/check_layers.sh` | catalogue, trips, core |

## Owners by folder
| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/catalogue/` + tests | Mukhamedali Daniyaruly | Tursynkhan Alikhan |
| `lib/core/api/`, `lib/core/widgets/`, `lib/core/routes.dart`, `lib/main.dart`, `lib/app.dart` | Mukhamedali Daniyaruly | Tursynkhan Alikhan |
| `lib/features/trips/` + tests | Mukhamedali Daniyaruly | Tursynkhan Alikhan |
| `lib/features/expenses/` + tests | Tursynkhan Alikhan | Mukhamedali Daniyaruly |
| `lib/features/auth/`, `lib/features/settings/` + tests, `test/app_test.dart` | Tursynkhan Alikhan | Mukhamedali Daniyaruly |
| `lib/core/storage/`, `lib/core/env.dart`, `env/` | Tursynkhan Alikhan | Mukhamedali Daniyaruly |
| tests overall, `tool/check_layers.sh` | Tursynkhan Alikhan | Mukhamedali Daniyaruly |
| release (signing, icon, splash, versions, GitHub Releases) | Mukhamedali Daniyaruly | Tursynkhan Alikhan |

## Workflow
- Branches: `feature/<name>` (e.g. `feature/trips-crud`, `feature/catalogue-cache`), one feature or fix per branch.
- Every change reaches `main` through a pull request; the **reviewer from the table above** reviews and leaves at least one comment on every PR that changed something.
- The reviewer merges after approval; nobody merges their own PR. `main` is protected (no direct pushes).
- Commit messages name the change (`add offline cache for countries`), never `fix`, `wip`, `final`.
- Before a PR: `dart format .`, `flutter analyze`, `flutter test`, `./tool/check_layers.sh` — all clean.

## Contributions
Paste the output of `git shortlog -sn` here on the day of the defence (every member has commits in their own area):
```
(placeholder — run: git shortlog -sn)
```

## Decisions
1. countries.dev as the catalogue (REST Countries closed its free versions) and MockAPI.io as the collection backend — public, HTTPS, no key. — Mukhamedali Daniyaruly
2. One `ApiClient` per host (countries, trips) sharing one `SecureStore`; the token is added only there. — Mukhamedali Daniyaruly
3. `ApiException` is sealed with six subclasses; `ErrorView.messageFor` switches on it with no `default`. — Mukhamedali Daniyaruly
4. 404 from `/name/{query}` means "nothing found" and becomes an empty list in the repository. — Mukhamedali Daniyaruly
5. Only the countries list is cached in a file; trips show an honest error offline, because a stale editable list would lie. — Mukhamedali Daniyaruly
6. The trips list changes only after the server answers (create/update use the returned object, delete removes after 200/204). — Mukhamedali Daniyaruly
7. `Trip.durationDays` / `daysLeftFrom(today)` live in the model; `today` is a parameter so tests do not depend on the clock. — Mukhamedali Daniyaruly
8. Form rules live in `TripValidators` so every rule has a unit test. — Mukhamedali Daniyaruly
9. Fake sign-in: any email + password ≥ 8 chars; `wrongpass` simulates a server rejection. — Tursynkhan Alikhan
10. Settings (dark mode, default region, photo path) in shared_preferences, read in `main()` before `runApp`. — Tursynkhan Alikhan

## Backend
- **Catalogue:** countries.dev — `https://countries.dev/countries`, `/name/{q}`, `/region/{r}` (read-only, no key, CORS open).
- **Collection:** MockAPI.io — `https://6b145435aa93651fbc35ec4c.mockapi.io/api/v1/trips` and `https://6b1c3c6011ecea21e8b80a99.mockapi.io/expenses` (two MockAPI projects: the free plan limits resources, so each resource has its own host — `TRIPS_HOST`, `EXPENSES_HOST`).

### Setting up MockAPI (must be done once by the team)
1. Sign in at mockapi.io → **New project**, API prefix `/api/v1`.
2. **New resource** named `trips` with fields: `countryCode` (String), `countryName` (String), `startDate` (String), `endDate` (String), `budget` (Number), `notes` (String), `rating` (Number), `status` (String). `id` is created automatically.
3. **Second resource** named `expenses` with fields: `tripId` (String), `title` (String), `amount` (Number), `category` (String: food / transport / stay / fun / other), `date` (String, `yyyy-MM-dd`), `note` (String).
4. Copy the project host (e.g. `65f1a2b3c4d5e6f7a8b9c0d1.mockapi.io`) into `env/prod.json` and `env/local.json` as `TRIPS_HOST`.
5. Delete any faker-generated rows or make sure `status` is `planned` or `done` and dates are `yyyy-MM-dd` — otherwise the app shows "Unexpected response" (that is `BadResponseException` doing its job).
6. Take Postman screenshots of GET / POST / PUT / DELETE on `trips`, GET `expenses?tripId=1` and of `GET https://countries.dev/name/kazakhstan` into `docs/`.
