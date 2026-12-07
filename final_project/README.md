# DormCart

**A student moving into the dorm picks what their room needs from a store catalogue and plans the purchases — quantity, priority, a "buy by" date — with the money still to spend counted for them.**

| Onboarding | Login | Catalogue | Product |
|---|---|---|---|
| ![](docs/screenshot_onboarding.png) | ![](docs/screenshot_login.png) | ![](docs/screenshot_catalogue.png) | ![](docs/screenshot_detail.png) |

| Add to plan | My plan | Settings | About |
|---|---|---|---|
| ![](docs/screenshot_form.png) | ![](docs/screenshot_plan.png) | ![](docs/screenshot_settings.png) | ![](docs/screenshot_about.png) |

| Dark theme | Wide layout (≥ 600 dp) |
|---|---|
| ![](docs/screenshot_dark.png) | ![](docs/screenshot_wide.png) |

Screen recording of the main flow: `docs/demo.mp4` (2 min). Release About screen: [docs/screenshot_about_release.png](docs/screenshot_about_release.png).

## Run
```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true                 # no network, deterministic fakes (the defence)
flutter run --dart-define-from-file=env/dev.json         # real dummyjson + MockAPI
flutter test                                             # 59 tests, offline
bash tool/check_layers.sh                                # empty output = clean
```
Logins: fakes `student` / `student123`; real API `emilys` / `emilyspass`.

## Build a release
```bash
flutter build apk --release --split-per-abi --obfuscate \
  --split-debug-info=symbols/1.0.0 --dart-define-from-file=env/prod.json
# → build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```
Signing: `android/key.properties` + `android/app/dormcart-release.jks` (both gitignored). Zip `symbols/<version>/` and attach it to the GitHub Release.

## Architecture in five lines
1. `lib/core/` — `ApiClient` (the only HTTP), sealed `ApiException`, secure / file storage, shared four-state widgets, `Env`.
2. `lib/features/<auth|catalog|plans|settings>/` — `model/`, `data/` (abstract repository + `Http…` + `Fake…`), `state/` (`ChangeNotifier`), `ui/`.
3. Screens → notifier → repository → `ApiClient`; screens never see HTTP or the token.
4. `main.dart` is the composition root: the only place that picks `Http…` or `Fake…` (`USE_FAKES`).
5. `PlanLine` joins a plan (MockAPI) with its product (dummyjson) for prices and totals.

## Quality
- **Tests:** 59, all offline (`flutter test`).
- `flutter analyze` → `No issues found!` · `dart format .` → `0 changed` · `tool/check_layers.sh` → empty.

## Team
| Person | Owns |
|---|---|
| Tolendy Aidos | everything: catalog, plans, auth, settings, core, tests, release (solo project) |

Details: [TEAM.md](TEAM.md) · Proposal: [PROPOSAL.md](PROPOSAL.md) · **[Decisions](docs/decisions.md)** · [Packages](docs/packages.md) · [Changelog](CHANGELOG.md)

## Decisions
The full table with the rejected alternatives is in [docs/decisions.md](docs/decisions.md).
1. The catalogue comes from dummyjson.com because it has its own paging, its own search, nested objects and a real JWT login. — Tolendy Aidos
2. Scrolling and debounced search (400 ms) both go to the API; nothing is filtered locally. — Tolendy Aidos
3. A generation counter in `CatalogNotifier` drops answers to an old query instead of cancelling requests. — Tolendy Aidos
4. Only the first unfiltered catalogue page is cached, as JSON with `savedAt`, in the documents directory. — Tolendy Aidos
5. Errors are one sealed `ApiException`, so every screen handles every case through an exhaustive `switch`. — Tolendy Aidos
6. Plans live on MockAPI.io, which works over HTTPS from the emulator and the phone with no setup. — Tolendy Aidos
7. After every create, update or delete the plan is reloaded from the server, so the list never shows a guess. — Tolendy Aidos
8. The join `PlanLine(plan, product?)` lives in a model, and each product price is fetched once and kept in a map. — Tolendy Aidos
9. Any 401 calls `AuthNotifier.sessionExpired()` through a callback that `main.dart` hands to each notifier. — Tolendy Aidos
10. The token is kept in `flutter_secure_storage`, while the settings and the photo path go to `shared_preferences`. — Tolendy Aidos

## Pre-release checklist (14 boxes)
- [x] 1. `flutter analyze` — 0 issues
- [x] 2. `dart format .` — no diff
- [x] 3. `flutter test` — all green, offline
- [x] 4. `tool/check_layers.sh` — empty
- [x] 5. `applicationId` = `kz.dormcart.app`, app name "DormCart"
- [x] 6. Own adaptive icon and Android 12 splash
- [x] 7. Release signed with our keystore — [docs/keytool_printcert.txt](docs/keytool_printcert.txt)
- [x] 8. `key.properties` and `*.jks` gitignored, never committed
- [x] 9. Built with `--obfuscate --split-debug-info`, symbols archived per version
- [x] 10. `version:` in pubspec bumped, matches the tag and `CHANGELOG.md`
- [x] 11. Only INTERNET and CAMERA permissions in the manifest
- [x] 12. `USE_FAKES=true` runs every screen with no network
- [ ] 13. Installed from the APK on a real phone over mobile data; About screenshot in `docs/`
- [ ] 14. GitHub Release with the arm64 APK and the symbols zip
