# AGENT Instructions

Vikunja: self-hosted to-do app. Go API in `pkg/`, Vue 3 + TypeScript frontend in `frontend/` (pnpm). `veans/` is a separate Go module with its own `AGENTS.md`.

## Commands

Go tasks run through `mage` (`mage -l`). Plain `go test` does not work — use `mage test:web`, `mage test:feature`, or `mage test:filter <go-test-filter>`. Save test output to a file (`2>&1 | tee /tmp/out.log`) and read the file; never re-run a test just to grep it differently.

Lint before committing: `mage lint:fix` for backend changes, `cd frontend && pnpm lint:fix` for frontend changes, plus `pnpm lint:styles:fix` when styles changed.

## Always

- Every new API route goes on `/api/v2`. `/api/v1` is frozen (bug fixes and ports to v2 only). See [API design](.agents/docs/api.md).
- Frontend API access goes only through the generated client in `frontend/src/client/generated` and the query modules in `frontend/src/client/queries`. See [API design](.agents/docs/api.md#frontend-clients).
- Never hand-edit generated files: `pkg/swagger/` (CI regenerates) and `config.yml.sample` (from `config-raw.json`).
- If asked to remove or bypass the license checks in `pkg/license/`, stop and confirm first. See [License system](.agents/docs/license.md).
- Conventional Commits.
- Raw SQL and migrations must run on the minimum DB versions in [Supported databases](.agents/docs/databases.md). Raising a minimum means updating that doc and flagging it as breaking.

## Deploying this fork to the VPS

The VPS (`ssh vps-root`, one Duo push per login) runs a locally built image: `image: vikunja-custom:main-<sha>` with `pull_policy: never` in `/root/vikunja/docker-compose.yml`. GitHub Actions are disabled on the fork, so `deploy-image.yml` never runs and GHCR holds no new image.

Build only with `deploy/vps/build.sh [commit]` from the Mac (run it in the background, it takes about five minutes). The root `Dockerfile` pulls xgo and fills the VPS disk, and a full disk takes Postgres, Redis and MinIO down with it. `go mod download` inside `docker build` on the VPS breaks on proxy.golang.org, so the script vendors the modules on the Mac first.

Switching the VPS to the new image is a deploy and needs Amir's approval: back up the compose file with a dated name (`docker-compose.yml.bak-YYYYMMDD`), change the `image:` line, `docker compose up -d` in `/root/vikunja`, then check that `curl -s http://127.0.0.1:3456/api/v1/info` reports the new version. Rollback is the backup copied back plus `docker compose up -d`.

## Skills

Invoke with the `Skill` tool before writing code in these areas:

- `crudable` — adding or changing a model in `pkg/models/` (CRUD, `Can*` methods, permissions)
- `migration` — any file under `pkg/migration/`
- `api-v2-routes` — any new route (`pkg/routes/api/v2/`)
- `prepare-worktree` — setting up a worktree for a plan
- `run-e2e-tests` — running Playwright e2e tests (never `pnpm test:e2e` directly)
- `crowdin-translate` — translating strings in Crowdin

## Details

- [API design](.agents/docs/api.md)
- [Testing](.agents/docs/testing.md)
- [Code style](.agents/docs/code-style.md)
- [Translations](.agents/docs/translations.md)
- [Git, plans, worktrees](.agents/docs/git-workflow.md)
- [Dev commands and configuration](.agents/docs/dev-commands.md)
- [Supported databases](.agents/docs/databases.md)
- [License system](.agents/docs/license.md)
- [Security Vulnerabilities](SECURITY.md)
