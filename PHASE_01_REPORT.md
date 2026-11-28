# SOUL — Phase 01 Report

**Date:** 2026-11-28 · **Scope:** Brand identity & project foundation · **Status:** API, admin, database
schema, design system, docs and infrastructure are built and tested. The Flutter app is fully written
but **could not be compiled or run in this environment** (no Flutter SDK, `pub.dev` blocked) — it needs
one verification pass on a machine with Flutter before Phase 02 starts. Phase 02 was **not** started.

---

## 0. Environment inspection

| Tool                 | Found              | Notes                                                                |
| -------------------- | ------------------ | -------------------------------------------------------------------- |
| Node.js              | ✅ v22.23.5        |                                                                      |
| pnpm                 | ✅ 10.28.0         |                                                                      |
| Git                  | ✅ 2.43.0          |                                                                      |
| PostgreSQL           | ✅ 16.15 (native)  | used for real e2e tests                                              |
| Redis                | ✅ 7.0.15 (native) | used for real e2e tests                                              |
| Docker / Compose     | ✅ 29.9.3 / v5.7.1 | daemon OK, but **image registries blocked** → no `docker build`/`up` |
| Java                 | ✅ OpenJDK 21      |                                                                      |
| Flutter / Dart SDK   | ❌                 | SDK download host and `pub.dev` blocked by the network policy        |
| Android SDK / Gradle | ❌                 | Google Maven / Gradle distributions blocked                          |
| Xcode (iOS)          | ❌                 | Linux host — iOS requires macOS + Xcode                              |
| Prisma schema engine | ❌                 | binary host blocked → `validate`/`generate` work, `migrate` does not |

Installation requirements for missing tools are documented in `docs/development/README.md`,
`apps/mobile/README.md` and checked by `pnpm doctor`.

## 1. Completed tasks

1. **Monorepo** (`pnpm` workspace) with `apps/{mobile,admin,api}`, `packages/{shared-types,shared-config}`,
   `infrastructure/{docker,database,deployment}`, `docs/*`, `scripts/`, `.gitignore`, `.env.example`, `README.md`.
2. **Official identity:** SOUL — _Your Voice. Your World._ / _صوتك. عالمك._ in `packages/shared-config`.
3. **Design system:** all 10 official colors + derived tones, Cairo/Inter typography, spacing/radius/motion
   tokens in one JSON source → generated Dart and CSS (`pnpm tokens`, drift check `pnpm tokens:check`).
   Dark default, light palette prepared. WCAG AA contrast verified (min 7.1:1 for secondary text).
4. **Reusable components (Flutter):** button (3 variants + loading), text field (validation, password toggle,
   forced LTR), card (flat/gradient), avatar (initials, online, speaking ring), bottom navigation, bottom
   sheet, confirm dialog, in-app notice, loading/empty/error states, `AsyncValueView`, demo badge, logo/wordmark.
5. **Mobile app (Flutter):** Clean Architecture, feature-first; 12 features each with `data/domain/presentation`
   (no empty files); Riverpod 3, go_router (stateful shell, 5 tabs), Dio with interceptors, secure token
   storage, typed `Failure`s + central error mapping, Freezed/JSON models, gen-l10n (ar/en, 110 strings),
   dynamic language switch (RTL ↔ LTR) persisted locally.
6. **12 screens:** Splash, Onboarding, Welcome, Login, Registration, Home, Voice Rooms discovery, Room
   preview (+ gift sheet), Profile, Messages, Notifications, Settings. Main navigation: Home · Discover ·
   Voice Rooms · Messages · Profile. All demo data lives in `Demo*Repository` classes and every screen using
   it shows a **"بيانات تجريبية / Demo data"** badge. Login/registration call the real API and honestly
   report that auth arrives in Phase 02 (no fake sign-in).
7. **Android & iOS targets:** platform folders rendered from the official Flutter 3.50 stable templates
   (AGP 9.3.1, Kotlin 2.4.20, Gradle 9.5.0, compile/target SDK 36, min SDK 24). Bundle id `app.soul.mobile`,
   app name SOUL, RTL support, INTERNET permission, dark launch screens (Android ≤11, Android 12+ splash API,
   iOS storyboard), adaptive + legacy launcher icons, iOS AppIcon set without alpha, portrait lock,
   `CFBundleLocalizations` ar/en.
