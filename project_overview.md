# Eduverse — Project Overview

> A Flutter EdTech app (package: `edtech`) connecting students with mentors. Read this first, then [`AI_CODING_GUIDE.md`](AI_CODING_GUIDE.md) for patterns, [`API_IMPLEMENTATION_GUIDE.md`](API_IMPLEMENTATION_GUIDE.md) for endpoint recipes, [`common_design.md`](common_design.md) for UI rules, [`project_performance_planner.md`](project_performance_planner.md) for optimizations.

---

## 1. Quick Facts

| Aspect | Value |
|--------|-------|
| **State Management** | Provider (`ChangeNotifier` + `ProxyProvider` via `MultiProvider`) |
| **Architecture** | Feature-First Clean Architecture (`data/` / `domain/` / `presentation/` per feature) |
| **Routing** | Named routes via `AppRoutes.onGenerateRoute` (Dart switch, ~25 routes) |
| **HTTP Client** | `http` package + `AuthHttpClient` (custom wrapper: auto Bearer token, 401 intercept, refresh/retry) |
| **Error Handling** | `dartz` `Either<Failure, T>` + `BaseRepository.safeCall<T>()` mixin |
| **API Base URL** | `http://108.181.195.154:3000/api/v1/` (dev HTTP enabled in manifest) |
| **Fonts** | `google_fonts` — Urbanist (w500 body, w700 headings) |
| **Theme** | Material 3, `useMaterial3: true`, primary `#134BBF`, dark mode persisted to `SharedPreferences` |
| **DI** | Centralized in `lib/global/core/di/provider_setup.dart` (4 tiers: external → data sources → repos → UI) |
| **Min SDK** | Dart `^3.11.1`, Flutter stable |

---

## 2. Feature Modules & Status

| Feature | Status | Key Pages | Backend Connected? |
|---------|--------|-----------|-------------------|
| **Auth** | ✅ Complete | Login, Register, ForgotPassword, Verification, ResetVerification, SetNewPassword, PasswordSuccess | ✅ Yes (10 endpoints) |
| **Profile (Student)** | ✅ Complete | StudentProfilePage, EditProfilePage | ✅ Yes (profile/me, profile/update) |
| **Profile (Mentor)** | ✅ Complete | MentorProfilePage | ✅ Yes (profile/me, same endpoint) |
| **Avatar/Cover Upload** | ✅ Complete | FullScreenImageViewer, CustomCropScreen, CoverRepositionScreen | ✅ Yes (S3 presigned URL flow) |
| **Splash** | ✅ Complete | SplashPage (auto-login via token refresh) | ✅ Yes |
| **Hub/Settings** | ⚠️ Partial | HubPage, MentorDashboard, PasswordAndSecurity, PaymentsAndRevenue, AdsManager, AdsCreate | ⚡ Password only; rest are UI shells |
| **Courses** | ⚠️ Partial | CoursesPage, CourseDetails, EnrolledCourse, UploadCourse, UploadVideo, ManageModule, PaymentSuccess | ❌ No (providers use mock data) |
| **Notifications** | ⚠️ Partial | NotificationsPage | ❌ No (hardcoded dummy data) |
| **Social** | ⚠️ Minimal | SocialPage | ❌ No (12 hardcoded user cards) |
| **Posts** | ❌ Stub | PostPage (returns `SizedBox.shrink()`) | ❌ Not implemented |

---

## 3. Architecture Layers

```
Presentation (pages/ + providers/ + widgets/)
    ↕  ChangeNotifier + Consumer<T>
Domain (entities/ + repositories/ + usecases/)
    ↕  Either<Failure, T> via UseCase<Type, Params>
Data (models/ + datasources/ + repositories/)
    ↕  BaseRemoteDataSource (post/get/put helpers) + BaseRepository (safeCall mixin)
```

### Key Shared Files

| File | Role |
|------|------|
| `lib/global/core/data/base_remote_data_source.dart` | HTTP helpers: `get()`, `post()`, `put()`, `extractData()` (parses `{success, data, message}` envelope) |
| `lib/global/core/data/base_repository.dart` | `BaseRepository` mixin with `safeCall<T>()` (try/catch → `Either`) |
| `lib/global/core/services/auth_http_client.dart` | Custom `http.Client`: Bearer token injection, 401 refresh/retry, whitelist for public auth endpoints |
| `lib/global/core/services/toast_service.dart` | Global SnackBar system via `scaffoldMessengerKey` |
| `lib/global/core/services/token_service.dart` | Token + role persistence via `flutter_secure_storage` |
| `lib/global/core/di/provider_setup.dart` | All DI registrations in 4 tiers |
| `lib/global/core/routes/app_routes.dart` | Named route constants + `onGenerateRoute` |

---

## 4. DI Registration Order (Critical)

```dart
_externalDependencies:
  1. Provider<http.Client>(raw)
  2. Provider<TokenService>
  3. ProxyProvider → AuthHttpClient (wraps raw client)
  4. Provider<GoogleSignInService>

_dataSources:
  [FIRST] ProxyProvider<AuthHttpClient, http.Client>(override: AuthHttpClient → http.Client)
  1. ProxyProvider → AuthRemoteDataSourceImpl (gets AuthHttpClient)
  2. ProxyProvider → StudentRemoteDataSource
  3. ProxyProvider → MentorRemoteDataSource
  4. ProxyProvider → AvatarRemoteDataSource

_repositories: (simple ProxyProvider wrappers)
_useCases: (simple ProxyProvider wrappers)
_uiProviders: (ChangeNotifierProvider<ThemeProvider> first, then feature providers)
```

