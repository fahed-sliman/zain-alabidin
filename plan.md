# My Masjid — Refactor & Real-API Integration Plan

> Goal: make the code readable, enforce MVC + BLoC, give every screen a reusable widget set
> (so date badges, headers, filters look identical everywhere), then link the app to the real API.

---

## 1. Locked decisions

| # | Decision |
|---|---|
| **D1** | Packages: `dio`, `get_it`, `flutter_secure_storage`, `intl` |
| **D2** | Access token in `flutter_secure_storage`. `SharedPreferences` keeps only non-sensitive prefs (onboarding, theme, selected child) |
| **D3** | `BASE_URL` via `--dart-define`, with a debug fallback constant so the app runs immediately |
| **D4** | **No mock-repository / `USE_MOCK_API` layer.** Screens that have an endpoint → wired to real API. Screens with no endpoint → existing mock code kept **untouched** |
| **D5** | `/users/students` returns `id` → sent as `x-student-id` |
| **D6** | Homework card renders `latestRecitation.requiredSurah / requiredFrom / requiredTo` |
| **D7** | Person/surah names displayed as returned, plus an Arabic surah-name map applied at display time |
| **D8** | Attendance filter = **course-name chip**: `الكل` → `courseId` omitted (backend returns all); a course → its `courseId`. Status chip unchanged. Session chip removed |
| **D9** | Notes, Notifications **and Surah list** all wired to real endpoints |
| **D10** | Announcements: keep pinned section + category filter rendered but **disabled/placeholder** (API has neither field) |
| **D11** | `grade` (0–100) → normalised to **1–10**, rendered `9/10` in the existing `بتقدير:` pill |
| **D12** | Notifications: read-only styling + local unread badge count (no mark-as-read endpoint) |
| **D13** | Verification: `flutter analyze` = 0 **and** unit tests **and** one widget test per screen |
| **D14** | Recitation: `date` is the only **server** param; the course/name chip is a **client-side** filter over the returned list |
| **D15** | **Global: any endpoint returning no data → shared `AppEmptyState`** (failure → `AppErrorState` with retry) |

### Assumptions (flag if wrong)

- **A1** Resend OTP re-calls `POST /users/login` (no dedicated endpoint).
- **A2** No refresh token → on `401` the interceptor clears the session and routes to `/login`.
- **A3** Announcement covers become `Image.network(firstAttachment)` with `mosqueLogo` fallback.
- **A4** `attendanceState` ∈ `present | absent | late`; `grade` parsed with `double.tryParse(…) ?? 0`, then `(v / 10).round().clamp(1, 10)`.
- **A5** `attendance?courseId=` omitted entirely when `الكل` is selected.
- **A6** Date normaliser accepts both `2026-09-04` and `2026-08-31T21:00:00.000Z`, rendered `d/M/yyyy`.
- **A7** Surah-progress merge: API returns `[]` → `AppEmptyState`; otherwise returned items merged over the local 114-name list (API values win, local fills the remainder).

---

## 2. API contract → code map

| # | Endpoint | Headers | Repo | Cubit | Screen |
|---|---|---|---|---|---|
| 1 | `POST /users/login` `{email}` → `{message}` | — | AuthRepository | LoginCubit | login |
| 2 | `POST /users/verify-otp` `{email,otp}` → `{accessToken}` | — | AuthRepository | OtpCubit | otp |
| 3 | `GET /users/profile` → `{account, students}` | Bearer | StudentRepository | ProfileCubit | profile |
| 4 | `GET /users/students` → `[{id,firstName,lastName,isActive}]` | Bearer | StudentRepository | SelectChildCubit | select_child |
| 5 | `GET /users/student-dashboard` | Bearer + `x-student-id` | DashboardRepository | HomeCubit | home |
| 6 | `GET /courses/quran` · `GET /courses/scientific` | Bearer + `x-student-id` | CoursesRepository | CoursesCubit | courses (+ home, + attendance filter options) |
| 7 | `GET /recitations/page?date=` | Bearer + `x-student-id` | RecitationRepository | RecitationCubit | recitation |
| 8 | `GET /attendance?courseId=` | Bearer + `x-student-id` | AttendanceRepository | AttendanceCubit | attendance |
| 9 | `GET /announcements/parent` | Bearer | AnnouncementsRepository | AnnouncementsCubit | announcements, detail |
| 10 | `GET /users/student-notifications` | Bearer + `x-student-id` | NotificationsRepository | **NotificationsCubit (new)** | notifications |
| 11 | `GET /parent-notes/student` | Bearer + `x-student-id` | NotesRepository | **NotesCubit (new)** | notes |
| 12 | `GET /recitations/surahs/progress` | Bearer + `x-student-id` | **ProgressRepository (new)** | **ProgressCubit (new)** | surah list |

