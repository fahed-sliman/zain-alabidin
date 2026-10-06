# My Masjid - Agent Guidelines

## Project Overview
**My Masjid** is a Flutter mobile application (Arabic, RTL) for parents to track their children's Quran recitation, course enrollment, attendance, and announcements at a local mosque (masjid). The app uses a dark green (`#22675C`) + gold (`#C59B27`) color palette with the Alexandria font family.

## Architecture
- **Pattern**: BLoC (Cubit) + MVC approach
- **State Management**: `flutter_bloc` (Cubits) — UI is purely presentational; all business logic lives in Cubits
- **Theme**: Managed via `ThemeBloc` (light/dark mode toggle), not hardcoded in widgets
- **Local Storage**: `SharedPreferences` for persisting `showOnboarding`, `isLoggedIn`, `selectedChildId`
- **Navigation**: Named routes via `MaterialApp.routes`

## Coding Conventions
1. **No hardcoded values** — colors, strings, dimensions, and asset paths go in constants (`AppColors`, `AppStrings`, `AppDimensions`, `AppAssets`)
2. **Dummy UI** — screens are purely presentational; all data comes from Cubits via `BlocBuilder`/`BlocListener`
3. **Reusable components** — shared widgets live in `lib/views/shared/widgets/` (e.g., `AppCard`, `AppButton`, `BackgroundScaffold`, `LogoHeader`)
4. **Background images** — every screen except Onboarding wraps in `BackgroundScaffold` which applies the `login_background.png`/`login_background_dark.png`
5. **Equatable** — all state classes extend `Equatable`
6. **Models** — pure Dart classes with `fromJson`/`toJson` for future API integration

## Folder Structure
```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart       # Color palette
│   │   ├── app_strings.dart      # All Arabic UI strings
│   │   ├── app_dimensions.dart   # Padding, radius, sizing constants
│   │   └── app_assets.dart       # Asset path constants
│   ├── theme/
│   │   ├── app_theme.dart        # ThemeData definitions
│   │   └── theme_bloc/           # ThemeBloc + ThemeState + ThemeEvent
│   └── services/
│       └── storage_service.dart  # SharedPreferences wrapper
├── models/                       # Data models (Equatable, fromJson/toJson)
├── cubits/                       # Business logic (one folder per feature)
│   ├── app/                      # AppCubit (splash routing logic)
│   ├── onboarding/
│   ├── login/
│   ├── otp/
│   ├── select_child/
│   ├── home/
│   ├── navigation/
│   ├── recitation/
│   └── courses/
├── views/
│   ├── shared/
│   │   └── widgets/              # Reusable widgets (AppCard, AppButton, etc.)
│   ├── onboarding/
│   ├── login/
│   ├── otp/
│   ├── select_child/
│   ├── home/
│   ├── recitation/
│   ├── courses/
│   └── main_wrapper/
└── main.dart
```

## Key Rules
- **RTL**: The entire app is wrapped in `Directionality(textDirection: TextDirection.rtl)`
- **API-ready**: Cubits use `Future.delayed` + mock data now; they'll be swapped to real API calls later
- **No navigation in Cubits** — navigation is handled in `BlocListener` in the View layer
- **Theme-aware** — widgets read colors from `Theme.of(context)` or `AppColors`, never inline `Color(0xFF...)`
- **Deprecated API avoidance** — use `Color.withValues(alpha: ...)` instead of deprecated `withOpacity`
