# Changelog

## v1.1.0 (build 3) — Final Project
- New feature **expenses**: log what you spend on a trip (title, amount, category, note); MockAPI resource `expenses` filtered by `tripId`.
- Expenses screen: "spent of budget" card with a progress bar, "left" / "over budget", totals per category; side by side at 600 px and wider.
- Trips: search by country as you type (400 ms debounce) and infinite scroll; search, paging and sorting are done by MockAPI.
- Trips list: tapping a trip opens its expenses; editing moved to the expenses screen; empty search offers "Clear search".
- Catalogue moved to countries.dev (REST Countries closed its free API): search and region filter run on the server again; the countries cache is off on the web.
- `FAKE_COLLECTION=true`: real countries with fake trips and expenses.
- A 401 from the API opens the login screen and clears the token.
- Nine screens, 74 tests. Version bumped to 1.1.0+3.


## v1.0.1 (build 2)
- Catalogue: the last good country list is cached in the documents directory and shown with an "Offline" banner when there is no connection.
- Countries API: 404 from `/name/{query}` is treated as "nothing found" (empty state), not as an error.
- ApiClient decodes `bodyBytes` as UTF-8, so currency symbols (₸, €, ¥) are no longer broken.
- Trip form: end date must not be before the start date; the error shows under the end date.
- Version bumped to 1.0.1+2.

## v1.0.0 (build 1)
- Seven screens: login, countries, country detail, my trips, trip form, settings, about.
- REST Countries catalogue with search through the API and a default region filter.
- Trips with full CRUD on MockAPI (`/api/v1/trips`): create (201), edit (PUT), delete (200/204).
- Sealed `ApiException` with six subclasses; four states on both lists.
- Token in secure storage, settings in shared_preferences read before `runApp`, profile photo with the camera permission flow.
- `USE_FAKES=true` runs the whole app offline; signed release config, own icon and splash.
