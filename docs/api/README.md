# SOUL — API (Phase 01)

Base URL (local): `http://localhost:3000` · Prefix: `/api` · Version: `/v1` (URI versioning)
Interactive docs: `http://localhost:3000/docs` · OpenAPI JSON: `/docs/openapi.json`
(Swagger is on by default in development and off in production — `SWAGGER_ENABLED`).

## Endpoints available in Phase 01

| Method | Path                  | Description                                                         |
| ------ | --------------------- | ------------------------------------------------------------------- |
| GET    | `/api/v1/health`      | Readiness. `200` when PostgreSQL and Redis answer, `503` otherwise. |
| GET    | `/api/v1/health/live` | Liveness (no dependency checks).                                    |

```json
// GET /api/v1/health → 200
{
  "success": true,
  "data": {
    "status": "ok",
    "service": "soul-api",
    "version": "0.1.0",
    "environment": "development",
    "uptimeSeconds": 42,
    "timestamp": "2026-11-28T10:00:00.000Z",
    "checks": { "database": "up", "redis": "up" }
  }
}
```

## Error envelope (all endpoints)

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "Request validation failed",
    "details": [{ "field": "email", "messages": ["email must be an email"] }]
  },
  "requestId": "4b1f…",
  "timestamp": "2026-11-28T10:00:00.000Z",
  "path": "/api/v1/…"
}
```

Codes: `BAD_REQUEST`, `VALIDATION_FAILED`, `UNAUTHORIZED`, `FORBIDDEN`, `NOT_FOUND`, `CONFLICT`,
`RATE_LIMITED`, `SERVICE_UNAVAILABLE`, `INTERNAL_ERROR`. Internal error details are logged, never
returned.

## Cross-cutting behaviour

- **Validation:** global `ValidationPipe` — unknown fields are rejected (`whitelist` + `forbidNonWhitelisted`).
- **Security headers:** helmet (HSTS, nosniff, frame options, …); `X-Powered-By` removed.
- **CORS:** allow-list from `CORS_ORIGINS`; wildcard refused in production.
- **Rate limiting:** global, `THROTTLE_LIMIT` requests per `THROTTLE_TTL_MS` per client (health exempt).
- **Request ids:** `X-Request-Id` accepted (if well-formed) or generated, echoed back, logged.
- **Logging:** pino JSON; `Authorization`, cookies, passwords and tokens are redacted.
- **Body size:** `BODY_LIMIT` (default 1 MB).

## Planned (Phase 02+)

`/auth/register`, `/auth/login`, `/auth/refresh`, `/auth/logout`, `/users/me`, `/profiles/:username`,
`/rooms` (+ realtime gateway), `/conversations`, `/friends`, `/gifts`, `/posts`, `/events`,
`/notifications`, `/reports`, `/admin/*`.
