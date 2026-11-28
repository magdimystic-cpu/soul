#!/usr/bin/env bash
# Checks the local toolchain for SOUL development. Never installs anything.
set -uo pipefail

ok()   { printf "  \033[32m✓\033[0m %-14s %s\n" "$1" "$2"; }
warn() { printf "  \033[33m!\033[0m %-14s %s\n" "$1" "$2"; }
miss() { printf "  \033[31m✗\033[0m %-14s %s\n" "$1" "$2"; MISSING=$((MISSING+1)); }
MISSING=0

check() { # name command hint
  if command -v "$2" >/dev/null 2>&1; then
    ok "$1" "$("$2" --version 2>&1 | head -1)"
  else
    miss "$1" "not found — $3"
  fi
}

echo "SOUL environment doctor"
echo "Core (API + Admin):"
check "Node.js" node "install Node 22 LTS (https://nodejs.org or nvm)"
check "pnpm" pnpm "corepack enable && corepack prepare pnpm@10 --activate"
check "Git" git "https://git-scm.com"
echo "Services:"
if command -v docker >/dev/null 2>&1; then
  ok "Docker" "$(docker --version)"
  docker compose version >/dev/null 2>&1 && ok "Compose" "$(docker compose version | head -1)" || miss "Compose" "Docker Compose v2 plugin required"
  docker info >/dev/null 2>&1 || warn "Docker" "daemon not running"
else
  warn "Docker" "not found — or run PostgreSQL 16 + Redis 7 natively"
fi
echo "Mobile:"
check "Flutter" flutter "https://docs.flutter.dev/get-started/install (3.50 stable or newer)"
check "Dart" dart "bundled with Flutter"
if [[ "$(uname -s)" == "Darwin" ]]; then
  check "Xcode" xcodebuild "install Xcode from the App Store"
  check "CocoaPods" pod "sudo gem install cocoapods (or brew install cocoapods)"
else
  warn "iOS" "iOS builds need macOS + Xcode (not available on $(uname -s))"
fi
if [[ -n "${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}" ]]; then ok "Android SDK" "${ANDROID_HOME:-$ANDROID_SDK_ROOT}"; else warn "Android SDK" "ANDROID_HOME not set (install Android Studio)"; fi
check "Java" java "JDK 17+ (bundled with Android Studio)"
echo "Tools:"
command -v rsvg-convert >/dev/null 2>&1 && ok "librsvg" "brand asset generation available" || warn "librsvg" "only needed to regenerate brand PNGs"
[[ -f .env ]] && ok ".env" "present" || warn ".env" "missing — run: cp .env.example .env"

echo
[[ $MISSING -eq 0 ]] && echo "All required tools found." || echo "$MISSING required tool(s) missing (see above)."
exit 0