8. **API (NestJS 11):** 12 domain modules (Authentication, Users, Profiles, Rooms, Messaging, Friends, Gifts,
   Posts, Events, Notifications, Moderation, Admin) registered as boundaries; zod config validation
   (fail-fast, production guards); global validation pipe; URI versioning `/api/v1`; health (readiness +
   liveness with real DB/Redis checks); global exception filter → shared envelope; structured pino logging
   with request ids and secret redaction; Swagger/OpenAPI; helmet, CORS allow-list, rate limiting, body limit.
9. **Admin (Next.js 15):** login, overview (live API health + demo stats), sidebar (desktop) / drawer
   (mobile), Users, Rooms, Reports, Settings; signed httpOnly session (JWT HS256), middleware route
   protection, **role-based authorization** (nav filtering + per-page permission checks + 403 page),
   scrypt-hashed bootstrap admin, login throttling, Arabic RTL / English LTR switch, same SOUL identity.
10. **Database:** Prisma schema for all 18 requested entities (+ 5 required join/safety tables:
    RolePermission, ConversationParticipant, UserBlock, GiftTransaction, EventAttendee) with PKs, FKs and
    explicit `onDelete` rules, 40+ indexes, privacy annotations; architecture doc with ERD and privacy rules.
    No production or fake data was created.
11. **Dev environment:** Docker Compose (PostgreSQL, Redis, optional API with health-gated startup),
    multi-stage Dockerfiles (API, admin), DB init script, deployment checklist.
12. **Brand assets:** original sound-wave orb — app icon, full-bleed store icon, adaptive foreground,
    transparent mark/splash logo, horizontal logo with geometric wordmark, PNG exports, social media
    guidelines, regeneration script.
13. **Docs:** architecture, design system, brand, database, API, development, deployment.

## 2. Project structure

```
SOUL/
├── apps/
│   ├── api/            NestJS · prisma/schema.prisma · src/{config,common,health,infrastructure,modules} · test/
│   ├── admin/          Next.js · src/{app,components,lib,styles,middleware.ts} · scripts/hash-password.mjs
│   └── mobile/         Flutter · lib/{core,features}/ · test/ · android/ · ios/ · assets/{brand,fonts}
├── packages/
│   ├── shared-types/   API envelope, roles/permissions, domain enums & DTOs (+ node tests)
│   └── shared-config/  identity, locales, API contract, tokens/soul.tokens.json
├── infrastructure/     docker/{docker-compose.yml,api.Dockerfile,admin.Dockerfile} · database/init · deployment
├── docs/               architecture · design-system (+brand) · database · api · development
├── scripts/            generate-tokens.mjs · generate-brand-assets.sh · doctor.sh · verify.sh
├── .env.example · .gitignore · .dockerignore · .prettierrc.json · .editorconfig · .nvmrc
└── README.md · PHASE_01_REPORT.md
```

Mobile features: `onboarding, authentication, home, voice_rooms, messages, friends, profile, gifts,
feed, events, notifications, settings`.

## 3. Installed dependencies (resolved versions)

**API:** @nestjs/core·common·platform-express·testing 11.2.12, @nestjs/config 4.0.4, @nestjs/swagger 11.4.8,
@nestjs/throttler 6.8.0, prisma + @prisma/client + @prisma/adapter-pg 7.10.1, pg 8.23, ioredis 5.11, zod 3.25,
nestjs-pino 4.6 / pino 9.14, helmet 8.3, class-validator 0.15, jest 29.7, ts-jest 29.4, supertest 7.3,
eslint 9.39 + typescript-eslint 8.74, typescript 5.9.3.

**Admin:** next 15.5.29, react/react-dom 19.3.1, tailwindcss 4.3.5, jose 6.2, lucide-react 1.83,
@fontsource-variable/cairo & inter 5.3, vitest 3.2, eslint-config-next 15.5.29.

**Mobile (declared, resolved by `flutter pub get`):** material_ui ^1.1, flutter_riverpod ^3.0, go_router 17–18,
dio ^5.8, flutter_secure_storage 10–11, shared_preferences ^2.5, freezed_annotation ^3 / freezed ^3,
json_annotation ^4.9 / json_serializable ^6.9, flutter_svg ^2.1, intl, flutter_lints ^6.

> NestJS 12 and Next 16 exist; Phase 01 uses the latest **11.x / 15.5.x** lines on purpose (stable,
> well-documented APIs). Upgrading is a contained task for a later phase.

## 4. Commands

