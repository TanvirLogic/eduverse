# Eduverse - Modern EdTech Mobile Application

Eduverse is a production-grade EdTech platform built with Flutter, featuring a complete authentication ecosystem, user/mentor profiles with avatar upload, and a Clean Architecture foundation backed by a Node.js REST API.

## Architecture: Feature-First Clean Architecture

Feature-first Clean Architecture with three layers per feature, plus a shared global core.

```
lib/
├── features/
│   ├── auth/              # Login, register, password recovery, Google Sign-In
│   ├── splash/            # Auto-login via token refresh
│   └── profile/
│       ├── student/       # Student profile view & edit
│       ├── mentor/        # Mentor profile view
│       ├── edit/          # Shared edit profile form
│       └── avatar/        # Avatar/cover photo upload (presigned S3)
└── global/core/
    ├── config/            # AppConfig (baseUrl, googleClientId, timeout)
    ├── constants/         # Image asset paths
    ├── data/              # BaseRepository, BaseRemoteDataSource mixins
    ├── di/                # ProviderSetup (centralized DI with ProxyProvider)
    ├── error/             # Failure classes (Equatable)
    ├── routes/            # AppRoutes (12 named routes + onGenerateRoute)
    ├── services/          # AppLogger, ToastService, SecureStorage, AppPreferences,
    │                      # AuthHttpClient (401 interceptor), TokenService
    ├── theme/             # AppTheme (light + dark, Urbanist font)
    └── usecase/           # UseCase<Type, Params> interface
```

### Tech Stack

| Technology | Usage |
|------------|-------|
| Flutter / Dart SDK ^3.11.1 | Framework |
| Provider (ChangeNotifier + ProxyProvider) | State Management & DI |
| dartz (Either<Failure, Type>) | Functional error handling |
| http | REST API client |
| flutter_secure_storage | Token persistence |
| shared_preferences | Email caching & preferences |
| google_sign_in | Google OAuth |
| flutter_svg | SVG icon rendering |
| google_fonts (Urbanist w500/w700) | Typography |
| image_picker | Avatar/cover image selection |
| video_player | Inline video playback |
| logger | API request/response logging |
| fluttertoast | Centralized toast notifications |
| equatable | Value equality for entities & failures |

## Features

### Authentication (10 API Endpoints)

Complete auth lifecycle managed by **3 focused providers**:

| Provider | Responsibilities |
|----------|-----------------|
| `AuthProvider` | Login, Register, Logout, Google Sign-In, Token Refresh, role persistence |
| `EmailVerificationProvider` | Verify email OTP, resend code, 30s honest cooldown timer |
| `PasswordResetProvider` | Forgot password, verify reset OTP, reset password, 30s timer |

| Endpoint | Description |
|----------|-------------|
| `POST auth/login` | Authenticate user, returns tokens + role |
| `POST auth/register` | Create account (phone optional, omitted from payload when empty) |
| `POST auth/verify-email` | Activate account with 6-digit OTP, returns tokens |
| `POST auth/resend-email-verification` | Resend OTP with 30s cooldown |
| `POST auth/refresh` | Swap refresh token for new pair |
| `POST auth/logout` | Server-side session invalidation |
| `POST auth/forgot-password` | Request password reset code |
| `POST auth/verify-reset-otp` | Validate password reset OTP |
| `POST auth/reset-password` | Set new password |
| `POST auth/google` | Google Sign-In with role (STUDENT/MENTOR) |

**Key behaviors:**
- **Login auto-fill:** Dual-layer strategy — SharedPreferences cache + route arguments
- **Unverified redirect:** 401 on login → auto-redirect to verification page
- **Smart registration errors:** Email-already-exists → field-level validation with auto-focus + conditional login button
- **Name auto-capitalization:** Real-time formatting with cursor preservation
- **Auto-login:** Splash screen silently refreshes tokens on startup
- **Role-based routing:** STUDENT → `/profile`, MENTOR → `/mentor-profile`
- **AuthHttpClient:** Automatic 401 interception with coalesced concurrent token refresh

### Student Profile

- **Page:** `/profile` — full profile view
- **API:** `GET profile/me`, `PUT profile/update`
- **Displays:** Avatar (tappable for upload), cover photo, username, profession, bio, video/course stats, skill badges (hardcoded), social links, video list with inline playback, completed courses
- **Edit:** `/edit-profile` form with all fields, dynamic social links (swipe-to-delete), bio character counter, calendar DOB picker

### Mentor Profile

- **Page:** `/mentor-profile` — hero banner layout
- **API:** `GET profile/me` (shared endpoint)
- **Displays:** Cover photo with gradient overlay + tappable camera, floating avatar, name/username/role, metrics bar (videos, courses, location), reuses student widgets for skills, social links, videos, courses
- **No update API** — mentor profile is read-only

### Avatar & Cover Upload

4-step upload flow via presigned S3 URLs:
1. Pick image (512×512 avatar / 1200×400 cover) via `image_picker`
2. Get presigned upload URL from `POST profile/avatar/upload-url`
3. Upload file directly to S3 via `PUT`
4. Confirm upload via `PUT profile/avatar/confirm`

### Splash Screen

- Shows app icon for 3 seconds
- Calls `AuthProvider.tryRefreshToken()` for auto-login
- Routes based on persisted role: MENTOR → `/mentor-profile`, STUDENT → `/profile`, no session → `/login`

## Routes

| Route | Page | Arguments |
|-------|------|-----------|
| `/` | SplashPage | — |
| `/login` | LoginPage | — |
| `/register` | RegisterPage | — |
| `/forgot-password` | ForgotPasswordPage | — |
| `/verification` | VerificationPage | `{email}` |
| `/reset-verification` | ResetVerificationPage | — |
| `/reset-password` | SetNewPasswordPage | — |
| `/password-success` | PasswordSuccessPage | `{title, subtitle, buttonText, email}` |
| `/profile` | StudentProfilePage | — |
| `/mentor-profile` | MentorProfilePage | — |
| `/edit-profile` | EditProfilePage | — |

## Dependency Injection (14 Use Cases, 8 UI Providers)

Layered `ProxyProvider` chain in `ProviderSetup`:

```
http.Client
  → AuthHttpClient (401 interceptor)
  → AuthRemoteDataSource, StudentRemoteDataSource, MentorRemoteDataSource, AvatarRemoteDataSource
  → AuthRepository, StudentRepository, MentorRepository, AvatarRepository
  → 14 Use Cases
  → 8 UI Providers (AuthProvider, EmailVerificationProvider, PasswordResetProvider,
       StudentProfileProvider, MentorProfileProvider, EditProfileProvider,
       AvatarUploadProvider, CoverUploadProvider)
```

## API Configuration

- **Base URL:** `http://108.181.195.154:3000/api/v1/` (`AppConfig.baseUrl`)
- **Timeout:** 30 seconds (`AppConfig.requestTimeout`)
- **Response format:** Standardized JSON envelope — `{success, statusCode, message, data, errors}`

## Getting Started

1. `flutter pub get`
2. `flutter run`

## Testing

- Widget tests for `StudentProfilePage` (loading, error, data states)
- Test fixtures in `test/fixtures/profile_fixtures.dart`

## Documentation

- `AI_CODING_GUIDE.md` — Architecture patterns & conventions for feature implementation
- `ARCHITECTURE_LOG.md` — Technical evolution, decisions, and roadmap
- `project.md` — Quick reference for project structure