**Key**: `http.Client` is overridden to `AuthHttpClient` BEFORE all data sources are registered. `AuthHttpClient._noAuthPaths` whitelist ensures login/register/etc. still bypass token injection.

---

## 5. Auth Endpoints

| Endpoint | Method | Public? | Notes |
|----------|--------|---------|-------|
| `auth/login` | POST | ✅ Yes | Returns `{user, accessToken, refreshToken}` |
| `auth/register` | POST | ✅ Yes | No tokens returned |
| `auth/verify-email` | POST | ✅ Yes | After OTP → returns tokens |
| `auth/resend-email-verification` | POST | ✅ Yes | 30s cooldown |
| `auth/forgot-password` | POST | ✅ Yes | Sends OTP |
| `auth/verify-reset-otp` | POST | ✅ Yes | Validates OTP |
| `auth/reset-password` | POST | ✅ Yes | Body: `{email, code, newPassword}` |
| `auth/google` | POST | ✅ Yes | Body: `{idToken, role}` |
| `auth/refresh` | POST | ✅ Yes | Body: `{refreshToken}` → new token pair |
| `auth/logout` | POST | ❌ No | Bearer + refreshToken in body |
| `auth/change-password` | POST | ❌ No | Body: `{currentPassword, newPassword}` |

---

## 6. Profile API Shape

```
GET profile/me
Response envelope: { success, data: { profile: {...}, social_platforms: [...], videos: [...], courses: [...] } }

PUT profile/update
Body: { name?, username?, profession?, dob?, bio?, country?, phone?, gender?("1"/"0"), socialLinks?: [{platform, url}] }
```

**Gender inconsistency**: `profile/update` expects `String` (`"1"`/`"0"`), `auth/register` expects `int` (`1`/`0`).

---

## 7. Image Upload Flow (Avatar / Cover)

```
Pick Image (4096px cap, OOM-safe) → Custom Crop Screen (dart:ui only, no native ImageCropper)
  → POST profile/{avatar,cover}/upload-url {filename, contentType}
    → returns {uploadUrl, fileUrl}
      → PUT {uploadUrl} (chunked HTTP 64KB, progress tracked)
        → PUT profile/{avatar,cover}/confirm {fileUrl}
```

---

## 8. Key Design Decisions

1. **No AppBar on sub-pages**: Auth pages, hub sub-pages use `SafeArea` + `AppBackButton` inside body
2. **No shadows**: Cards use `Border` instead of `BoxShadow`
3. **No `fluttertoast`**: All messages use `ToastService` (SnackBar via global key)
4. **No `NetworkImage`**: All network images use `CachedNetworkImage` / `CachedNetworkImageProvider`
5. **No `extends UseCase`**: Use `implements UseCase<Type, Params>`
6. **No `dart:mirrors`**: Routing uses plain Dart switch statements
7. **No native `ImageCropper`**: Manual `dart:ui` crop only (native crashes on Android 16)
8. **CS shorthand**: `final cs = Theme.of(context).colorScheme` in every page
9. **No inline `GoogleFonts.urbanist(...)`**: Use plain `TextStyle` (inherits from theme)
10. **`ExtractData()` is mandatory**: Every data source method must parse response through `extractData()` to catch `success: false` API responses

---

## 9. What's Next (Integration Priorities)

1. **Courses**: Wire `CourseDetailProvider` and `EnrolledCourseProvider` to real API (use cases already exist)
2. **Courses**: Implement course searching, filtering, enrollment
3. **Notifications**: Replace dummy data with Provider + API, add unread badge on bell icon
4. **Social**: Build post feed with API integration
5. **Posts**: Implement post creation flow
6. **Hub**: Wire mentor dashboard stats, payments/revenue, ads manager
7. **Push notifications**: Add FCM for background push

---

## 10. Quick Links

| Resource | Path |
|----------|------|
| Coding patterns | [`AI_CODING_GUIDE.md`](AI_CODING_GUIDE.md) |
| API recipes | [`API_IMPLEMENTATION_GUIDE.md`](API_IMPLEMENTATION_GUIDE.md) |
| UI design system | [`common_design.md`](common_design.md) |
| Performance plan | [`project_performance_planner.md`](project_performance_planner.md) |
| DI registry | `lib/global/core/di/provider_setup.dart` |
| Routes | `lib/global/core/routes/app_routes.dart` |
| Theme | `lib/global/core/theme/app_theme.dart` |
| HTTP client | `lib/global/core/services/auth_http_client.dart` |
| Base DS | `lib/global/core/data/base_remote_data_source.dart` |
| Base repo | `lib/global/core/data/base_repository.dart` |
| Config | `lib/global/core/config/app_config.dart` |
| Failures | `lib/global/core/error/failures.dart` |
| UseCase base | `lib/global/core/usecase/usecase.dart` |
| Notifications | `lib/global/core/services/notification_service.dart` |
| Auth endpoint consts | `lib/features/auth/data/datasources/auth_endpoints.dart` |
| Auth example DS | `lib/features/auth/data/datasources/auth_remote_data_source.dart` |
| Profile example DS | `lib/features/profile/student/data/datasources/student_remote_data_source.dart` |
| Avatar upload example | `lib/features/profile/avatar/presentation/providers/avatar_upload_provider.dart` |
| Login page (Consumer pattern) | `lib/features/auth/presentation/pages/login_page.dart` |
| Hub page (dual-provider watch) | `lib/features/hub/presentation/pages/hub_page.dart` |
