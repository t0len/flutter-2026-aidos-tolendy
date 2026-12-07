# Decisions

| # | Decision | Owner | Rejected alternative |
|---|---|---|---|
| 1 | dummyjson.com for the catalogue: own paging (`limit/skip`), own search (`/search?q=`), nested objects, a real JWT login. | YOUR NAME | Open Library — no login, slow search. |
| 2 | Infinite scroll **and** debounced search (400 ms) go to the API; nothing is filtered locally. | YOUR NAME | Fetch all 194 products once and filter in memory. |
| 3 | Answers to an old query are dropped with a generation counter in `CatalogNotifier`. | YOUR NAME | Cancelling `http` requests (the package has no cancel). |
| 4 | Only the first unfiltered catalogue page is cached, as JSON with `savedAt`, in the documents directory. | YOUR NAME | Caching every page and every query (stale data, big files). |
| 5 | One sealed `ApiException` with 6 subclasses; screens switch on it exhaustively in `errorMessage` / `ErrorView`. | YOUR NAME | Error codes as `int` / `String`. |
| 6 | `readField<T>` throws a `FormatException` with the field name; repositories turn it into `BadResponseException`. | YOUR NAME | Plain `as` casts (TypeError without the field). |
| 7 | MockAPI.io for plans: HTTPS from emulator and phone with no setup. | YOUR NAME | Local Mockoon (needs the laptop on the same Wi-Fi). |
| 8 | After create / update / delete the list is reloaded from the server. | YOUR NAME | Optimistic local update (may lie to the user). |
| 9 | The join `PlanLine(plan, product?)` lives in a model; prices are fetched once per product and kept in a map. | YOUR NAME | Storing a price copy inside each plan (gets stale). |
| 10 | Any 401 calls `AuthNotifier.sessionExpired()` through a callback given to each notifier in `main.dart`. | YOUR NAME | A global navigator key used inside `ApiClient`. |
| 11 | Token → `flutter_secure_storage`; settings and photo path → `shared_preferences`. | YOUR NAME | Token in `shared_preferences` (plain text on disk). |
| 12 | Settings and the token are read before `runApp`, so there is no theme flash and no login flash. | YOUR NAME | A splash `FutureBuilder` that decides after the first frame. |
| 13 | `provider` + `ChangeNotifier`, one notifier per feature; screen-scoped `ProductDetailNotifier` with a `_disposed` guard. | YOUR NAME | Riverpod / BLoC (not taught in the course). |
| 14 | Release signed with our own keystore; without `key.properties` the build falls back to the debug key so a fresh clone still builds. | YOUR NAME | Failing the build when the key is missing. |
