# Decisions (F14)

One line each: the decision — owner — the alternative we rejected and why.

1. **Two `ApiClient`s, one per host; only the shelf client gets `SecureStore`** — Mukhamedali Daniyaruly — rejected: one client sending our Bearer token to openlibrary.org too (leaks the token to a third party).
2. **`JsonField.read<T>` throws `FieldTypeError` (a `TypeError` subclass) with the field name** — Mukhamedali Daniyaruly — rejected: bare `as` casts (the error says "String is not a subtype of num" but not *which* field, so R15's "resource and field" is impossible).
3. **The sealed `ApiException` family lives in one file** — Mukhamedali Daniyaruly — rejected: one file per subclass (Dart requires subclasses of a sealed class in the same library; the only exception to "one class per file").
4. **`ApiClient` checks the expected status per method (POST → 201, DELETE → 200/204)** — Mukhamedali Daniyaruly — rejected: "any 2xx is fine" (a mock returning 200 on create would hide a broken contract).
5. **Cache the last good *first* page of search in a JSON file in `getApplicationDocumentsDirectory()` with `savedAt`** — Mukhamedali Daniyaruly — rejected: shared_preferences (not for lists of objects) and the temporary directory (the OS may wipe it).
6. **Debounce 400 ms + a request "ticket" in `BooksModel`; stale answers are dropped** — Mukhamedali Daniyaruly — rejected: cancelling `http` requests (the http package has no per-request cancel; ignoring is simpler and testable).
7. **Infinite scroll through Open Library's own `page` param, with a "Load more" button as fallback** — Mukhamedali Daniyaruly — rejected: fetching 100 results and slicing locally (F4 forbids filtering a list fetched whole).
8. **Reading sessions are a second MockAPI resource (`/sessions`) with their own repository** — Mukhamedali Daniyaruly — rejected: deriving sessions from shelf `pagesRead` changes (no history per day, so no "this week").
9. **The weekly goal number is in shared_preferences, sessions on the server** — Mukhamedali Daniyaruly — rejected: goal on the server (one small user setting, must be there before the first frame).
10. **The shelf list changes only with the server's answer (save/delete return first, then the list updates)** — [partner] — rejected: optimistic updates (R23: "reflects the server's answer, not a local guess").
11. **Delete through a popup menu, not `Dismissible`** — [partner] — rejected: swipe-to-dismiss (the row disappears before the server and the dialog answer, then has to come back on error).
12. **`MaterialApp` gets `key: ValueKey(signedIn)`, so sign-out or a 401 rebuilds the navigator** — [partner] — rejected: `popUntil(isFirst)` in every sign-out path (a 401 can arrive on any screen; old routes would stay above the login).
13. **Fake auth accepts only `…@kbtu.kz` emails** — [partner] — rejected: "password < 8 fails" (the validator already blocks it, so the server error state could never be shown).
14. **One `FakeFailure` object shared by all fakes, switchable from Settings in USE_FAKES mode** — Mukhamedali Daniyaruly — rejected: a separate `fail` flag per fake (no way to show 401/404/503 on the offline exam machine without rebuilding).
15. **`ApiClient.live(...)` creates the `http.Client` inside core/api** — Mukhamedali Daniyaruly — rejected: `http.Client()` in main.dart (would break R10: `package:http` only in core/api and repositories).
