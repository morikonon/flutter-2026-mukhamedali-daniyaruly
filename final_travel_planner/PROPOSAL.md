# PROPOSAL — Travel Planner

**The user and the sentence.** A KBTU student plans a trip abroad, keeps its budget, and sees how much money is left while travelling.

**Features** (each a folder under `lib/features/`, one owner each)
| Feature | What it does | Owner |
|---|---|---|
| catalogue | every country, search, region filter, offline cache | Mukhamedali Daniyaruly |
| trips | CRUD on MockAPI, server search as you type, infinite scroll | Suleimen Madi |
| expenses | expenses per trip, budget left, totals per category | Zhaxybayev Aibar |
| auth + settings | login gate, token, dark mode, default region, photo, About | Tursynkhan Alikhan |

**Screens** (9)
login (form states) · countries (loading / error / empty / list, stale banner) · country detail · my trips (four states, search, paging) · trip form (validation, PopScope) · expenses (four states, budget card, two layouts at 600 px) · expense form (validation) · settings · about.

**Data**
- Catalogue: countries.dev — public REST API with server-side search (`/name/{q}`, `/region/{r}`, `/countries`), no key.
- Collection: MockAPI.io, one project with `trips` and `expenses`.
- `Trip(id, countryCode, countryName, startDate, endDate, budget, notes?, rating?, status)`.
- `Expense(id, tripId, title, amount, category, date, note?)`; `tripId` links it to a trip; nullable `note`.

**Storage and device.** Token → secure storage; dark mode, region, photo path → shared_preferences; countries cache → file in the documents directory; camera for the profile photo.

**Split.** Mukhamedali Daniyaruly: catalogue + core/api + release. Suleimen Madi: trips. Zhaxybayev Aibar: expenses. Tursynkhan Alikhan: auth + settings + storage + tests. Each demos their own feature.

**Team:** Mukhamedali Daniyaruly (23B031269), Suleimen Madi (23B030398), Zhaxybayev Aibar (23B030353), Tursynkhan Alikhan (23B030407). Endterm and Final are the same project: submitted for the Endterm, defended at the Final.

**Risks**
1. The countries API changes or closes (REST Countries already closed v1–v4, so we moved to countries.dev) → only `HttpCountryRepository` and `Country.fromJson` change; screens stay.
2. MockAPI is down in the exam room → the whole app runs with `--dart-define=USE_FAKES=true`.
