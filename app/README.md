# SpendFlow (Flutter app)

The SpendFlow mobile client — Android-first, iOS-ready. Talks to the FastAPI
backend in `../backend`. Riverpod + go_router + dio, fl_chart, a Material 3 theme
translated from the SpendFlow design system.

> **Note on this handoff:** this folder contains the complete `lib/` source +
> `pubspec.yaml`, but **not** the platform scaffolding (`android/`, `ios/`,
> `web/`). Those are generated per-machine by `flutter create` (step 1 below) so
> they match your exact Flutter version. Drop this `lib/` on top and you're set.

## First run — checklist

```bash
# 0. Have the backend running first (see ../backend/README.md):
#    cd ../backend && uvicorn app.main:app --reload

# 1. Generate platform scaffolding into THIS folder.
#    From the repo root:
cd app
flutter create .                 # creates android/ ios/ web/ around the existing lib/

# 2. Get packages.
flutter pub get

# 3. Run, pointing at your backend.
#    Android emulator (host's localhost is 10.0.2.2 — this is the default):
flutter run

#    iOS simulator / desktop / web (localhost):
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1

#    Real device on your LAN (use your machine's IP):
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000/api/v1
```

Then in the app: **Create account** → check the **backend console** for the
6-digit PIN (dev email mode prints it) → **Log in** with email + PIN → add an
expense with the center **+** button → set a monthly budget in **Settings**.

`flutter create .` will not overwrite the existing `lib/`, `pubspec.yaml`, or
`analysis_options.yaml`. If it asks, keep ours.

## Configuration

- **API base URL** — `--dart-define=API_BASE_URL=...`. Default
  `http://10.0.2.2:8000/api/v1` (Android emulator → host localhost).
- **Fonts** — Poppins + Inter are pulled at runtime via `google_fonts` (no font
  binaries vendored). To ship fully offline, add the `.ttf` files under
  `assets/fonts/` and declare them in `pubspec.yaml`.
- **Icons** — Flutter's built-in Material Icons; category icons resolve from the
  API's ligature names in `lib/core/theme/category_palette.dart`.

## Architecture

```
lib/
  main.dart                     # ProviderScope + MaterialApp.router
  core/
    theme/                      # tokens.dart, app_theme.dart, category_palette.dart
    api/                        # dio client + Bearer/refresh interceptor, token store
    router/app_router.dart      # go_router + auth redirect
    utils/                      # money + date formatting
  data/
    models/                     # User, Category, Expense, Dashboard, TokenPair (fromJson)
    repositories/               # one per API area, throw ApiException
  state/                        # Riverpod providers + controllers (auth/dashboard/history)
  shared/widgets/               # design-system components (buttons, cards, donut, chips…)
  features/
    splash/  auth/  dashboard/  expenses/  history/  settings/
    home_shell.dart             # bottom nav + center FAB
```

State: **Riverpod**. Routing + auth-gated redirects: **go_router**. Networking:
**dio** with an interceptor that attaches the access token and silently refreshes
once on a 401 (falling back to logout). Tokens live in **flutter_secure_storage**.

## API contract this client expects

- Money arrives as 2-decimal **strings** (`"1250.00"`) — parsed via `Money.parse`.
- Category `color` is a **token name** (`--cat-food`) → mapped to a Flutter color.
- Category `icon` is a **ligature** (`restaurant`) → mapped to a Material icon.
- Budget `state` ∈ `healthy | caution | over | no_budget` drives banner tone.
- Auth: `POST /auth/login {email, pin}` → `{access_token, refresh_token}`.

## Heads-up (couldn't be machine-checked here)

This source was written without a Dart toolchain available, so run
`flutter analyze` once after `flutter pub get`. Two version-sensitive spots to
know about:
- **fl_chart** is pinned to `^0.68.0`; the tooltip API (`getTooltipColor`) matches
  that version. If you bump fl_chart, that call may need adjusting.
- Colors use `withOpacity(...)` for broad SDK compatibility; on Flutter 3.27+ the
  analyzer may suggest `withValues(...)` (a non-blocking deprecation notice).
