# TEAM

> Solo project: **Tolendy Aidos** ([@t0len](https://github.com/t0len)) owns and answers for everything.

## Owners
One person owns and answers for every folder.

| Area | Owner |
|---|---|
| `lib/features/catalog/` + `test/features/catalog/` | Tolendy Aidos |
| `lib/features/plans/` + `test/features/plans/` | Tolendy Aidos |
| `lib/features/auth/` + `test/features/auth/` | Tolendy Aidos |
| `lib/features/settings/` + `test/features/settings/` | Tolendy Aidos |
| `lib/core/` (api, storage, ui, app, env) + `lib/main.dart` + tests | Tolendy Aidos |
| `tool/check_layers.sh`, `analysis_options.yaml` | Tolendy Aidos |
| Release: `android/`, `ios/`, signing, `env/`, `CHANGELOG.md`, GitHub Releases | Tolendy Aidos |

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
