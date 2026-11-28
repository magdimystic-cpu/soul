# Deployment (prepared, not executed in Phase 01)

| Component     | Artifact                                 | Notes                                                                                                                                                                                   |
| ------------- | ---------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| API           | `infrastructure/docker/api.Dockerfile`   | Stateless; scale horizontally. Needs `DATABASE_URL`, `REDIS_URL`, `CORS_ORIGINS`, `TRUST_PROXY=true` behind a load balancer. Run `prisma migrate deploy` before starting a new version. |
| Admin         | `infrastructure/docker/admin.Dockerfile` | Next.js standalone server. Needs `ADMIN_SESSION_SECRET`, `ADMIN_BOOTSTRAP_*`, `ADMIN_API_URL`. Serve only over HTTPS (session cookie is `Secure` in production).                        |
| PostgreSQL 16 | managed service recommended              | Daily backups + point-in-time recovery. App role without `UPDATE/DELETE` on `audit_logs`.                                                                                               |
| Redis 7       | managed service recommended              | `requirepass`/ACL + TLS (`rediss://`).                                                                                                                                                  |
| Mobile        | App Store / Google Play                  | Release signing keys stay outside the repository (`key.properties`, Xcode signing).                                                                                                     |

## Production checklist

- [ ] `NODE_ENV=production`, `SWAGGER_ENABLED=false` (default in production).
- [ ] Strong unique secrets from a secret manager — never from committed files.
- [ ] `CORS_ORIGINS` lists only the real admin origin(s); wildcard is rejected at startup.
- [ ] HTTPS everywhere; HSTS is sent by the API (helmet).
- [ ] Database migrations applied with `pnpm --filter @soul/api prisma:deploy`.
- [ ] Health probes: liveness `GET /api/v1/health/live`, readiness `GET /api/v1/health`.
- [ ] Log shipping of the API's JSON logs (pino); `Authorization`/cookies are redacted.
