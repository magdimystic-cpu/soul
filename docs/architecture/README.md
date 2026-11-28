# SOUL — Architecture overview

```
                 ┌──────────────────────┐         ┌──────────────────────┐
                 │  Mobile (Flutter)    │         │  Admin (Next.js)     │
                 │  Android · iOS       │         │  staff only, RBAC    │
                 └──────────┬───────────┘         └──────────┬───────────┘
                            │ HTTPS  /api/v1  (JSON envelope) │
                            └───────────────┬─────────────────┘
                                   ┌────────▼────────┐
                                   │  API (NestJS)   │  modules per domain
                                   └───┬─────────┬───┘
                               Prisma  │         │ ioredis
                             ┌─────────▼──┐   ┌──▼─────────┐
                             │ PostgreSQL │   │   Redis    │
                             └────────────┘   └────────────┘
```

## Monorepo

| Path                     | Purpose                                                                          |
| ------------------------ | -------------------------------------------------------------------------------- |
| `apps/mobile`            | Flutter app (Clean Architecture, feature-first). Not part of the pnpm workspace. |
| `apps/admin`             | Next.js 15 App Router dashboard.                                                 |
| `apps/api`               | NestJS 11 REST API + Prisma schema.                                              |
| `packages/shared-types`  | TypeScript contracts: API envelope, roles/permissions, domain enums/DTOs.        |
| `packages/shared-config` | Identity, locales, API contract constants, **design tokens** (single source).    |
| `infrastructure/`        | Docker Compose, Dockerfiles, database init, deployment notes.                    |
| `scripts/`               | Token generation, brand asset generation, environment doctor, verification.      |

## Documented interfaces between applications

1. **REST contract** — prefix `/api`, URI versioning `v1`, envelope
   `{ success: true, data } | { success: false, error: { code, message, details? }, requestId, timestamp, path }`.
   TypeScript: `packages/shared-types/src/api.ts`. Dart mirror: `apps/mobile/lib/core/networking/api_envelope.dart`.
   OpenAPI: `GET /docs/openapi.json` (Swagger UI at `/docs`).
2. **Correlation** — clients send `X-Request-Id`; the API echoes it (or generates one) and logs it.
3. **Localization** — clients send `Accept-Language` (`ar`/`en`); error `code`s are stable so each client
   translates them.
4. **Authorization model** — `ROLES`, `PERMISSIONS`, `ROLE_PERMISSIONS` in `packages/shared-types`, mirrored
   by the `roles`/`permissions` tables.
5. **Design tokens** — `packages/shared-config/tokens/soul.tokens.json` → generated Dart
   (`soul_tokens.dart`) and CSS (`tokens.generated.css`) via `pnpm tokens`; `pnpm tokens:check` fails when
   outputs drift.

## API layering (NestJS)

`main.ts` → `configureApp()` (helmet, CORS allow-list, body limit, `/api` prefix, URI versioning,
global `ValidationPipe`, Swagger) → `AppModule`:

- `AppConfigModule` — zod-validated environment; the process refuses to start on bad config.
- `LoggerModule` (pino) — JSON logs, request ids, secret redaction.
- `ThrottlerModule` — global rate limit (`THROTTLE_LIMIT` per `THROTTLE_TTL_MS`).
- `AllExceptionsFilter` — every error becomes the shared envelope; internals never leak.
- `DatabaseModule` (Prisma) and `RedisModule` — lazy connections, health-checked.
- `HealthModule` — `/api/v1/health` (readiness: DB + Redis) and `/api/v1/health/live` (liveness).
- `FeaturesModule` — Authentication, Users, Profiles, Rooms, Messaging, Friends, Gifts, Posts,
  Events, Notifications, Moderation, Admin (boundaries only in Phase 01).

## Mobile layering (Flutter)

`presentation` (screens, Riverpod providers) → `domain` (entities, repository contracts, pure rules)
← `data` (repository implementations: API or demo). Screens depend on contracts, so switching a
`Demo*Repository` for an API repository in a later phase is a one-line provider change.

## Real-time voice (later phase — design intent)

Voice rooms will use a WebRTC SFU (e.g. LiveKit/mediasoup) for audio, a NestJS WebSocket gateway for
room signalling (raise hand, promote speaker), and Redis for presence and room state fan-out. Phase 01
only prepares the data model (`rooms`, `room_participants`).
