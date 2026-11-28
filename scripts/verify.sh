#!/usr/bin/env bash
# Full Phase 01 verification. Requires PostgreSQL + Redis reachable via .env (pnpm docker:up).
# Flutter checks run only when the Flutter SDK is installed.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

step() { printf "\n\033[1;35m▶ %s\033[0m\n" "$1"; }

step "Install dependencies";          pnpm install --frozen-lockfile
step "Design tokens up to date";      pnpm tokens:check
step "Formatting (Prettier)";         pnpm format:check
step "Build shared packages";         pnpm build:packages
step "Prisma schema validate";        pnpm db:validate
step "Prisma client generate";        pnpm db:generate
step "Static analysis (ESLint)";      pnpm lint
step "Type checking";                 pnpm typecheck
step "Unit tests";                    pnpm test
step "API e2e (real Postgres/Redis)"; pnpm test:e2e
step "Production builds";             pnpm build
step "Docker Compose config";         pnpm docker:config

if command -v flutter >/dev/null 2>&1; then
  pushd apps/mobile >/dev/null
  step "Flutter pub get";             flutter pub get
  step "Flutter code generation";     dart run build_runner build --delete-conflicting-outputs
  step "Dart format";                 dart format --output=none --set-exit-if-changed lib test
  step "Flutter analyze";             flutter analyze
  step "Flutter tests";               flutter test
  step "Android debug build";         flutter build apk --debug
  if [[ "$(uname -s)" == "Darwin" ]]; then
    step "iOS build (no codesign)";   flutter build ios --debug --no-codesign
  else
    echo "iOS build skipped: requires macOS + Xcode."
  fi
  popd >/dev/null
else
  echo "Flutter SDK not found — mobile checks skipped (see apps/mobile/README.md)."
fi

printf "\n\033[1;32m✓ Verification finished\033[0m\n"
