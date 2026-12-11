# Decisions

| # | Decision | Owner | Rejected alternative |
|---|---|---|---|
| 1 | Catalogue from countries.dev: search and region filter on the server | Mukhamedali Daniyaruly | REST Countries v5 — needs an account and a key on every phone |
| 2 | Trips and expenses on one MockAPI project, one shared `ApiClient` | Mukhamedali Daniyaruly | Firebase — backend SDKs are not allowed |
| 3 | Trips search, paging and sort are done by MockAPI (`search`, `page`, `limit`, `sortBy`) | Suleimen Madi | download all trips and filter in the app |
| 4 | 400 ms debounce in `TripsModel.search` | Suleimen Madi | a request on every key — floods the server |
| 5 | Infinite scroll through `NotificationListener` near the bottom | Suleimen Madi | a "Load more" button — one tap more for the user |
| 6 | Expenses are filtered on the server with `?tripId=` | Zhaxybayev Aibar | nested route `/trips/:id/expenses` — harder to set up on MockAPI |
| 7 | `ExpensesModel` joins the trip budget with expenses (total, left, progress) | Zhaxybayev Aibar | calculating in `build()` — no test possible |
| 8 | `ExpensesModel` is created per trip by the route and disposed with the screen | Zhaxybayev Aibar | one global model — would mix expenses of different trips |
| 9 | Category icons live in `expense_tile.dart`, the enum has only labels | Zhaxybayev Aibar | icons in the enum — the model would import Flutter |
| 10 | 404 on a search or on a trip without expenses means an empty list | Suleimen Madi | showing "Not found" as an error |
| 11 | Sealed `ApiException`, `ErrorView.messageFor` switches with no `default` | Mukhamedali Daniyaruly | `catch (e)` with one generic message |
| 12 | Only the countries list is cached to a file, trips and expenses show an honest offline view | Mukhamedali Daniyaruly | caching everything — a stale editable list would lie |
| 13 | Settings read in `main()` before `runApp` | Tursynkhan Alikhan | reading in `initState` — the theme flashes |
| 14 | Every form rule is a static method in `…Validators` with a unit test | Suleimen Madi | inline lambdas in the form |
| 15 | `USE_FAKES=true` runs every screen offline with deterministic data | all four | demo only against the real API |
