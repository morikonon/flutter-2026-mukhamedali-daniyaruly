# A planted crash and its stack trace (R38)

**How it was produced.** A temporary test `test/planted_crash_test.dart` called
`ShelfEntry.fromJson({...shelfJson, 'totalPages': '96'})` — the server "sends" the page
count as a String instead of a number. The test was run once with `flutter test`, the output
below was copied verbatim, and the file was deleted.

```
00:00 +0 -1: planted crash [E]
  field 'totalPages': expected num, got String
  package:reading_tracker/core/api/json_field.dart 9:5           JsonField.read
  package:reading_tracker/features/shelf/shelf_entry.dart 64:29  new ShelfEntry.fromJson
  test/planted_crash_test.dart 8:16                              main.<fn>
```

## Reading it

| What | Where in the trace | Meaning |
|---|---|---|
| **Message** | `field 'totalPages': expected num, got String` | A `FieldTypeError` (our `TypeError` subclass) — it names the field and both types, so nobody has to guess which cast failed. |
| **First frame** | `core/api/json_field.dart 9:5` | Where the error is *thrown*: `throw FieldTypeError(key, T, value);` (line 9, column 5). This is the messenger, not the cause. |
| **First own frame with the cause** | `features/shelf/shelf_entry.dart 64:29` | Line 64, column 29 is `JsonField.read<num>(json, 'totalPages')` inside `ShelfEntry.fromJson` — the read that met a String. |
| **Path** | test `main.<fn>` → `ShelfEntry.fromJson` → `JsonField.read` | Read bottom-up: who called whom. In the app the bottom frame would be `HttpShelfRepository._parse`. |

## What the app does with it

In production this never reaches the user as a crash: `HttpShelfRepository._parse` catches
`TypeError`, writes `log('bad response in shelf: field 'totalPages'…', name: 'api')` and throws
`BadResponseException('shelf: field 'totalPages': expected num, got String')`. The shelf screen
shows the generic "Something went wrong. We logged it." with Retry (F10). The red-if-broken test
for this path is `test/features/shelf/http_shelf_repository_test.dart` → "a record with a wrong
type → BadResponseException naming the field".
