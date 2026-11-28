# SOUL — Mobile app (Flutter)

Android + iOS client. Arabic (RTL) first, English (LTR) second, dark theme by default.

## Requirements

| Tool | Version |
| --- | --- |
| Flutter | **3.50 stable** or newer (Material ships as the `material_ui` package since 3.47) |
| Dart | 3.13+ (bundled with Flutter) |
| Android | Android Studio + SDK 36, JDK 17+ |
| iOS | **macOS + Xcode** (latest stable) + CocoaPods |

## First run

```bash
cd apps/mobile
flutter pub get                                            # also generates localizations (gen-l10n)
dart run build_runner build --delete-conflicting-outputs   # freezed + json_serializable models
flutter analyze
flutter test
flutter run --dart-define=SOUL_API_URL=http://10.0.2.2:3000   # Android emulator → host API
flutter run --dart-define=SOUL_API_URL=http://localhost:3000  # iOS simulator
```

Generated files (`*.freezed.dart`, `*.g.dart`, `lib/core/localization/generated/`) are not committed;
the two commands above recreate them.

## Structure (Clean Architecture, feature-first)

```
lib/
├── core/                 config · constants · theme · routing · networking · localization · errors · storage · widgets
├── features/<feature>/   data/ (repositories, sources) · domain/ (entities, contracts) · presentation/ (screens, providers)
├── app.dart              MaterialApp.router (theme + locale + router)
└── main.dart             bootstrap (SharedPreferences, ProviderScope)
```

* **State:** Riverpod 3 (`Provider`, `NotifierProvider`, `FutureProvider`).
* **Navigation:** go_router — `StatefulShellRoute` keeps one stack per bottom tab.
* **Networking:** Dio with auth / `Accept-Language` / `X-Request-Id` interceptor; errors are mapped to typed `Failure`s.
* **Secure storage:** tokens only in Keychain / Keystore (`flutter_secure_storage`).
* **Design tokens:** `lib/core/theme/soul_tokens.dart` is generated from
  `packages/shared-config/tokens/soul.tokens.json` (`pnpm tokens` at the repo root).

## Demo data

Phase 01 screens use repositories named `Demo*Repository`. Every screen that shows them displays
the **"بيانات تجريبية / Demo data"** badge. Sign-in/registration call the real API
(`/api/v1/auth/*`), which does not exist until Phase 02 — the app says so and offers preview mode
instead of faking a login.

## Brand assets

Launcher icons, adaptive icon, Android 12 splash and iOS launch image are generated from the SVG
masters: `bash scripts/generate-brand-assets.sh` (repo root).
