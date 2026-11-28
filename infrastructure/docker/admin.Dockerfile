# SOUL Admin — Next.js standalone image. Build from the repo root:
#   docker build -f infrastructure/docker/admin.Dockerfile -t soul-admin .

FROM node:22-alpine AS base
ENV PNPM_HOME=/pnpm PATH=/pnpm:$PATH NEXT_TELEMETRY_DISABLED=1
RUN corepack enable
WORKDIR /repo

FROM base AS build
COPY pnpm-lock.yaml pnpm-workspace.yaml package.json ./
COPY apps/admin/package.json apps/admin/
COPY packages/shared-types/package.json packages/shared-types/
COPY packages/shared-config/package.json packages/shared-config/
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile --filter @soul/admin...
COPY packages ./packages
COPY apps/admin ./apps/admin
RUN pnpm --filter @soul/shared-config --filter @soul/shared-types run build \
 && NEXT_OUTPUT=standalone pnpm --filter @soul/admin run build

FROM node:22-alpine AS runtime
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1 PORT=3001 HOSTNAME=0.0.0.0
WORKDIR /app
RUN addgroup -S soul && adduser -S soul -G soul
COPY --from=build --chown=soul:soul /repo/apps/admin/.next/standalone ./
COPY --from=build --chown=soul:soul /repo/apps/admin/.next/static ./apps/admin/.next/static
COPY --from=build --chown=soul:soul /repo/apps/admin/public ./apps/admin/public
USER soul
EXPOSE 3001
# Secrets (ADMIN_SESSION_SECRET, ADMIN_BOOTSTRAP_PASSWORD_HASH, …) are injected at runtime.
CMD ["node", "apps/admin/server.js"]