---

## 3. Model remapping (current → API shape)

| Model | New shape + derived getters |
|---|---|
| `ChildModel` → **`StudentModel`** | `{id, firstName, lastName, isActive}` + `displayName`, `avatarPath` → `AppAssets.childAvatar`. `mockChildren` / `mockById` **deleted** (D5) |
| `ParentModel` | `{name, email, dateOfJoin}` from `account`; `students` hoisted into `ProfileState` |
| `DashboardData` → **`StudentDashboard`** | `{studentName, latestRecitation, courses, announcements}` + derived `latestRecitationTitle/ayatsRange/surahName` and `homeworkRecitation{surah,from,to}` (D6) |
| `RecitationRecord` | `{surahName, fromAyah, toAyah, ayahsCount, notes, grade, sessionDate}` + derived `ayatsRange`, `rating` (D11), `teacherNote` |
| `RecitationSummary` | `{totalPages, totalSurahs, totalAyahs}` (unchanged) |
| `AttendanceRecord` | `{courseName, courseSchedule, sessionDate, attendanceState}` → drop `sessionName`, `description`, `id`. Derived `date`, `kind` |
| `AttendanceSummary` | `{attendanceDays, absenceDays, latenessDays, attendancePercentage}`. **Labels fixed** (current card mis-maps them) |
| `CourseModel` / `CourseDetailsModel` → **one `CourseModel`** | `{id, name, description, type, isActive, scheduleType, createdAt, updatedAt, isEnrolled}`. Tab = `type` (`دورة قرآن` / `دورة علمية`) |
| `AnnouncementModel` | Normalise two shapes into `{title, content, date, imageUrl}` (dashboard `attachments[]` vs parent `firstAttachment`) |
| **`TeacherNote` (new)** | `{teacher:{id,name}, date, content}` |
| **`NotificationModel` (new)** | `{id, title, body, type, isRead, readAt, createdAt}` |
| **`SurahProgress` (new)** | `{name, totalAyahs, recitedAyahsCount, percentage, isCompleted}` |

---

## 4. Target architecture (MVC + BLoC)

```
lib/
├── main.dart                       # ~35 lines: init storage, setupInjection, runApp
├── app/                            # NEW — composition root
│   ├── my_app.dart                 # MaterialApp, theme, RTL builder
│   ├── app_router.dart             # named routes + their BlocProviders
│   └── injection.dart              # get_it: ApiClient, AuthService, 12 repos, cubit factories
├── core/
│   ├── config/app_config.dart      # NEW — baseUrl, from --dart-define
│   ├── constants/                  # app_colors, app_strings, app_dimensions, app_assets, app_endpoints
│   ├── errors/                     # NEW — AppException, Failure, dio_error_mapper.dart
│   ├── network/                    # NEW — api_client.dart, auth_interceptor.dart
│   ├── services/                   # storage_service.dart, auth_service.dart (token + studentId)
│   ├── theme/                      # unchanged
│   └── utils/                      # NEW — date_time_ext.dart, surah_names.dart, grade_label.dart
├── data/repositories/              # NEW — 12 abstract + Api implementations
├── models/                         # fromJson/toJson (kept at this path per AGENTS.md)
├── cubits/                         # + progress/, notifications/, notes/ — zero inline mock data
└── views/                          # presentational only
```

**MVC** = `models/` (M) · `cubits/` (C) · `views/` (V) · `data/` + `core/network` (service layer behind C).

---

## 5. Shared widget library (Phase 1)

