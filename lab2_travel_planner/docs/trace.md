# Planted crash — annotated stack trace (R38)

**Planted:** in `lib/features/catalogue/fake_country_repository.dart` the Kazakhstan entry got
`'population': '18754440'` (a JSON **string**) instead of `18754440` (a number).
The trace was captured from a temporary test that called `CatalogueModel(FakeCountryRepository()).load()`
and printed the stack; the plant and the temporary test were removed afterwards.

Real output (framework frames from `package:test_api` cut):

```
field "population": expected num, got String                                         ← 1. the message
#0      JsonRead.read (package:travel_planner/core/api/json_read.dart:8:5)
#1      new Country.fromJson (package:travel_planner/features/catalogue/country.dart:45:24)   ← 2. first own model frame: line 45, column 24
#2      FakeCountryRepository.search (package:travel_planner/features/catalogue/fake_country_repository.dart:75:52)
<asynchronous suspension>
#3      CatalogueModel.load (package:travel_planner/features/catalogue/catalogue_model.dart:31:22)   ← 3. the path ends in the ChangeNotifier
<asynchronous suspension>
#4      main.<anonymous closure> (file:///…/test/tmp/trace_test.dart:10:7)
```

## Reading it
1. **Message** — the error is our `JsonFieldError` (a `TypeError`), so it already says *which* field and *what* came:
   `population` expected `num`, got `String`. A plain `json['population'] as num` would say only
   "type 'String' is not a subtype of type 'num' in type cast".
2. **First own frame** — `#0` is the helper that throws (`json_read.dart:8:5`, the `throw`); the first frame that
   *makes the claim* about the data is `#1`: `country.dart:45:24` →
   `population: json.read<num>('population').toInt(),` — column 24 is `read`.
3. **Path** — `Country.fromJson` ← `FakeCountryRepository.search` (line 75, the `for` that parses every entry) ←
   `CatalogueModel.load` (line 31, `await _repo.search(...)`). The `<asynchronous suspension>` lines are the
   `await` boundaries.

## Where to throw vs where to fix
- `#1` is the right place to **throw**: the cast is a claim about the JSON and it failed exactly where it is made.
- It is the wrong place to **handle**: a model cannot know what the screen should show. The repository is the
  border with the server, so `HttpCountryRepository._parse` catches the `TypeError` and throws
  `BadResponseException('countries: field "population": expected num, got String')`, and the screen shows
  "Unexpected response from the server." instead of a red screen. (The fake has no such guard on purpose —
  its data is ours, a broken fake must fail loudly in tests.)
- Red-if-broken tests: `test/features/catalogue/country_test.dart` → *population as a String → TypeError naming the
  field*; `test/features/catalogue/http_country_repository_test.dart` → *wrong type → BadResponseException with
  resource and field*.
