# PROPOSAL — Travel Planner

**The user and the sentence.** A KBTU student plans a trip abroad, keeps its budget, and sees how much money is left while travelling.

**Features** (each a folder under `lib/features/`, one owner each)
| Feature | What it does | Owner |
|---|---|---|
| catalogue | every country, search, region filter, offline cache | Mukhamedali Daniyaruly |
| trips | CRUD on MockAPI, server search as you type, infinite scroll | [partner] |
| expenses | expenses per trip, budget left, totals per category | [partner] |
| auth + settings | login gate, token, dark mode, default region, photo, About | Mukhamedali Daniyaruly |

**Screens** (9)
login (form states) · countries (loading / error / empty / list, stale banner) · country detail · my trips (four states, search, paging) · trip form (validation, PopScope) · expenses (four states, budget card, two layouts at 600 px) · expense form (validation) · settings · about.

**Data**
- Catalogue: REST Countries v3.1 dataset (public, read-only).
- Collection: MockAPI.io, one project with `trips` and `expenses`.
- `Trip(id, countryCode, countryName, startDate, endDate, budget, notes?, rating?, status)`.
- `Expense(id, tripId, title, amount, category, date, note?)`; `tripId` links it to a trip; nullable `note`.

**Storage and device.** Token → secure storage; dark mode, region, photo path → shared_preferences; countries cache → file in the documents directory; camera for the profile photo.

**Split.** A: catalogue + core/api + settings + release. B: trips + expenses + auth + tests. Each demos their own features.

**Risks**
1. REST Countries changes its API again (it already closed v1–v4) → the catalogue reads the same dataset file; the repository is the only place to change.
2. MockAPI is down in the exam room → the whole app runs with `--dart-define=USE_FAKES=true`.