| New shared widget | Eliminates |
|---|---|
| **`AppDateBadge`** | 5 near-identical date pills with differing padding/font/radius — `recitation_record_card:34`, `attendance_record_card:56`, `announcements_screen:120`, `notifications_screen:190`, `notes_screen:161` (plus `announcement_detail`, `parent_info_card` which have none) |
| `AppScreenScaffold` (Background + AppHeaderBar + title/leading/actions) | The same 15-line `Column{AppHeaderBar, Expanded}` shell in **7 screens** |
| `AppSectionTitle` | `_SectionTitle` (profile), inline `attendanceLog` / `سجل التسميع` |
| `AppLoading` | 8× `Center(child: CircularProgressIndicator())` |
| `AppEmptyState` | `_EmptyState` (attendance), `noData` centres — now used by **all 12 endpoints** per D15 |
| `AppErrorState` (message + retry) | Required for real-API failures |
| `AppFiltersRow` (label + chips) | `_FiltersRow` (attendance) + inline duplicate at `recitation_screen:59` |
| `AppConfirmDialog` | `_confirmLogout` (profile) |
| `AppSwitchTile` | `_ThemeToggleTile` (profile) |

`recitation_screen.dart:128 _buildFilterDropdown` is a re-implementation of the existing `AppFilterChip` — which today is imported by only 1 of its 7 eligible screens. It becomes the single filter control.

---

## 6. Phases — each ends compiling and committed

### Phase 0 · Hygiene & dead code
- [x] Clear all 9 baseline analyzer issues: 4 unused imports in `main.dart`, 3 non-snake_case filenames, 2 `withOpacity` in `surah_saved`.
- [x] Rename `NotificationsScreen.dart` → `notifications_screen.dart`, `NotesScreen.dart` → `notes_screen.dart`, `surachSaved.dart` → `surah_list_screen.dart`.
- [x] `grep`-confirm then delete the 4 dead one-line export shims (`login_header`, `otp_header`, `select_child_header`, `home/widgets/custom_bottom_navigation`) and the orphaned `announcements/widgets/announcement_item_card.dart`.
- [x] Remove the 61 unused `AppStrings` constants.
- [x] Fix bugs: `AttendanceSummaryCard` label mis-mapping; `AppAssets.announcementImages` = same path ×5; `NotesScreen` asset missing the `assets/` prefix; inline `Color.fromARGB` in `parent_info_card`; `'عرض الكل'` duplicating `AppStrings.viewAll`.
- [x] Move remaining inline Arabic literals into `AppStrings`.
- **✓ gate: `flutter analyze` → 0 issues**

### Phase 1 · Shared widget library + `AppDateBadge`
- [x] Add §5 widgets; `AppDateBadge` becomes the **only** date renderer — identical output in recitation, attendance, announcements, notification, notes, announcement detail, profile.
- [x] Backfill every screen with `AppScreenScaffold`, `AppSectionTitle`, `AppLoading`, `AppEmptyState`.
- [x] `AppErrorState` added but intentionally unused until Phase 5 gives cubits failure states.
- **✓ gate: `flutter analyze` → 0 · no screen renders a date pill or a bare loading spinner itself**
  - `AppScreenScaffold` used by home, recitation, attendance, courses, announcements, announcement_detail, profile, notes, notifications, surah_list (adds a `header:` slot for `HomeHeader`; `onBack:` renders the standard circular back button).
  - Auth screens (login, otp, select_child) keep `BackgroundScaffold` + `LogoHeader`/`GoldBottomBar`.
  - Deleted `courses_header.dart` and `home/widgets/section_header.dart` (both absorbed); `profile_menu_tile.dart` → `shared/widgets/app_menu_tile.dart`.

### Phase 2 · Per-screen extraction (thin Views)
Every screen file drops to **≤ ~80 lines**: Bloc wiring + `AppScreenScaffold` + a `widgets/` tree.
- [x] `recitation/` → `widgets/filter_row.dart` (`RecitationFiltersRow`, hooks ready for the Phase 5 date/course pickers), `widgets/record_list.dart`
- [x] `attendance/` → `widgets/filters_row.dart` (`AttendanceFiltersRow`), `widgets/status_dropdown.dart` (only one dropdown exists; added `AppStrings.filterStatus` — the unselected chip wrongly showed `'الدورة'`)
- [x] `profile/` → `widgets/children_card.dart`, `widgets/theme_toggle_tile.dart`
- [x] `notifications/` → `widgets/notification_card.dart`
- [x] `notes/` → `widgets/note_card.dart`
- [x] `surah_list/` → `widgets/surah_progress_tile.dart` (names already in `core/utils/surah_names.dart`)
- [x] `announcements/` → `widgets/announcement_item_card.dart`, `widgets/hero_image.dart`, `widgets/meta_row.dart`
- **✓ gate: `flutter analyze` → 0 · no screen declares a private `StatelessWidget`**

