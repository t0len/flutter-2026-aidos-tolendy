# TEAM

> Solo project (approved by the instructor). Replace **YOUR NAME** with your name and GitHub login.

## Owners
One person owns and answers for every folder.

| Area | Owner |
|---|---|
| `lib/features/catalog/` + `test/features/catalog/` | YOUR NAME |
| `lib/features/plans/` + `test/features/plans/` | YOUR NAME |
| `lib/features/auth/` + `test/features/auth/` | YOUR NAME |
| `lib/features/settings/` + `test/features/settings/` | YOUR NAME |
| `lib/core/` (api, storage, ui, app, env) + `lib/main.dart` + tests | YOUR NAME |
| `tool/check_layers.sh`, `analysis_options.yaml` | YOUR NAME |
| Release: `android/`, `ios/`, signing, `env/`, `CHANGELOG.md`, GitHub Releases | YOUR NAME |

## Backends
| Resource | Service | Base URL |
|---|---|---|
| Catalogue + auth (public, read-only) | dummyjson.com | `https://dummyjson.com` |
| Plans (CRUD) | MockAPI.io | `https://6b15aadb4dc1db2e1e16ebc7.mockapi.io/api/v1/plans` |

MockAPI setup: create a project, add the resource **`plans`** with the fields
`productId` (Number), `productTitle` (String), `quantity` (Number), `priority` (String),
`dueDate` (String), `bought` (Boolean), `note` (String), and set the row count to **0**
(faker data does not match the model). Put the project id into `env/dev.json` and `env/prod.json`.

## Workflow
- Branches: `feature/<name>` (e.g. `feature/catalog-search`, `feature/plans-form`).
- Every change reaches `main` through a pull request with a short description of what changed.
- Commit messages name the change (`add offline cache for catalogue`), never `fix`, `wip`, `final`.

## Contributions
Paste on the day of the defence:
```
$ git shortlog -sn
```

## Decisions
See [docs/decisions.md](docs/decisions.md).
