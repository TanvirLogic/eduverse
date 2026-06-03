# Eduverse — Project Audit & Roadmap

Generated: June 3, 2026
Total Dart files: ~130  |  Test files: 4 (2 dead)  |  Hardcoded colors: ~145

---

## Priority Matrix

| Priority | Area | Why |
|----------|------|-----|
| 🔴 P0 | Dead code & cleanup | Blocks progress, wastes time |
| 🔴 P0 | Mock data fallback | Ships fake data to users on API failure |
| 🔴 P0 | Security (hardcoded secrets) | Production risk |
| 🟡 P1 | Duplicate pages | Double maintenance burden |
| 🟡 P1 | Cross-feature coupling | Fragile architecture |
| 🟢 P2 | Hardcoded colors | Theming broken |
| 🟢 P2 | Missing tests | No safety net |
| 🔵 P3 | Hardcoded strings | i18n blocker |
| 🔵 P3 | Asset cleanup | Dead weight |

---

## 🔴 P0 — Must Fix

### 1. Remove dead files

- `test/helpers/pump_app.dart` — delete (file says "no longer needed")
- `test/helpers/fake_profile_provider.dart` — delete (file says "no longer needed")
- `assets/pompts/` — delete entire directory (typo, unused)
- `assets/prompts/` — delete entire directory (unused)
- `assets/images/Vector.svg` — delete (unused, not in Images constants)

### 2. Fix mock data fallback on API failure

**Files:**
- `lib/features/courses/presentation/providers/course_detail_provider.dart` (lines 32, 43–90)
- `lib/features/courses/presentation/providers/enrolled_course_provider.dart` (lines 32, 43–90)

**Problem:** When API call fails, `_mockCourse()` returns hardcoded course data. This ships fake data to users.

**Fix:** Replace with proper error UI. Provider should store the error and let the UI show an error state. Remove `_mockCourse()` entirely.

### 3. Extract hardcoded secrets into environment config

**File:** `lib/global/core/config/app_config.dart`

- `baseUrl` (hardcoded IP `http://108.181.195.154:3000/api/v1/`)
- `googleClientId` (hardcoded Google OAuth client ID)

**Fix:** Add `flutter_dotenv` or use `--dart-define` for build flavors (dev/staging/prod).

### 4. Fix or remove stub `PostPage`

**File:** `lib/features/posts/presentation/pages/post_page.dart`

**Problem:** Entire page is `SizedBox.shrink()` with a TODO. Referenced in `MainNavShell` but never routes to it.

**Fix:** Either implement the page or remove the file and its route reference.

---

## 🟡 P1 — Should Fix Before Backend Integration

### 5. Consolidate duplicate pages

**Files:** `course_details_page.dart` vs `enrolled_course_page.dart` (~85% identical)

**Problem:** Both pages have tabs (Overview/Module/Reviews), accordion modules, lesson rows, review lists, instructor cards. Changes must be made in both places.

**Fix:** Extract shared components into reusable widgets. Create a base `CourseContentView` that both pages use with feature flags (isEnrolled, canEdit, etc.).

### 6. Fix cross-feature coupling

**Files:**
- `lib/features/hub/domain/usecases/change_password_usecase.dart` — hub depends on auth
- `lib/features/auth/data/mappers/update_profile_params_mapper.dart` — auth depends on profile
- `lib/features/profile/mentor/` — mentor depends on student entities

**Fix:** Move shared entities to a common `lib/shared/` or `lib/global/domain/` layer. Use dependency injection to invert dependencies.

### 7. Extract mock data from widget layer

**Files with hardcoded data in widgets (not providers):**
- `lib/features/social/presentation/pages/social_page.dart` — entire page is static
- `lib/features/courses/presentation/pages/courses_page.dart` — course cards, instructor names, pricing
- `lib/features/courses/presentation/widgets/instructor_profile_card.dart` — hardcoded "Michael Chen"
- `lib/features/hub/presentation/widgets/mentor_greeting_section.dart` — hardcoded "Liza Rahman"
- `lib/features/hub/presentation/widgets/mentor_metrics_grid.dart` — hardcoded "12" courses
- `lib/features/hub/presentation/pages/payments_and_revenue_page.dart` — hardcoded ৳9640
- `lib/features/hub/presentation/widgets/mentor_balance_banner.dart` — hardcoded ৳9640
- `lib/features/hub/presentation/pages/ads_manager_page.dart` — hardcoded ads list
- `lib/features/hub/presentation/pages/mentor_dashboard_page.dart` — hardcoded metrics
- `lib/features/notifications/presentation/pages/notifications_page.dart` — hardcoded notifications
- `lib/features/profile/student/presentation/widgets/skill_badges_row.dart` — hardcoded skills list

**Fix:** Move data to providers/use cases. Widgets should receive data via constructors or providers, not hardcode it.

### 8. Fix duplicate mock data in providers