Screen line counts after extraction: notes 38 · surah_list 35 · main_wrapper 40 · splash 57 ·
announcements 63 · announcement_detail 62 · attendance 67 · courses 65 · notifications 83 ·
recitation 87 · otp/login/select_child 76 · profile 105 (logout handler) · onboarding 118 · home 120.
`home/` and `onboarding/` keep their content inline — no private widgets, not on the checklist.

### Phase 3 · Network + auth foundation
- [x] Add D1 deps (`dio ^5.7`, `get_it ^8.0`, `flutter_secure_storage ^9.2`, `intl ^0.20`); `core/config/app_config.dart` (D3 `--dart-define` + debug fallback); `core/constants/app_endpoints.dart` (all 12 paths + the 2 course paths).
- [x] `core/network/api_client.dart`: base URL, connect/receive timeouts, `Accept`/`Content-Type`, `_guard` maps every `DioException` → `AppException`.
- [x] `core/network/auth_interceptor.dart`: `Authorization: Bearer`, `x-student-id` (D5), `401` → `authService.clearSession()` + `onUnauthorized(failure)` (A2).
- [x] `core/errors/{failure,app_exception,dio_error_mapper}.dart` → Arabic messages (timeout / network / 400 / 401 / 404 / 5xx / `{message}` passthrough); 6 new `AppStrings.error*` constants.
- [x] `core/services/auth_service.dart` (secure storage): `token`, `studentId`, `studentName`, `isAuthenticated()`, `clearSession()`.
- [x] `data/repositories/auth_repository.dart`: `requestOtp`, `verifyOtp`, `logout`.
- [x] `app/injection.dart` → `setupInjection(storageService:, onUnauthorized:)`; `main()` calls it before `runApp`.

> Deferred to **Phase 6** (they belong together): `main.dart` → ~35 lines (`MyApp` moves to
> `app/my_app.dart`) and the app-layer `onUnauthorized` → `navigatorKey` → `/login` wiring.
> `AuthInterceptor` already accepts the callback; only the argument is missing.
- **✓ gate: login → OTP → token persisted, against the real API**

### Phase 4 · Models + 12 repositories
- [ ] Apply §3 model remapping (all `fromJson`/`toJson`).
- [ ] 12 repositories: abstract + `ApiXRepository`, registered in `injection.dart` (D4 — no mock twins).
- **✓ gate: repos hit real endpoints; empty payloads produce data-shaped empties, not crashes**

### Phase 5 · Cubits consume repositories
- [ ] All cubits take repositories by constructor; **delete every inline `Future.delayed` mock block**.
- [ ] States gain `Failure? failure`; fix `copyWith` so filters can actually be cleared (`attendance_cubit:79`, `announcements_cubit`).
- [ ] New `NotificationsCubit`, `NotesCubit`, `ProgressCubit`.
- [ ] `LoginCubit` → `requestOtp`; `OtpCubit.verifyOtp` → token, then `GET /users/profile`.
- [ ] `SelectChildCubit` → `/users/students`; `ProfileCubit` → `/users/profile`.
- [ ] `HomeCubit` → dashboard + homework card (D6) + latest recitation card.
- [ ] `CoursesCubit.changeTab` → `/courses/quran` | `/courses/scientific`.
- [ ] `RecitationCubit` → `date` query param (D14) + client-side name filter + D11 grade.
- [ ] `AttendanceCubit` → `courseId` per D8, options from the courses endpoints; client-side status filter.
- [ ] `AnnouncementsCubit` → `/announcements/parent`; pinned/category stay disabled (D10).
- [ ] `ProgressCubit` → `/recitations/surahs/progress` + A7 merge.
- **✓ gate: every screen with an endpoint loads real data; all others show `AppEmptyState`/`AppErrorState`**

### Phase 6 · Routing & composition cleanup
- [x] `MyApp` → `app/my_app.dart`; routes → `app/app_router.dart`; providers → `app/injection.dart`.
- [x] Splash `AppCubit` resolves its route from `AuthService` (no more `ChildModel.mockById`).
- **✓ gate: cold start → correct route; analyze clean** ✅

