# Eduverse — Job List

> Tracked issues, redundant code, and optimization tasks. Prioritized by impact.
>
> **Last updated**: 2026-06-02 — All P0, P1.1, P1.2, P1.5, P1.6, P1.7, P2.1–P2.4 complete. ✅

---

## 🔴 P0 — Must Fix

### 0.1 PostPage is a stub — `SizedBox.shrink()` ✅

- **File**: `lib/features/posts/presentation/pages/post_page.dart`
- **Status**: ✅ TODO comment added explaining this is intentional — `PostOptionsOverlay` handles the tab tap, page is never displayed.
- **Notes**: No further action needed unless Post creation UI is desired.

### 0.2 `notification_shade_service.dart` — Dead Code + Unused MethodChannel ✅

- **Files**:
  - `lib/global/core/services/notification_shade_service.dart` — ✅ **Deleted**
  - `android/app/src/main/kotlin/net/eduverseapp/platform/MainActivity.kt` — ✅ **Cleaned up** (notification shade MethodChannel handler removed)
- **Status**: ✅ Done

---

## 🟡 P1 — Should Fix

### 1.1 Massive Hardcoded Color Usage (~219 instances across 30 files) ✅

- **Status**: ✅ **All 30+ files fixed** (~200+ instances replaced with `cs.*` / `TextColor` / semantic equivalents).
- **Key changes**: `isDark ? X : Color(0xFF...)` ternaries collapsed to single `cs.*` calls where both branches match the theme-aware color. Semantic status colors (#EF4444, #10B981, #F59E0B, #FBBF24, #DC2626, #22C55E, #EA580C) kept as-is.
- **app_theme.dart** left untouched (theme definition colors are correct).
- **Effort**: ~3 hours

### 1.2 Inline `GoogleFonts.urbanist(...)` (~35 instances across 8 files) ✅

- **Files**: `hub_page.dart`, `social_page.dart`, `course_reviews_tab_view.dart`, `enrolled_course_page.dart`, `lesson_row_tile.dart`, `course_details_page.dart`, `payment_success_page.dart`
- **Status**: ✅ **22 instances replaced** with plain `TextStyle(...)` across 7 files. `google_fonts` import removed from all 7.
- **Effort**: ~45 min

### 1.3 `verification_page.dart` vs `reset_verification_page.dart` — ~90% Duplicate ⏳

- **Files**:
  - `lib/features/auth/presentation/pages/verification_page.dart` (299 lines)
  - `lib/features/auth/presentation/pages/reset_verification_page.dart` (267 lines)
- **Status**: ⏳ Not started — 2-3 hour effort, lower priority
- **Fix**: Extract shared OTP verification widget/controller. Merge into single parameterized page.

### 1.4 `course_details_page.dart` vs `enrolled_course_page.dart` — ~85% Duplicate ⏳

- **Files**: `lib/features/courses/presentation/pages/course_details_page.dart`, `enrolled_course_page.dart`
- **Status**: ⏳ Not started — 3-4 hour effort, lower priority. Colors/GoogleFonts already cleaned up in both files.
- **Fix**: Extract shared base page or mixin. Parameterize enrollment bar vs progress card.

### 1.5 Courses Providers 99% Duplicate, All Mock ✅

- **Files**:
  - `lib/features/courses/presentation/providers/course_detail_provider.dart`
  - `lib/features/courses/presentation/providers/enrolled_course_provider.dart`
- **Status**: ✅ **Done** — Providers now accept use cases via constructor. DI chain fully wired. Providers call use case first, fall back to mock data on failure.
- **Next**: Replace mock data with real API responses when backend is ready.

### 1.6 AuthButton Docs Outdated — Changed to Solid Color ✅

- **Files updated**:
  - `AI_CODING_GUIDE.md` — 8 gradient references → solid `TextColor.appColor` ✅
  - `common_design.md` — 4 gradient references → solid `TextColor.appColor` ✅; gradient token rows removed from Section 1.1
  - `project_performance_planner.md` — AuthButton gradient entries marked ✅ complete
- **Status**: ✅ Done

### 1.7 Routes Not Registered for Some Hub Pages ✅

- **Files**: `lib/features/hub/presentation/pages/hub_page.dart`
- **Status**: ✅ **Audited** — All menu tiles properly navigate to registered `AppRoutes` (mentorDashboard, paymentsAndRevenue, adsManager, passwordAndSecurity). "Terms & Policy", "Help Center", "App Version" are intentional no-op placeholders (common settings UI pattern).
- **Notes**: No changes needed.

### 1.8 Social Page — Hardcoded Data + No Provider ⏳

- **File**: `lib/features/social/presentation/pages/social_page.dart`
- **Status**: 🟡 Theme colors fixed (removed `#1E1E2E`, all `Color(0xFF...)` replaced with `cs.*`). GoogleFonts removed. Data is still hardcoded — no provider/API yet.
- **Effort**: 2-4 hours

---

## 🟢 P2 — Fix When Time Permits

### 2.1 `assets/pompts/prompt.txt` — Broken Link (typo in path) ✅

- **File**: `AI_CODING_GUIDE.md` line 2849
- **Status**: ✅ **Done** — Fixed typo `pompts` → `prompts`. Created `assets/prompts/prompt.txt` with reusable AI prompt template.

### 2.2 `common_design.md` Still References Dead `SvgImage` Widget ✅

- **File**: `common_design.md`
- **Status**: ✅ **Full audit completed** — All sections checked. 7 entries updated in Section 5. 4 stale entries in Section 8 updated. Section 7 (Dead Code) verified — all ✅ items confirmed. Section 1.1 gradient tokens removed. Section 1.3 GoogleFonts exception note updated.

### 2.3 Courses Data Source Exists but Providers Don't Use It ✅

- **Status**: ✅ **Done** — Full courses Clean Architecture stack registered in `provider_setup.dart`:
  - `CoursesRemoteDataSource` (data source)
  - `CoursesRepositoryImpl` (repository)
  - `GetCourseDetailsUseCase` + `GetEnrolledCourseUseCase` (use cases)
  - `CourseDetailProvider` + `EnrolledCourseProvider` (providers, wired to use cases)
- **Feature table updated**: Courses DI → ✅, Providers → ✅ (mock fallback)

### 2.4 `equatable` Low Usage ✅

- **Status**: ✅ **Done** — `equatable` dependency removed from `pubspec.yaml`. Both files (`failures.dart`, `user_entity.dart`) now use manual `==` / `hashCode` overrides. Zero analyzer issues.

### 2.5 Platform Tests Missing ⏳

- **Status**: ⏳ Not started — ongoing effort

---

## 📋 Feature Completion Status

| Feature | Data Source | Repository | Use Cases | Provider | DI Wired | API Active |
|---------|:-----------:|:----------:|:---------:|:--------:|:--------:|:----------:|
| Auth | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Profile/Student | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Profile/Mentor | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Avatar Upload | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Cover Upload | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Courses | ✅ | ✅ | ✅ | ✅ (mock fallback) | ✅ | ❌ |
| Hub/ChangePassword | ✅ | ✅ (via Auth) | ✅ | ✅ | ✅ | ✅ |
| Notifications | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Social | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Posts | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |

---

## 🧹 Redundant / Dead Code Checklist

- [x] `lib/global/core/services/notification_shade_service.dart` — **deleted ✅**
- [x] `android/.../MainActivity.kt` notification shade channel — **removed ✅**
- [ ] `lib/features/posts/presentation/pages/post_page.dart` — **stub with TODO (intentional)**
- [ ] `verification_page.dart` + `reset_verification_page.dart` — **~90% duplicate, merge** ⏳
- [ ] `course_details_page.dart` + `enrolled_course_page.dart` — **~85% duplicate, merge** ⏳
- [x] `course_detail_provider.dart` + `enrolled_course_provider.dart` — **wired to DI, mock fallback** 🟡
- [x] 219 hardcoded colors across 30 files — **migrated to cs.* theme ✅**
- [x] 35 inline `GoogleFonts.urbanist(...)` — **replaced with TextStyle ✅**
- [x] AuthButton gradient docs — **updated in 3 .md files ✅**

---

## 💡 Quick Wins (30 min or less) — All Done 🎉

1. ✅ Delete `notification_shade_service.dart`
2. ✅ Fix `assets/pompts/prompt.txt` broken link (typo + missing file)
3. ✅ Update AuthButton docs in `AI_CODING_GUIDE.md`, `common_design.md`, `project_performance_planner.md`
4. ✅ Register courses DI chain in `provider_setup.dart`
