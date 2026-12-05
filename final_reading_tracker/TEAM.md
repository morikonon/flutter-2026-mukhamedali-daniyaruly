# TEAM

## Owners
| Area | Owner | Reviewer |
|---|---|---|
| `lib/features/books/` (+ tests) | Mukhamedali Daniyaruly | [partner] |
| `lib/features/goals/` (+ tests) | Mukhamedali Daniyaruly | [partner] |
| `lib/features/shelf/` (+ tests) | [partner] | Mukhamedali Daniyaruly |
| `lib/features/auth/` (+ tests, auth gate test) | [partner] | Mukhamedali Daniyaruly |
| `lib/features/settings/`, `lib/features/home/` | [partner] | Mukhamedali Daniyaruly |
| `lib/core/api/` (ApiClient, exceptions, JSON reading) | Mukhamedali Daniyaruly | [partner] |
| `lib/core/storage/`, `lib/core/env.dart` | [partner] | Mukhamedali Daniyaruly |
| `lib/core/widgets/`, `lib/core/routes.dart`, `lib/app.dart`, `lib/main.dart` | Mukhamedali Daniyaruly | [partner] |
| `test/support/`, `test/core/`, `tool/check_layers.sh` | Mukhamedali Daniyaruly | [partner] |
| Release (android/, ios/, icons, splash, env/, CHANGELOG) | [partner] | Mukhamedali Daniyaruly |
| Docs (README, PROPOSAL, docs/) | shared | shared |

## Workflow
- Branches: `feature/<name>` (e.g. `feature/books-paging`, `feature/shelf-form`), one feature per branch.
- Every change reaches `main` through a pull request; the **other** person reviews and merges.
- At least one review comment per PR that changed something; no direct pushes to `main`.
- Before a PR: `dart format .`, `flutter analyze`, `flutter test`, `./tool/check_layers.sh` all clean.

## Backend
- **Catalogue:** Open Library (public, read-only) — `https://openlibrary.org` (`/search.json`, `/works/{id}.json`).
- **Collection:** MockAPI.io — base URL `https://YOUR_ID.mockapi.io/api/v1`, resources `/shelf` and `/sessions`.
  The host is passed as `--dart-define=SHELF_HOST=<id>.mockapi.io` (see `env/*.json`); replace `YOUR_ID` after creating the project.

## Contributions
_Paste the output of `git shortlog -sn` here on the day of the defence (neither name below 35 %)._

```
(pending)
```

## Decisions
The full list with rejected alternatives is in [docs/decisions.md](docs/decisions.md). Short version:
1. One `ApiClient` per host; the token is sent only to our own backend — Mukhamedali Daniyaruly.
2. `FieldTypeError` names the broken JSON field — Mukhamedali Daniyaruly.
3. Search page cache in a JSON file in the documents directory — Mukhamedali Daniyaruly.
4. Sessions are a second MockAPI resource, not derived from shelf entries — Mukhamedali Daniyaruly.
5. Shelf list changes only after the server answers — [partner].
6. Navigator is rebuilt on sign-in change (`ValueKey(signedIn)`) — [partner].
7. Fake auth accepts only `@kbtu.kz` emails — [partner].
8. One `FakeFailure` switch drives every fake for the offline demo — Mukhamedali Daniyaruly.