### Phase 7 · Tests + docs
- [x] **Unit**: every model's `fromJson` (incl. missing/null fields); date normaliser (both formats);
      grade 0–100 → 1–10; surah-progress merge; error mapper; plus a `*_cubit_test.dart` per cubit
      and `core/utils/` tests.
- [x] **Widget**: splash/onboarding/login/otp/select_child (`auth_flow_screens_test`), main_wrapper,
      home/recitation/attendance/announcements/courses/profile/notifications/notes
      (`main_screens_test`), covering loading / success / empty / failure where applicable.
- [x] **✓ gate: `flutter analyze` → 0, `flutter test` → 187 green** ✅
- [x] Update `AGENTS.md`: new `app/`, `data/`, `core/network/`, `core/utils/` folders; rule "cubits hold no data, they call repositories". ✅
- Remaining (optional): direct repository-level / `AuthInterceptor` unit tests.


---

## 7. Risks

| Risk | Mitigation |
|---|---|
| `attendance?courseId=` omission rejected by backend | Isolated in `AttendanceRepository`; fall back to first course id (one line) |
| `firstAttachment` may be an object not a URL | Tolerant `dynamic → String?` parser + `errorBuilder` fallback |
| `date` required on `/recitations/page` | Default to today when the chip is unset (one line) |
| `x-student-id` int vs string | Sent through `toString()`; header name is a single constant |
| Surah-progress merge ordering | API items win; local 114-list fills remainder; `[]` → `AppEmptyState` |
| Secure storage unavailable (web) | `flutter_secure_storage` guard + in-memory fallback |

---

> **Note:** dead `AppStrings` were pruned in Phase 7 (`loading`, `back`, `fromAyah`, `toAyah`,
> `pinnedAnnouncements`, `allAnnouncements`, `allCategories`). `allCourses` and `today` are now
> referenced. Full sweep: 110 constants, 0 unused.

## 8. Status log

> **Phase 4/5 are executed feature-by-feature** (model + repository + cubit + views together,
> `flutter analyze` gate after each) because models, cubits and views are mutually coupled.
> The two phases therefore interleave rather than running as sequential blocks.

| Phase | State | Commit |
|---|---|---|
| 0 · Hygiene | **done** | uncommitted |
| 1 · Shared widgets | **done** | uncommitted |
| 2 · Screen extraction | **done** | uncommitted |
| 3 · Network/auth | **done** | uncommitted |
| 4/5 · Auth | **done** — `LoginCubit`/`OtpCubit` on `AuthRepository`, token → secure storage | uncommitted |
| 4/5 · Students/profile | **done** — `StudentModel`, `ParentModel`, `SelectChildCubit`, `ProfileCubit`, `ChildModel` deleted | uncommitted |
| 4/5 · Dashboard | **done** — `StudentDashboard`, `RecitationBrief`, `DashboardRepository`, `HomeCubit` | uncommitted |
| 4/5 · Courses | **done** — unified `CourseModel`, `CoursesRepository`, `CoursesCubit` | uncommitted |
| 4/5 · Announcements | **done** — normalised `AnnouncementModel`, `AnnouncementsRepository`, `AnnouncementsCubit` | uncommitted |
| 4/5 · Recitation | **done** — `RecitationRecord`/`RecitationSummary`, `RecitationRepository` (`?date=`), client-side name filter, D11 grade | uncommitted |
| 4/5 · Attendance | **done** — `AttendanceRepository` (`?courseId=`), course+status chips, fixed summary label mapping | uncommitted |
| 4/5 · Notifications | **done** — `NotificationModel`, `NotificationsRepository`, `NotificationsCubit`, local unread badge (D12) | uncommitted |
| 4/5 · Notes | **done** — `TeacherNote`, `NotesRepository`, `NotesCubit` | uncommitted |
| 4/5 · Surah progress | **done** — `SurahProgress`, `ProgressRepository`, `ProgressCubit`, A7 merge + empty state | uncommitted |
| 6 · Routing | **done** — `app/my_app.dart`, `app/app_router.dart` (`AppRoutes`+`appNavigatorKey`), `AppCubit` from `AuthService` | in `d10fa9f` |
| 7 · Tests | **done** — `flutter analyze` 0 + `flutter test` 187 green; `AGENTS.md` updated; dead strings pruned | uncommitted |

---

## 9. How to run against the API

```bash
# real backend
flutter run --dart-define=BASE_URL=https://your-api-host

# debug fallback (ships with the app)
flutter run
```
