# SOUL API — multi-stage production image. Build from the repo root:
#   docker build -f infrastructure/docker/api.Dockerfile -t soul-api .

FROM node:22-alpine AS base
ENV PNPM_HOME=/pnpm PATH=/pnpm:$PATH
RUN corepack enable
WORKDIR /repo

# ---- dependencies (cached by lockfile) ----
FROM base AS deps
COPY pnpm-lock.yaml pnpm-workspace.yaml package.json ./
COPY apps/api/package.json apps/api/
COPY packages/shared-types/package.json packages/shared-types/
COPY packages/shared-config/package.json packages/shared-config/
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile --filter @soul/api...

# ---- build ----
FROM deps AS build
COPY packages ./packages
COPY apps/api ./apps/api
RUN pnpm --filter @soul/shared-config --filter @soul/shared-types run build \
 && pnpm --filter @soul/api run build \
 && pnpm deploy --filter @soul/api --prod --legacy /out

# ---- runtime ----
FROM node:22-alpine AS runtime
ENV NODE_ENV=production
WORKDIR /app
RUN addgroup -S soul && adduser -S soul -G soul
COPY --from=build --chown=soul:soul /out/node_modules ./node_modules
COPY --from=build --chown=soul:soul /out/package.json ./package.json
COPY --from=build --chown=soul:soul /repo/apps/api/dist ./dist
COPY --from=build --chown=soul:soul /repo/apps/api/prisma ./prisma
USER soul
EXPOSE 3000
CMD ["node", "dist/main.js"]
