# SOUL — Development guide

## Prerequisites

| Tool                             | Version                | Needed for                                         |
| -------------------------------- | ---------------------- | -------------------------------------------------- |
| Node.js                          | 22 LTS                 | API, admin, shared packages                        |
| pnpm                             | 10 (`corepack enable`) | workspace                                          |
| Docker + Compose v2              | recent                 | PostgreSQL 16 + Redis 7 (or install both natively) |
| Flutter                          | 3.50 stable+           | mobile                                             |
| Android Studio + SDK 36 + JDK 17 | —                      | Android                                            |
| macOS + Xcode + CocoaPods        | —                      | iOS (cannot be built on Linux/Windows)             |

Run `pnpm doctor` to see what is installed.

## Setup

```bash
git clone <repo> SOUL && cd SOUL
cp .env.example .env              # then replace every change-me value
pnpm install
pnpm build:packages               # shared-types + shared-config
pnpm docker:up                    # PostgreSQL + Redis (healthchecked)
pnpm db:migrate --name init       # creates the first migration + tables (needs internet once for Prisma engines)
```

Admin login (Phase 01 bootstrap account):

```bash
pnpm --filter @soul/admin hash-password "a-long-unique-password"
# paste the printed value into ADMIN_BOOTSTRAP_PASSWORD_HASH in .env
# set ADMIN_SESSION_SECRET:  openssl rand -base64 48
```

## Daily commands

| Command                                                                         | What it does                                                                         |
| ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| `pnpm dev:api`                                                                  | API with watch mode → http://localhost:3000/api/v1 · docs http://localhost:3000/docs |
| `pnpm dev:admin`                                                                | Admin dashboard → http://localhost:3001                                              |
| `cd apps/mobile && flutter run --dart-define=SOUL_API_URL=http://10.0.2.2:3000` | Mobile on Android emulator                                                           |
| `pnpm lint` / `pnpm typecheck` / `pnpm test`                                    | Static analysis, types, unit tests (all TS packages)                                 |
| `pnpm test:e2e`                                                                 | API end-to-end tests against the real PostgreSQL + Redis from `.env`                 |
| `pnpm build`                                                                    | Production builds of shared packages, API and admin                                  |
| `pnpm format` / `pnpm format:check`                                             | Prettier (TS/JSON/MD/YAML)                                                           |
| `pnpm tokens`                                                                   | Regenerate Dart + CSS design tokens from `soul.tokens.json`                          |
| `bash scripts/generate-brand-assets.sh`                                         | Regenerate launcher icons, splash and exports from the SVG masters                   |
| `pnpm db:validate` / `pnpm db:generate`                                         | Prisma schema check / client generation                                              |
| `pnpm docker:up` / `pnpm docker:down`                                           | Start / stop local services (`--profile app` also runs the API container)            |
| `pnpm verify`                                                                   | Everything above, plus Flutter checks when the SDK is present                        |

## Conventions

- **Secrets** live only in `.env` (git-ignored). `.env.example` documents every variable.
- **Branches:** `main` (releasable) ← `develop` ← `feature/<area>-<short-name>`.
- **Commits:** Conventional Commits (`feat(api): …`, `fix(mobile): …`).
- **API changes** update `packages/shared-types` first, then the API, then clients.
- **Design changes** go through `soul.tokens.json` — never hard-code colors in apps.
- **Demo data** must live in `Demo*Repository` / `demo-data.ts` and be visibly labeled in the UI.
