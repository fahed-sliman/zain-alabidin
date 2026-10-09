# My Masjid - Agent Guidelines

## Project Overview
**My Masjid** is a Flutter mobile application (Arabic, RTL) for parents to track their children's Quran recitation, course enrollment, attendance, and announcements at a local mosque (masjid). The app uses a dark green (`#22675C`) + gold (`#C59B27`) color palette with the Alexandria font family.

## Architecture
- **Pattern**: Layered MVC-ish — `views/` (presentation) → `cubits/` (state) → `data/repositories/` (API) → `core/network` (HTTP)
- **State Management**: `flutter_bloc` (Cubits) — UI is purely presentational; all business logic lives in Cubits
- **Dependency Injection**: `get_it` service locator (`lib/app/injection.dart`), set up in `main()`; repositories resolved via `getIt<Repo>()`
- **Networking**: `dio` wrapped by `ApiClient` with an `AuthInterceptor` that adds `Authorization: Bearer <token>` and `x-student-id`, and routes `401` back to `/login`
- **Theme**: Managed via `ThemeBloc` (light/dark mode toggle), not hardcoded in widgets
- **Session Storage**: token + selected student id in `flutter_secure_storage` (`AuthService`); `SharedPreferences` (`StorageService`) for `showOnboarding`, `themeMode`, `isLoggedIn`, `selectedChildId`
- **Navigation**: Named routes centralized in `lib/app/app_router.dart` (`AppRoutes` constants); `MaterialApp.routes` is built by `AppRouter`, with a global `appNavigatorKey` for non-UI navigation

## Coding Conventions
1. **No hardcoded values** — colors, strings, dimensions, asset paths and route names go in constants (`AppColors`, `AppStrings`, `AppDimensions`, `AppAssets`, `AppRoutes`)
2. **Dummy UI** — screens are purely presentational; all data comes from Cubits via `BlocBuilder`/`BlocListener`
3. **Reusable components** — shared widgets live in `lib/views/shared/widgets/` (e.g., `AppCard`, `AppButton`, `AppScreenScaffold`, `AppDateBadge`, `AppEmptyState`, `AppErrorState`, `AppLoading`)
4. **Every screen** wraps in `AppScreenScaffold`; `AppDateBadge` is the single date renderer; every API list has an `AppEmptyState`/`AppErrorState`(retry)/`AppLoading` path
5. **Equatable** — all state classes extend `Equatable`
6. **Models** — pure Dart classes with `fromJson`/`toJson`; parsing is tolerant of `camelCase`/`snake_case` via `lib/core/utils/json_reader.dart`
7. **Errors** — repositories throw `AppException(Failure)`; Cubits copy `failure` into state and views render `AppErrorState`

## Folder Structure
```
lib/
├── app/
│   ├── my_app.dart               # Composition root widget (theme, RTL, routes)
│   ├── app_router.dart           # AppRoutes constants + routes table + appNavigatorKey
│   └── injection.dart            # get_it registrations + setupInjection()
├── core/
│   ├── config/app_config.dart    # BASE_URL (--dart-define), timeouts, headers
│   ├── constants/
│   │   ├── app_colors.dart       # Color palette
│   │   ├── app_strings.dart      # All Arabic UI strings
│   │   ├── app_dimensions.dart   # Padding, radius, sizing constants
│   │   ├── app_assets.dart       # Asset path constants
│   │   └── app_endpoints.dart    # API paths
│   ├── errors/                   # Failure, AppException, dioErrorToFailure
│   ├── network/                  # ApiClient + AuthInterceptor
│   ├── services/
│   │   ├── storage_service.dart  # SharedPreferences wrapper
│   │   └── auth_service.dart     # Secure token/student storage
│   ├── theme/
│   │   ├── app_theme.dart        # ThemeData definitions
│   │   └── theme_bloc/           # ThemeBloc + ThemeState + ThemeEvent
│   └── utils/                    # json_reader, date_time_ext, grade_label, surah_names
├── data/repositories/            # One repository per endpoint group (abstract + Api impl)
├── models/                       # Data models (Equatable, fromJson/toJson)
├── cubits/                       # Business logic (one folder per feature)
│   └── app, onboarding, login, otp, select_child, navigation, home,
│       profile, courses, announcements, recitation, attendance,
│       notifications, notes, progress
└── views/
    ├── shared/
    │   └── widgets/              # Reusable widgets (AppCard, AppButton, etc.)
    └── onboarding, login, otp, select_child, home, profile, recitation,
        courses, announcements, attendance, notifications, notes,
        surah_saved, main_wrapper
```

## Tests
- `flutter test` and `flutter analyze` must both pass (0 issues) before finishing a change.
- `test/support/fakes.dart` holds fake repositories + `FakeAuthService`, the `TestServices`/getIt registrator, and widget helpers (`appWithProviders`, `stubRoutes`, `pumpFrames`, `usePhoneSurface`).

## Key Rules
- **RTL**: The entire app is wrapped in `Directionality(textDirection: TextDirection.rtl)`
- **API-ready** — Cubits call repositories; only `AppCubit` keeps a short splash delay
- **No navigation in Cubits** — navigation is handled in `BlocListener` in the View layer; the `401` handler uses the global `appNavigatorKey`
- **Theme-aware** — widgets read colors from `Theme.of(context)` or `AppColors`, never inline `Color(0xFF...)`
- **Deprecated API avoidance** — use `Color.withValues(alpha: ...)` instead of deprecated `withOpacity`