```bash
pnpm install && pnpm build:packages        # once
cp .env.example .env                       # set secrets
pnpm docker:up                             # PostgreSQL + Redis
pnpm db:migrate --name init                # first migration (needs internet once for Prisma engines)
pnpm dev:api                               # API  → http://localhost:3000/api/v1/health · /docs
pnpm dev:admin                             # Admin → http://localhost:3001
pnpm --filter @soul/admin hash-password "<password>"   # value for ADMIN_BOOTSTRAP_PASSWORD_HASH
cd apps/mobile && flutter pub get && dart run build_runner build && flutter run \
  --dart-define=SOUL_API_URL=http://10.0.2.2:3000
pnpm verify                                # full verification (includes Flutter when installed)
```

## 5. Tests performed

| Check                                                                                                                                                                                                                                                                                                                          | Result                                                                                                                        |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------- |
| Prettier `format:check` (all TS/JSON/MD/YAML)                                                                                                                                                                                                                                                                                  | ✅ pass                                                                                                                       |
| Design tokens drift check                                                                                                                                                                                                                                                                                                      | ✅ pass                                                                                                                       |
| ESLint — API + admin (`--max-warnings 0`)                                                                                                                                                                                                                                                                                      | ✅ 0 errors, 0 warnings                                                                                                       |
| TypeScript `--noEmit` — 4 packages                                                                                                                                                                                                                                                                                             | ✅ pass                                                                                                                       |
| Prisma `validate` + `generate`                                                                                                                                                                                                                                                                                                 | ✅ valid, client generated & type-checked                                                                                     |
| Unit tests — shared-types (4), admin (12), API (15)                                                                                                                                                                                                                                                                            | ✅ **31/31 pass**                                                                                                             |
| API e2e against **real PostgreSQL 16 + Redis 7**                                                                                                                                                                                                                                                                               | ✅ **9/9 pass** (health, liveness, request ids, 404 envelope, versioning, security headers, CORS, rate limiting 429, OpenAPI) |
| Production builds — shared packages, API, admin                                                                                                                                                                                                                                                                                | ✅ pass                                                                                                                       |
| API runtime: health 200; Redis stopped → 503 `degraded`, recovers to 200; PostgreSQL stopped → 503, recovers                                                                                                                                                                                                                   | ✅                                                                                                                            |
| API: invalid env refuses to start with readable errors; wildcard CORS refused in production                                                                                                                                                                                                                                    | ✅                                                                                                                            |
| API: logs are JSON, `Authorization` redacted (token not found in logs)                                                                                                                                                                                                                                                         | ✅                                                                                                                            |
| API production packaging (`pnpm deploy --prod`, run with `NODE_ENV=production`): health OK, Swagger off, HSTS + CSP on                                                                                                                                                                                                         | ✅                                                                                                                            |
| Admin in a real browser (Chrome/Playwright): redirect to login, wrong password error, login, all 5 sections, live API status, Arabic RTL ↔ English LTR, mobile drawer, logout, re-protection; **0 console errors**                                                                                                            | ✅                                                                                                                            |
| Admin RBAC: SUPPORT role → no Settings in nav, `/settings` shows 403                                                                                                                                                                                                                                                           | ✅                                                                                                                            |
| Docker Compose `config` (both profiles; missing secrets fail)                                                                                                                                                                                                                                                                  | ✅ valid                                                                                                                      |
| Dockerfiles `docker build`                                                                                                                                                                                                                                                                                                     | ⚠️ not run — base images could not be pulled                                                                                  |
| Dart syntax — 74 files parsed with tree-sitter Dart grammar                                                                                                                                                                                                                                                                    | ✅ 0 syntax errors                                                                                                            |
| Dart imports resolve; all 110 l10n keys exist with correct arguments; no unused imports; no unknown type names (checked against the real source of material_ui 1.11, Flutter 3.50, Riverpod 3.5, go_router 18.1, dio 5.11, flutter_secure_storage 11.2, flutter_svg 2.5, shared_preferences 2.5, intl, freezed_annotation 3.1) | ✅ (heuristic tools, see §6)                                                                                                  |
| Android XML / iOS plist / asset catalogs well-formed and complete                                                                                                                                                                                                                                                              | ✅                                                                                                                            |
| `flutter pub get`, `build_runner`, `dart format`, `flutter analyze`, `flutter test` (4 test files, 14 tests written), Android APK build                                                                                                                                                                                        | ❌ **not run** — no Flutter SDK                                                                                               |
| iOS build                                                                                                                                                                                                                                                                                                                      | ❌ **not run** — requires macOS + Xcode. No iOS build is claimed.                                                             |

## 6. Errors found and fixed

