# SOUL — Design system

**Character:** premium, dark, calm. Deep purple night surfaces, soft purple gradients, gold used
sparingly for emphasis (primary actions, active states, the brand mark).

## Tokens (single source of truth)

`packages/shared-config/tokens/soul.tokens.json` → `pnpm tokens` generates:

- Flutter: `apps/mobile/lib/core/theme/soul_tokens.dart`
- Admin CSS variables: `apps/admin/src/styles/tokens.generated.css` (mapped to Tailwind `soul-*` colors)

### Colors (dark — launch default)

| Token                  | Hex       | Use                                       |
| ---------------------- | --------- | ----------------------------------------- |
| `PRIMARY_BACKGROUND`   | `#100D20` | App background                            |
| `SECONDARY_BACKGROUND` | `#171326` | Bars, sheets, inputs                      |
| `CARD_BACKGROUND`      | `#211A32` | Cards, dialogs                            |
| `PRIMARY_PURPLE`       | `#302052` | Gradients, selected indicators            |
| `ACCENT_GOLD`          | `#E6C77A` | Primary buttons, active icons, highlights |
| `PRIMARY_TEXT`         | `#F4F0FA` | Body and titles                           |
| `SECONDARY_TEXT`       | `#AFA5C5` | Captions, hints                           |
| `BORDER_COLOR`         | `#45365D` | Dividers, outlines                        |
| `SUCCESS_COLOR`        | `#55C99A` | Success, online presence                  |
| `ERROR_COLOR`          | `#EF6B78` | Errors, live badge, destructive actions   |

Supporting tones (derived): `purpleGlow #6B4FA8` (gradient end), `goldDeep #B8934A` (gold gradient end).

**Contrast (WCAG 2.1, verified by `apps/mobile/test/design_tokens_test.dart`):** primary text ≥ 14.8:1,
secondary text ≥ 7.1:1, gold ≥ 10.1:1 on all dark surfaces; dark text on gold 11.6:1. All pass AA.

A **light palette** is defined (`color.light`) and wired into `SoulTheme.light()` but not exposed in
the UI until a later release.

### Typography

| Script | Family    | Weights bundled       |
| ------ | --------- | --------------------- |
| Arabic | **Cairo** | 400 · 500 · 600 · 700 |
| Latin  | **Inter** | 400 · 500 · 600 · 700 |

The active locale picks the primary family; the other is the fallback, so mixed Arabic/English text
renders correctly. Scale: display 32 · headline 24 · title 18 · body 15 · body-small 13 · label 14 ·
caption 12. Fonts are bundled (SIL OFL 1.1, see `apps/mobile/assets/fonts/OFL.txt`), never downloaded
at runtime.

### Spacing, radius, motion

Spacing 2 · 4 · 8 · 12 · 16 · 24 · 32 · 48 — Radius 8 · 12 · 16 · 24 · pill — Motion 150 / 250 / 400 ms
(admin honours `prefers-reduced-motion`).

## Components

| Component                                                     | Flutter                                                             | Admin                                 |
| ------------------------------------------------------------- | ------------------------------------------------------------------- | ------------------------------------- |
| Button (primary / secondary / ghost, loading)                 | `SoulButton`                                                        | Tailwind classes on `<button>`        |
| Input (label, validation, password toggle, LTR-forced fields) | `SoulTextField`                                                     | login form inputs                     |
| Card (flat / gradient)                                        | `SoulCard`                                                          | `Card`, `.soul-card`                  |
| Avatar (initials fallback, online dot, speaking ring)         | `SoulAvatar`                                                        | users table avatar                    |
| Navigation                                                    | `AppShell` bottom `NavigationBar`                                   | `Sidebar` (desktop) + drawer (mobile) |
| Bottom sheet                                                  | `showSoulBottomSheet`                                               | —                                     |
| Dialog                                                        | `showSoulConfirmDialog`                                             | —                                     |
| Notification                                                  | `showSoulNotice` (info/success/error)                               | `DemoNotice`, `Badge`                 |
| Loading / empty / error                                       | `SoulLoading`, `SoulEmptyState`, `SoulErrorState`, `AsyncValueView` | API status card                       |
| Demo marker                                                   | `DemoBadge`                                                         | `DemoNotice`                          |

## RTL rules

- Arabic is the default; direction follows the locale automatically (`Directionality`, `dir="rtl"`).
- Use directional APIs only: `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`
  (Flutter) and logical CSS (`ps-*`, `start-*`, `text-start`) in the admin.
- Emails, usernames, URLs, versions and the "SOUL" wordmark are forced LTR inside RTL layouts.
- Directional icons that imply motion (back, logout) are mirrored in RTL.

## Brand assets

See [`brand/README.md`](brand/README.md).
