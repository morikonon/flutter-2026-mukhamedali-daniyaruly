# Proposal — KBTU Reading Tracker

**Status:** draft for approval in the week-12/13 practice. Scope changes after week 13 are agreed in writing at the bottom of this file.

## The user and the sentence
A KBTU student who wants to read more than the syllabus.
**"A KBTU student finds a book, puts it on their shelf and tracks pages read toward a weekly goal."**

## Features (each a folder under `lib/features/`)
| Feature | What it does | Owner |
|---|---|---|
| `books` | Open Library catalogue: search-as-you-type with debounce, infinite scroll by the API's `page`, detail with nested data, file cache | Mukhamedali Daniyaruly |
| `shelf` | The user's own collection with full CRUD on MockAPI.io: status, pages read, rating, review | [partner] |
| `goals` | Weekly pages goal + reading sessions (second MockAPI resource), progress for this week | Mukhamedali Daniyaruly |
| shared: `auth`, `settings`, `home` | login gate, settings/profile, about, tab shell | split, see TEAM.md |

## Screens (9)
1. **Onboarding** — first launch only; one "Get started" action.
2. **Login** — validation beside fields, disabled button + spinner in flight, server error under the form.
3. **Books search** — loading · error+Retry · empty+"Clear search" · data; stale banner from cache; grid at ≥600 px.
4. **Book detail** — cover, nested description/links/subjects, "on your shelf: N/M pages", Open in browser; loading · error.
5. **My shelf** — four states, status chips, menu delete asks with `showDialog<bool>`, banner with the last refresh error.
6. **Shelf entry form** — create + edit, validators (cross-field pages read ≤ total), dropdowns, date picker, PopScope.
7. **Weekly goal** — pages this week vs goal with a progress bar, sessions list in four states, log/delete session; two columns at ≥600 px.
8. **Settings / profile** — dark mode, default shelf filter, profile photo (camera permission flow), sign out.
9. **About** — version (build), mode, environment, hosts, licences.

## Data
- **Catalogue (public):** Open Library — `https://openlibrary.org/search.json?q=&page=&limit=20&fields=…` and `/works/{id}.json`; covers from `covers.openlibrary.org`.
  - `Book(key, title, authors[], firstPublishYear?, coverId?, pages?, subjects[])`
  - `BookDetail(key, title, description?` (string **or nested** `{type, value}`)`, subjects[], links[]` (**nested** `BookLink{title, url}`)`, created?` (**nested** `{type, value: DateTime}`)`)`
- **Collection (CRUD):** MockAPI.io project, base URL `https://<id>.mockapi.io/api/v1`
  - `/shelf` → `ShelfEntry(id, bookKey, title, author?, totalPages, pagesRead, status, rating?, review?, startedAt?)`
  - `/sessions` → `ReadingSession(id, pages, date, bookTitle?)`

## Storage and device
token → flutter_secure_storage · dark mode, default shelf filter, weekly goal, onboarding flag, photo path → shared_preferences · last good first page of search → JSON file in the documents directory · **device feature:** camera for the profile photo (image_picker behind permission_handler).

## Split
A — Mukhamedali Daniyaruly: `books` + `goals` + core/api + tests infrastructure; demos search → detail → weekly goal.
B — [partner]: `shelf` + auth + storage + release; demos login → add to shelf → edit → delete.
(Owner table is kept in TEAM.md.)

## Risks
1. **MockAPI free tier limits / downtime** (2 resources max, rate limits) → the app is demonstrated with `--dart-define=USE_FAKES=true`; a local Mockoon with the same routes is the backup host via `SHELF_HOST`.
2. **Open Library is slow or returns inconsistent fields** (missing `cover_i`, `description` as object or string) → 10 s timeout, file cache with stale banner, every field nullable where the API is unsure, `BadResponseException` instead of a crash.

## Scope changes
_None yet._
