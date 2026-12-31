# my_masjid

Flutter client for the Zain Al Abidin mosque education platform (parents, teachers, and admins).

## Requirements

- Flutter `3.32.8` (stable channel) / Dart 3
- Java 21 for Android builds
- A running `Zain-Alabidin-App` backend API

## Local development

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Run the app against a local backend:
   ```bash
   flutter run --dart-define=BASE_URL=http://<local-host>:3000
   ```
   `BASE_URL` is injected at compile time and has no production-looking default. Release builds require an HTTPS value.

3. Optional Firebase/FCM config is kept out of git (`android/app/google-services.json`, `lib/firebase_options.dart`, `firebase.json`).

## Verification

```bash
flutter analyze
flutter test
flutter build apk --release --dart-define=BASE_URL=https://api.example.com
```

CI (`.github/workflows/flutter-ci.yml`) runs analyze, tests, and a release APK verification build on pushes and pull requests.

## Project layout

- `lib/app/` – app bootstrap, routing, dependency injection
- `lib/core/` – config, networking/auth interceptor, theme, shared services
- `lib/data/` – repositories and API adapters
- `lib/cubits/` – state management
- `lib/models/` – DTOs and view models
- `lib/views/` – parent, teacher, and admin screens
- `test/` – unit, contract, repository, and widget tests

## Release notes

- Pass `--dart-define=BASE_URL=https://<render-host>` for every release build.
- Android release signing is configured from `android/key.properties` (gitignored); never commit keystores or Firebase service files.
- `flutter_*.log`, local `host` files, build outputs, and uploads are ignored and must not be committed.
