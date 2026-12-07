# DormCart — proposal

## The user and the sentence
A first-year student moving into the dormitory. **DormCart lets a student pick what their dorm room needs from a store catalogue and plan the purchases — quantity, priority, a "buy by" date — with the money still to spend counted for them.**

## Features (each a folder under `lib/features/`)
| Feature | What it does | Owner |
|---|---|---|
| `catalog` | catalogue from dummyjson.com: infinite scroll, search-as-you-type, detail, offline cache | Tolendy Aidos |
| `plans` | my plan: full CRUD on MockAPI, joined with catalogue prices, filter, totals | Tolendy Aidos |
| `auth` | login with a real JWT (dummyjson `/auth/login`), token in secure storage, 401 → login | Tolendy Aidos |
| `settings` | profile photo (camera), dark mode, default filter, onboarding, About | Tolendy Aidos |

## Screens (9)
| # | Screen | Shows | States |
|---|---|---|---|
| 1 | Onboarding | what the app does, first launch only | — |
| 2 | Login | username / password, demo hint | validation · in flight · server error |
| 3 | Catalogue | products, search, list → grid at 600 px | loading · error+Retry · empty · data · stale banner |
| 4 | Product detail | price, dimensions (nested), reviews (nested, mailto), link | loading · 404 "gone" · data |
| 5 | My plan | plans + catalogue price (join), totals, filter chips | loading · error+Retry · empty (2 reasons) · data |
| 6 | Plan form | create / edit: quantity, priority dropdown, date picker, note | validation · saving · server error |
| 7 | Profile & settings | photo, dark mode, default filter, sign out | — |
| 8 | About | version, mode, env, hosts, licences | — |
| 9 | Home shell | bottom bar / navigation rail at 600 px, badge | — |

## Data
- **Catalogue (public API):** `https://dummyjson.com/products?limit=&skip=` (own paging), `/products/search?q=` (own search), `/products/{id}`, `/auth/login`, `/auth/me`.
  `Product(id, title, description, category, price, rating, stock, thumbnail, brand?, dimensions{width,height,depth}, reviews[{rating, comment, reviewerName, reviewerEmail, date}])` — `dimensions` and `reviews` are nested, `brand` is nullable.
- **Collection (CRUD):** MockAPI.io resource `plans`.
  `Plan(id, productId, productTitle, quantity, priority: low|medium|high, dueDate, bought, note?)` — `note` is nullable.
- **Join (F5):** `PlanLine(plan, product?)` — the product of each plan from the catalogue; `total = price × quantity`.

## Storage and device
token → `flutter_secure_storage`; dark mode, default filter, onboarding flag, photo path → `shared_preferences`; first catalogue page → JSON file in the documents directory (with its save time); profile photo → documents directory. **Device feature:** the camera (`image_picker` behind `permission_handler`).

## Split
Solo project: **Tolendy Aidos** owns every feature, `core/`, the tests and the release, and demos the whole flow — login, search and scroll, offline banner, detail, add / edit / delete a plan, totals, dark mode, photo, About in release.

## Risks
1. **MockAPI is down or its free limits are hit** → the app runs with `USE_FAKES=true` (deterministic fakes for every screen); a local Mockoon with the same `plans` route is the fallback for development.
2. **dummyjson changes a field or is unreachable in the exam room** → the catalogue serves the cached first page with a stale banner; the parsing tests use fixed JSON; the defence runs on fakes.
