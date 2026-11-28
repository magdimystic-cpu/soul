# SOUL — Your Voice. Your World.

Global social platform for live voice rooms, conversations and community.
**Arabic-first (RTL)**, English (LTR), premium dark design.

| App                           | Stack                                          | Path                                               |
| ----------------------------- | ---------------------------------------------- | -------------------------------------------------- |
| Mobile (Android · iOS)        | Flutter · Riverpod · go_router · Dio           | [`apps/mobile`](apps/mobile)                       |
| Admin dashboard               | Next.js 15 · React 19 · Tailwind 4             | [`apps/admin`](apps/admin)                         |
| API                           | NestJS 11 · Prisma 7 · PostgreSQL 16 · Redis 7 | [`apps/api`](apps/api)                             |
| Shared contracts              | TypeScript                                     | [`packages/shared-types`](packages/shared-types)   |
| Shared config & design tokens | TypeScript + JSON                              | [`packages/shared-config`](packages/shared-config) |

## Quick start

```bash
cp .env.example .env            # replace every change-me value
pnpm install && pnpm build:packages
pnpm docker:up                  # PostgreSQL + Redis
pnpm db:migrate --name init     # first migration
pnpm dev:api                    # http://localhost:3000/api/v1/health · docs: /docs
pnpm dev:admin                  # http://localhost:3001
cd apps/mobile && flutter pub get && dart run build_runner build -d && flutter run
```

Full guide: [`docs/development`](docs/development/README.md) · Environment check: `pnpm doctor` ·
Everything at once: `pnpm verify`.

## Documentation

- [Architecture](docs/architecture/README.md)
- [Design system](docs/design-system/README.md) and [brand assets](docs/design-system/brand/README.md)
- [Database](docs/database/README.md)
- [API](docs/api/README.md)
- [Deployment](infrastructure/deployment/README.md)
- [Phase 01 report](PHASE_01_REPORT.md)

## Repository layout

```
SOUL/
├── apps/            mobile · admin · api
├── packages/        shared-types · shared-config
├── infrastructure/  docker · database · deployment
├── docs/            architecture · design-system · database · api · development
├── scripts/         tokens · brand assets · doctor · verify
├── .env.example
└── README.md
```

Never commit `.env`, keystores or signing files — they are git-ignored.