**Files:**
- `course_detail_provider.dart` — `_mockCourse()`
- `enrolled_course_provider.dart` — `_mockEnrolledCourse()` (nearly identical)

**Fix:** Remove both mock methods. Handle API failure gracefully with error state rendering.

### 9. Fix model classes defined in UI layer

**File:** `lib/features/courses/presentation/pages/manage_module_page.dart` (lines 9–21)

**Problem:** `Lesson` and `CourseModule` model classes defined inside a widget file instead of `domain/entities/`.

**Fix:** Move to `lib/features/courses/domain/entities/`.

### 10. Fix enum defined in UI layer

**File:** `lib/features/hub/presentation/pages/ads_create_page.dart` (line 7)

**Problem:** `AdsType` enum defined in a page file.

**Fix:** Move to `lib/features/hub/domain/entities/` or relevant domain layer.

---

## 🟢 P2 — Good to Fix

### 11. Replace hardcoded colors with theme tokens

~145 occurrences across ~20 files. Most common problematic colors:
- `0xFFEFEFF0` → should use `cs.outlineVariant` or theme border color
- `0xFFF9F9F9` → should use `cs.surfaceContainerHighest`
- `0xFFF5F5F5` → should use `cs.surfaceContainerHighest`
- `0xFFEF4444`, `0xFFDC2626` → should use `cs.error`
- `0xFF22C55E`, `0xFF10B981` → should use `cs.primary` or theme success color
- `0xFFF59E0B`, `0xFFEAB308` → should use `cs.tertiary` or theme warning color

**Most affected files:**
- `lib/features/hub/presentation/pages/hub_page.dart` (25+)
- `lib/features/courses/presentation/pages/course_details_page.dart` (5+)
- `lib/features/courses/presentation/pages/enrolled_course_page.dart` (5+)
- `lib/features/profile/edit/presentation/profile_editing_page.dart` (10+)
- `lib/features/hub/presentation/pages/payments_and_revenue_page.dart` (10+)
- `lib/features/courses/presentation/pages/courses_page.dart` (6+)

### 12. Fix duplicate constant in Images

**File:** `lib/global/core/constants/images/images.dart` (lines 52–53)

**Problem:** `language` and `languageIcon` both point to `'assets/images/course_icons/language_icon.svg'`.

**Fix:** Remove one of the duplicate constants.

### 13. Add basic test coverage

Currently only 1 test file exists (`student_profile_page_test.dart`). 10+ features have zero tests.

**Priority order for adding tests:**
1. Auth (login, register, token refresh)
2. Profile (student + mentor CRUD)
3. Courses (list, details, enrollment)
4. Services (token_service, auth_http_client)
5. UI smoke tests for each page

### 14. Align package name and app title

**File:** `pubspec.yaml` (line 1: `name: edtech`) vs `main.dart` (line 33: `title: 'Eduverse'`)

**Fix:** Either rename the package to `eduverse` or the app title to `EdTech`. Ensure consistency.

---

## 🔵 P3 — Nice to Have

### 15. Replace deprecated `flutter_lints`

**File:** `pubspec.yaml` (line 32)

**Current:** `flutter_lints: ^6.0.0` (deprecated)

**Fix:** Migrate to the recommended linting package for the current Flutter version.

### 16. Hardcoded user-facing strings → constants

Extract strings like phone hint `"01XXXXXXXXX"`, placeholders, error messages into a `strings.dart` or `.arb` file for future i18n.

### 17. Dark mode pass

Many pages handle dark mode inconsistently. Some use `isDark ? cs.surfaceContainerHighest : Colors.white` but others hardcode `Colors.white` without a dark alternative. Systematic dark mode audit needed.

### 18. Remove `TextColor` constant class

`TextColor` (`lib/global/core/constants/text/text_color.dart`) is used in ~30 files. In a theming system, colors should come from `Theme.of(context).colorScheme` or `Theme.of(context).textTheme`. Migrate these to theme tokens.

---

## Backend Integration Roadmap

### Phase 1: Foundation (P0 items)
1. Delete dead files
2. Remove mock fallback, add proper error states
3. Set up environment-based config (`flutter_dotenv` / `--dart-define`)
4. Fix/remove stub pages

### Phase 2: Architecture (P1 items)
5. Consolidate duplicate pages into shared components
6. Fix cross-feature dependencies (move shared entities to `lib/shared/`)
7. Move hardcoded data out of widgets into providers
8. Fix misplaced models/enums

### Phase 3: Polish (P2 items)
9. Theme color audit — replace hardcoded colors with theme tokens
10. Add tests for critical paths (auth, profile, courses)
11. Fix code hygiene (duplicate constants, package naming)

### Phase 4: Backend Integration
12. Replace mock providers with real API calls
13. Add loading/error/empty states for all data-dependent widgets
14. Wire up pagination for lists (courses, notifications, reviews)
15. Add pull-to-refresh everywhere
16. Set up proper error handling with retry logic