| #   | Problem                                                                                         | Fix                                                                                                                                                                                         |
| --- | ----------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Flutter 3.47+ moved Material to the `material_ui` package (old import deprecated)               | App uses `package:material_ui`, `GlobalMaterialLocalizations.delegates` from it; theme uses `AppBarThemeData`/`InputDecorationThemeData`, `RadioGroup`, `WidgetStateProperty`, `withValues` |
| 2   | Prisma 7 generated imports with `.ts` extensions (breaks CommonJS build)                        | `importFileExtension = "js"`, `moduleFormat = "cjs"`                                                                                                                                        |
| 3   | Prisma 7 query compiler (WASM) failed under Jest (`dynamic import … --experimental-vm-modules`) | Jest runs with `--experimental-vm-modules`; `.js` → source mapping                                                                                                                          |
| 4   | Express 5 route-wildcard warning from the logger middleware                                     | `forRoutes: [{ path: '{*path}' }]`                                                                                                                                                          |
| 5   | Admin did not read the root `.env` (Next's env loader caches the first directory)               | `dotenv` in `next.config.ts` (no variable expansion)                                                                                                                                        |
| 6   | `$` in the password hash was expanded by `.env` parsing → admin "not configured"                | Hash format uses `:` separators                                                                                                                                                             |
| 7   | React 19 form actions cleared the email after a failed login                                    | Email echoed back in action state                                                                                                                                                           |
| 8   | Login throttle was global (one bad client could lock everyone)                                  | Keyed by client IP + email                                                                                                                                                                  |
| 9   | Logo gradients disappeared when a hidden copy was on the page (duplicate SVG ids)               | Unique ids via `useId`                                                                                                                                                                      |
| 10  | Weekly activity bars rendered with zero height                                                  | Explicit flex height container                                                                                                                                                              |
| 11  | Copying `.env.example` to production would have exposed Swagger                                 | `SWAGGER_ENABLED` left unset by default (off in production)                                                                                                                                 |
| 12  | Rate limiting not covered by tests (404s bypass guards)                                         | e2e test with a test-only route → 429 envelope                                                                                                                                              |
| 13  | Prettier rewrote the generated CSS tokens → drift check failed                                  | Generated file excluded from Prettier                                                                                                                                                       |
| 14  | `flutter_secure_storage ^9` predates AGP 9 templates                                            | Range `>=10 <12` (current major 11)                                                                                                                                                         |

## 7. Missing external credentials / accounts

Phase 01 needs **none**. Required before later phases: Apple Developer account + signing, Google Play
Console + upload key, Firebase (FCM) / APNs keys for push, a WebRTC SFU (e.g. LiveKit) for voice rooms,
SMS/e-mail provider for OTP & verification, object storage (S3-compatible) + CDN for avatars/media,
payment provider for coins/gifts, production domain + TLS, error monitoring (e.g. Sentry).
For local use you must set your own `ADMIN_SESSION_SECRET` and `ADMIN_BOOTSTRAP_PASSWORD_HASH`.

## 8. Remaining tasks

**To close Phase 01 on a developer machine (≈30 min):**

1. ✅ Done in GitHub Actions on Flutter 3.50.1 / Dart 3.14: `flutter analyze` — no issues;
   `flutter test` — 14/14 pass; release APK built (57.9 MB) and published as the `preview` release.
   Fixed on the way: freezed 3 → 4 (Dart 3.13+ removed `final` constructor params), dio's new
   `transformTimeout`, a shadowed variable, `unused_result` lints.
2. `flutter build apk --debug` (Android) and, on a Mac, `flutter build ios --debug --no-codesign`.
3. ✅ Done after the first report: the initial migration was generated by Prisma in GitHub Actions,
   extended with CHECK constraints + a partial unique index, applied to PostgreSQL 16 and smoke-tested
   (create user/profile/settings, self-friendship and duplicate active room session rejected, cascade
   delete). Apply with `pnpm --filter @soul/api prisma:deploy`.
4. `docker build` both images once (registries were blocked here).

**Deliberately left for later phases:** authentication endpoints and JWT guards, seed data for roles/
permissions/age groups (reference data, not fake data), real repositories replacing `Demo*`, voice
transport (WebRTC SFU + gateway), media uploads, push notifications, final brand artwork + trademark check.

## 9. Readiness for Phase 02

- **API, admin, shared contracts, database schema, design system, docs:** ✅ ready.
- **Mobile:** ⚠️ code-complete for Phase 01 and statically checked, but must pass the Flutter steps in §8
  first. Recommended order: run §8 → then start Phase 02 (Authentication: register/login/refresh/logout,
  user profile, age-group safety rules, admin staff accounts replacing the bootstrap login).

Phase 02 has **not** been started.
