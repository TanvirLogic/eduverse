# AI Coding Guide — Eduverse (edtech) Project

> **Purpose**: Give this file to any AI (including me) before asking them to add a feature or implement an API. It explains the project's architecture, patterns, and conventions so the AI can code correctly from the start.

---

## 1. Project Overview

Eduverse is a Flutter EdTech app (package name: `edtech`) using **Feature-First Clean Architecture** with **Provider** for state management.

### Tech Stack. Dart SDK `^3.11.1`.

| Layer | Technology |
|-------|-----------|
| Framework | Flutter / Dart |
| Architecture | Feature-First Clean Architecture |
| State Management | Provider (`ChangeNotifierProvider` + `ProxyProvider`) |
| Functional Errors | `dartz` (`Either<Failure, Type>`) |
| Networking | `http` package |
| Secure Storage | `flutter_secure_storage` |
| Persistent Storage | `shared_preferences` |
| Logging | `logger` (PrettyPrinter) |
| Toasts | `fluttertoast` via `ToastService` |
| Fonts | `google_fonts` (Urbanist, w500 body / w700 title) |
| Auth | `google_sign_in` |
| SVG Rendering | `flutter_svg` |
| Video Playback | `video_player` |

### 5 Focused Providers (Refactored from Monolith)

| Provider | File | Responsibilities |
|----------|------|-----------------|
| `AuthProvider` | [`auth_provider.dart`](lib/features/auth/presentation/providers/auth_provider.dart) | Login, register, logout, Google sign-in, token refresh, password visibility |
| `EmailVerificationProvider` | [`email_verification_provider.dart`](lib/features/auth/presentation/providers/email_verification_provider.dart) | Verify email, resend code, 30s cooldown timer |
| `PasswordResetProvider` | [`password_reset_provider.dart`](lib/features/auth/presentation/providers/password_reset_provider.dart) | Forgot password, verify reset OTP, reset password, 30s timer |
| `StudentProfileProvider` | [`student_profile_provider.dart`](lib/features/profile/student/presentation/providers/student_profile_provider.dart) | Fetch student profile from `profile/me` endpoint |
| `EditProfileProvider` | [`edit_profile_provider.dart`](lib/features/profile/student/presentation/providers/edit_profile_provider.dart) | Update profile fields (name, username, bio, social links, etc.) via `profile/update` endpoint (PUT) |

---

## 2. Directory Structure

```
lib/
├── features/                         # Feature-based modules
│   ├── auth/                         # Login, Register, Password Recovery
│   │   ├── data/
│   │   │   ├── datasources/          # AuthRemoteDataSource + AuthEndpoints
│   │   │   ├── mappers/              # registerParamsToJson(), updateProfileParamsToJson()
│   │   │   ├── models/               # UserModel (fromJson → UserEntity)
│   │   │   ├── repositories/         # AuthRepositoryImpl
│   │   │   └── services/             # GoogleSignInService (wraps google_sign_in SDK)
│   │   ├── domain/
│   │   │   ├── entities/             # UserEntity (Equatable)
│   │   │   ├── repositories/         # AuthRepository (abstract)
│   │   │   └── usecases/             # 11 use cases (Login, Register, GoogleSignIn, etc.)
│   │   └── presentation/
│   │       ├── pages/                # login, register, verification, etc.
│   │       ├── providers/            # AuthProvider, EmailVerificationProvider, PasswordResetProvider
│   │       └── widgets/              # CustomTextField, AuthButton
│   ├── home/                         # Home screen
│   ├── splash/                       # Splash page (auto-login via token refresh)
│   ├── profile/
│   │   ├── student/                  # Student profile feature
│   │   │   ├── data/
│   │   │   │   ├── datasources/      # StudentRemoteDataSource (profile/me, profile/update)
│   │   │   │   ├── models/           # UserProfileModel (parses nested API data.profile)
│   │   │   │   └── repositories/     # StudentRepositoryImpl, MockStudentRepositoryImpl
│   │   │   ├── domain/
│   │   │   │   ├── entities/         # UserProfileEntity, ProfileVideo, ProfileCourse
│   │   │   │   ├── repositories/     # StudentRepository (abstract)
│   │   │   │   └── usecases/         # GetProfileUseCase, UpdateProfileUseCase
│   │   │   └── presentation/
│   │   │       ├── pages/            # profile_page.dart (StudentProfilePage)
│   │   │       ├── providers/        # StudentProfileProvider, EditProfileProvider
│   │   │   └── widgets/          # ProfileHeaderCard, SkillBadgesRow, SocialLinksRow,
│   │   │                             # VideosHorizontalListView, CompletedCoursesVerticalListView,
│   │   │                             # SectionHeader, ProfileAppBar
│   │   ├── edit/                     # Profile editing feature (uses student domain)
│   │   │   └── presentation/
│   │   │       └── pages/            # profile_editing_page.dart (EditProfilePage)
│   │   │   └── widgets/              # social_link_form_blocK_ui.dart (SocialLinksFormBlockUi)
│   │   └── mentor/                   # Mentor profile feature
│   │       └── presentation/
│   │           └── pages/            # mentor_profile_page.dart (MentorProfilePage)
└── global/
    └── core/
        ├── config/                   # AppConfig (baseUrl, googleClientId, requestTimeout)
        ├── constants/ images/        # Image asset paths
        ├── data/                     # Shared base classes
        │   ├── base_remote_data_source.dart  # BaseRemoteDataSource with post()/get()/put()/extractData()
        │   └── base_repository.dart          # BaseRepository mixin with safeCall<T>()
        ├── di/                       # ProviderSetup (centralized DI)
        ├── error/                    # Failure (Equatable), ServerFailure, ValidationFailure, CacheFailure
        ├── routes/                   # AppRoutes (named routes + onGenerateRoute)
        ├── services/                 # AppLogger, ToastService, SecureStorage, AppPreferences, TokenService
        ├── theme/                    # AppTheme (light + dark, Urbanist font)
        └── usecase/                  # UseCase<Type, Params> abstract + NoParams
```

---

## 3. Data Flow (How a Request Travels)

```
UI (Page)                 e.g. LoginPage
  ↓  calls method on
Provider (ChangeNotifier) e.g. AuthProvider.login(email, password)
  ↓  calls
UseCase (validates input) e.g. LoginUseCase.call(LoginParams)
  ↓  calls
Repository Interface     e.g. AuthRepository.login(email, password)
  ↓  implemented by
Repository Implementation e.g. AuthRepositoryImpl (with BaseRepository mixin → safeCall<T>())
  ↓  calls
Remote Data Source        e.g. AuthRemoteDataSourceImpl (extends BaseRemoteDataSource → post())
  ↓  uses
http.Client
  ↓
API → JSON Response
  ↓  returns
Either<Failure, Model>    Data Source returns typed model
  ↓  returned to
Either<Failure, Entity>   Repository returns domain entity
  ↓  back to
Provider → notifyListeners() → UI rebuilds
```

---

## 4. Coding Patterns & Conventions

### 4.1 Creating a New Feature

1. Create folder structure: `lib/features/[feature]/data/`, `domain/`, `presentation/`
2. **Domain first**:
   - Entity (plain Dart class, extend `Equatable` if needed)
   - Repository interface (abstract class, methods return `Either<Failure, ...>`)
   - Use Cases (one per operation, `implements UseCase<Type, Params>`)
3. **Data second**:
   - **Model** (extends Entity if serialization needed, adds `fromJson`/`toJson`)
   - **Mapper** (if use case receives typed Params, create a mapper to convert Params → JSON for API)
   - **Service** (wrap SDK/platform dependencies — e.g. `GoogleSignInService`, `TokenService` — so presentation never imports them directly)
   - **Remote Data Source** (extends [`BaseRemoteDataSource`](lib/global/core/data/base_remote_data_source.dart) → use `post()`/`get()`/`put()` helpers)
   - **Repository Implementation** (implements interface, uses [`BaseRepository`](lib/global/core/data/base_repository.dart) mixin → `safeCall<T>()`)
4. **Presentation last**:
   - Provider (extends `ChangeNotifier`, injects UseCases + any services via constructor)
   - Pages (UI)
   - Widgets (reusable components)
5. **Register DI** in [`provider_setup.dart`](lib/global/core/di/provider_setup.dart):
   - External dependencies → `Provider<T>` (e.g. `http.Client`, `TokenService`, `GoogleSignInService`)
   - Data Sources → `ProxyProvider` (or `ProxyProvider2` for multi-dependency)
   - Repositories → `ProxyProvider`
   - Use Cases → `ProxyProvider`
   - UI Providers → `ChangeNotifierProvider` with `Provider.of<>()` inside `create:`

### 4.2 Use Case Pattern — `implements` (NOT `extends`)

Every use case **implements** `UseCase<ReturnType, ParamsType>` (the actual base class uses `implements`, not `extends`). Validate inputs before calling the repository.

```dart
// ── Actual pattern from LoginUseCase ──
class LoginParams {
  final String email;
  final String password;
  LoginParams({required this.email, required this.password});
}

class LoginUseCase implements UseCase<UserEntity, LoginParams> {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    // Input validation — return Left(ValidationFailure) for bad input
    if (params.email.isEmpty) {
      return Left(ValidationFailure('Email is required'));
    }
    if (params.password.isEmpty) {
      return Left(ValidationFailure('Password is required'));
    }
    if (params.password.length < 6) {
      return Left(ValidationFailure('Password must be at least 6 characters'));
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(params.email)) {
      return Left(ValidationFailure('Invalid email format'));
    }
    // Delegate to repository (returns Either<Failure, Entity> already)
    return await repository.login(params.email, params.password);
  }
}
```

### 4.3 Shared Base Classes

All remote data sources extend [`BaseRemoteDataSource`](lib/global/core/data/base_remote_data_source.dart) which provides public `post()`, `get()`, `put()`, and `extractData()` methods. This avoids duplicating HTTP logic across features.

#### BaseRemoteDataSource (public helpers)

```dart
class BaseRemoteDataSource {
  final http.Client client;
  BaseRemoteDataSource({required this.client});

  Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
  };

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? extraHeaders,
  }) async { ... }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? extraHeaders,
  }) async { ... }

  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? extraHeaders,
  }) async { ... }

  Map<String, dynamic> extractData(Map<String, dynamic> responseBody) {
    if (responseBody['success'] == true) {
      return responseBody['data'] as Map<String, dynamic>? ?? {};
    }
    final message = responseBody['message']?.toString() ?? 'Request failed';
    if (responseBody['errors'] != null) {
    final errors = responseBody['errors'] as Map<String, dynamic>;
    for (final value in errors.values) {
      if (value is List && value.isNotEmpty) {
        throw ServerFailure(value.first.toString());
      }
    }
  }
  throw ServerFailure(message);
}
```

#### Bearer Token via TokenService (Profile Data Source)

The [`StudentRemoteDataSource`](lib/features/profile/student/data/datasources/student_remote_data_source.dart) extends `BaseRemoteDataSource` and injects [`TokenService`](lib/global/core/services/token_service.dart) for Bearer token auth. Unlike the auth data source (which doesn't need tokens for login/register), the profile data source passes the access token via `extraHeaders`.

```dart
class StudentRemoteDataSource extends BaseRemoteDataSource {
  final TokenService tokenService;
  StudentRemoteDataSource({
    required http.Client client,
    required this.tokenService,
  }) : super(client: client);

  Future<UserProfileModel> getProfile() async {
    final token = await tokenService.getAccessToken();
    final body = await get(
      '${AppConfig.baseUrl}profile/me',
      extraHeaders: {
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return UserProfileModel.fromJson(extractData(body));
  }

  Future<UserProfileModel> updateProfile(Map<String, dynamic> data) async {
    final token = await tokenService.getAccessToken();
    final body = await put(
      '${AppConfig.baseUrl}profile/update',
      body: data,
      extraHeaders: {
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return UserProfileModel.fromJson(extractData(body));
  }
}
```

The `extractData()` method from `BaseRemoteDataSource` parses the response envelope:
- Checks `response['success'] == true && response['data'] != null`
- Returns `response['data']` — the raw nested JSON
- The model's `fromJson` then extracts `data.profile` sub-object, `data.social_platforms`, `data.videos`, `data.courses`

### 4.4 Abstract Data Source Interface

The data source interface (`AuthRemoteDataSource`) declares all method signatures. The implementation (`AuthRemoteDataSourceImpl`) implements them.

```dart
abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(Map<String, dynamic> userData);   // raw JSON from mapper
  Future<UserModel> verifyEmail(String email, String code);
  Future<String> resendEmailVerification(String email);
  Future<Map<String, String>> refreshToken(String refreshToken);
  Future<void> logout(String refreshToken);
  Future<void> forgotPassword(String email);
  Future<void> verifyResetOtp(String email, String code);
  Future<void> resetPassword(String email, String code, String newPassword);
  Future<UserModel> signInWithGoogle(String idToken, String role);
}
```

### 4.5 Repository — `BaseRepository` mixin with `safeCall<T>()`

All repository implementations use the [`BaseRepository`](lib/global/core/data/base_repository.dart) mixin which provides a public `safeCall<T>()` method. **Crucially, this is a public method (not `_safeCall`) because Dart's `_` prefix makes methods file-scoped, not class-private** — a mixin's private methods cannot be used by classes in other files that apply the mixin.

```dart
mixin BaseRepository {
  Future<Either<Failure, T>> safeCall<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } on Failure catch (e) {          // ← catches typed failures first
      return Left(e);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
```

Every repository method is a one-liner:
```dart
class AuthRepositoryImpl with BaseRepository implements AuthRepository {
  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) =>
      safeCall(() => remoteDataSource.login(email, password));
}
```

### 4.6 Model Pattern — Extending Entity

Models extend the domain entity and add `fromJson`/`toJson` serialization. [`UserModel`](lib/features/auth/data/models/user_model.dart) handles two API response formats (login vs register):

```dart
class UserModel extends UserEntity {
  const UserModel({
    required String id,
    required String email,
    required String firstName,
    required String lastName,
    String? token,
    String? refreshToken,
    String? phone,
    String? avatarUrl,
    String? city,
    int? role,
    bool? emailVerified,
    bool? phoneVerified,
  }) : super(/* ... */);

  factory UserModel.fromJson(
    Map<String, dynamic> json, {
    String? token,
    String? refreshToken,
  }) {
    // id: login uses `id` (int), register uses `_id` (string)
    final rawId = json['_id'] ?? json['id']?.toString() ?? '';
    return UserModel(
      id: rawId.toString(),
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      // role: login returns String ("STUDENT"), register may return int
      role: json['role'] is int ? json['role'] : null,
      emailVerified: json['email_verified'],
      phoneVerified: json['phone_verified'],
      // ...
    );
  }
}
```

**Note**: `UserModel` does NOT have a `toEntity()` method because models already extend entities — they ARE entities.

### 4.7 Provider Pattern

```dart
class MyFeatureProvider extends ChangeNotifier {
  final SomeUseCase someUseCase;
  MyFeatureProvider({required this.someUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> doSomething(SomeParams params) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await someUseCase(params);
    result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
        notifyListeners();
      },
      (data) {
        _isLoading = false;
        ToastService.showSuccess('Operation successful');
        notifyListeners();
      },
    );
  }
}
```

**Important**: All toasts (success/error) are handled by providers, NOT by pages. Pages only handle navigation after provider method completes.

### 4.8 DI Registration Pattern

In [`provider_setup.dart`](lib/global/core/di/provider_setup.dart), dependencies are registered in 4 tiers:

**Tier 1 — External Dependencies** (`Provider<T>`): No dependencies on other providers.
```dart
Provider<http.Client>(create: (_) => http.Client()),
Provider<TokenService>(create: (_) => TokenService()),
Provider<GoogleSignInService>(create: (_) => GoogleSignInService()),
```

**Tier 2 — Data Sources** (`ProxyProvider` or `ProxyProvider2`): Depend on external deps.
```dart
ProxyProvider<http.Client, AuthRemoteDataSource>(
  update: (_, client, __) => AuthRemoteDataSourceImpl(client: client),
),
ProxyProvider2<http.Client, TokenService, StudentRemoteDataSource>(
  update: (_, client, tokenService, __) =>
      StudentRemoteDataSource(client: client, tokenService: tokenService),
),
```

**Tier 3 — Repositories** / **Use Cases** (`ProxyProvider`): Depend on data sources.
```dart
ProxyProvider<AuthRemoteDataSource, AuthRepository>(
  update: (_, remoteDataSource, __) =>
      AuthRepositoryImpl(remoteDataSource: remoteDataSource),
),
ProxyProvider<AuthRepository, LoginUseCase>(
  update: (_, repository, __) => LoginUseCase(repository),
),
```

**Tier 4 — UI Providers** (`ChangeNotifierProvider`): Depend on use cases + services.
```dart
ChangeNotifierProvider(
  create: (context) => AuthProvider(
    loginUseCase: Provider.of<LoginUseCase>(context, listen: false),
    googleSignInService: Provider.of<GoogleSignInService>(context, listen: false),
    tokenService: Provider.of<TokenService>(context, listen: false),
    // ...
  ),
),
```

### 4.9 Consumer Optimization Pattern

Use `Consumer<T>` for widgets that depend on provider state to avoid full-page rebuilds:

```dart
// ✅ GOOD: Only the password field and login button rebuild on state change
Widget build(BuildContext context) {
  return Column(
    children: [
      // Email field — does NOT depend on provider state
      CustomTextField(label: "Email", /* ... */),
      const SizedBox(height: 20),
      // Password field — depends on isPasswordObscure
      Consumer<AuthProvider>(
        builder: (context, authProvider, _) => CustomTextField(
          label: "PasswordField(
          isObscure: authProvider.isPasswordObscure,
          onToggle: () => authProvider.togglePasswordVisibility(),
        ),
      ),
      const SizedBox(height: 12),
      // Login button — depends on isLoginLoading
      Consumer<AuthProvider>(
        builder: (context, authProvider, _) => AuthButton(
          isLoading: authProvider.isLoginLoading,
          onPressed: onLoginPressed,
        ),
      ),
    ],
  );
}
```

Example from the actual codebase: [`login_page.dart`](lib/features/auth/presentation/pages/login_page.dart) wraps the password field (depends on `isPasswordObscure`) and login button (depends on `isLoginLoading`) in separate `Consumer<AuthProvider>` widgets.

---

## 5. Auth Endpoints Reference

All endpoints are defined as constants in [`auth_endpoints.dart`](lib/features/auth/data/datasources/auth_endpoints.dart):

| Constant | Path | Description |
|----------|------|
| `AuthEndpoints.login` | `auth/login` |
| `AuthEndpoints.register` | `auth/register` |
| `AuthEndpoints.verifyEmail` | `auth/verify-email` |
| `AuthEndpoints.resendEmailVerification` | `auth/resend-email-verification` |
| `AuthEndpoints.refreshToken` | `auth/refresh` |
| `AuthEndpoints.logout` | `auth/logout` |
| `AuthEndpoints.forgotPassword` | `auth/forgot-password` |
| `AuthEndpoints.verifyResetOtp` | `auth/verify-reset-otp` |
| `AuthEndpoints.resetPassword` | `auth/reset-password` |
| `AuthEndpoints.googleAuth` | `auth/google` |

**Base URL**: `http://108.181.195.154:3000/api/v1/` in [`AppConfig.baseUrl`](lib/global/core/config/app_config.dart)
**Timeout**: 30 seconds for all endpoints (`AppConfig.requestTimeout`)

### Profile Endpoints Reference

| Constant | Path | Description |
|----------|------|-------------|
| `StudentRemoteDataSource.getProfile()` | `profile/me` | Fetch authenticated student's profile |
| `StudentRemoteDataSource.updateProfile()` | `profile/update` | Update authenticated student's profile (name, username, profession, bio, social links, etc.) |

**Note**: Profile endpoints are called in [`StudentRemoteDataSource`](lib/features/profile/student/data/datasources/student_remote_data_source.dart) which extends [`BaseRemoteDataSource`](lib/global/core/data/base_remote_data_source.dart). It uses `get()` (for `profile/me`) and `put()` (for `profile/update`) with Bearer token auth obtained from [`TokenService`](lib/global/core/services/token_service.dart) — the presentation layer never imports `SecureStorage` or `google_sign_in` directly.

#### Profile Update Request Body
The `profile/update` endpoint accepts a `POST` request with the following JSON body (all fields optional except at least one must be provided):

```json
{
  "name": "John Doe",
  "username": "john_doe",
  "profession": "Software Engineer",
  "dob": "2024-05-16",
  "bio": "I love building things with code",
  "country": "Bangladesh",
  "phone": "+8801712345678",
  "gender": "1",
  "socialLinks": [
    { "platform": "github", "url": "https://github.com/johndoe" },
    { "platform": "facebook", "url": "https://facebook.com/johndoe" }
  ]
}
```

**Request body rules**:
- All top-level fields (`name`, `username`, `profession`, `dob`, `bio`, `country`, `phone`, `gender`) are optional — only provided fields are included in the payload
- `socialLinks` is an optional array of objects with `platform` (string) and `url` (string) keys
- `gender` values: `"1"` for Male, `"0"` for Female
- `dob` format: `"YYYY-MM-DD"` string
- Empty optional fields are omitted from the payload entirely (not sent as empty strings)

#### Profile Update Response
The `profile/update` endpoint returns the **same response shape** as `profile/me` — the full updated profile under `data.profile`:

#### Profile API Response Shape
The `profile/me` endpoint returns a nested JSON structure:
```json
{
  "success": true,
  "statusCode": 200,
  "message": "...",
  "data": {
    "profile": {
      "id": 1,
      "name": "...",
      "username": "...",
      "email": "...",
      "phone": "...",
      "dob": "...",
      "gender": 0,
      "role": "STUDENT",
      "avatarUrl": "...",
      "coverUrl": "...",
      "bio": "...",
      "profession": "...",
      "country": "...",
      "socialLinks": ["github", "linkedin", ...]
    },
    "social_platforms": ["github", "linkedin", "twitter", ...],
    "videos": [{ "image": "...", "title": "..." }],
    "courses": [{ "image": "...", "title": "...", "by": "...", "progress": "..." }]
  }
}
```

#### UserProfileEntity Properties
```dart
class UserProfileEntity {
  final int id;                        // int (not String)
  final String name;
  final String username;
  final String email;
  final String? phone;
  final DateTime? dob;
  final int? gender;
  final String role;                   // "STUDENT" (uppercase string)
  final String? avatarUrl;             // nullable
  final String? coverUrl;              // nullable
  final String? bio;                   // nullable
  final String? profession;            // nullable
  final String? country;               // nullable
  final List<String> socialLinks;      // from profile sub-object
  final List<String> socialPlatforms;  // from top-level data
  final List<ProfileVideo> videos;     // {image, title}
  final List<ProfileCourse> courses;   // {image, title, by, progress}

  int get videoCount => videos.length;  // computed
  int get courseCount => courses.length; // computed
}

class ProfileVideo {
  final String image;
  final String title;
}

class ProfileCourse {
  final String image;
  final String title;
  final String by;
  final String progress;
}
```

**Key points**:
- Videos and courses are domain entities (`ProfileVideo`/`ProfileCourse`) in [`user_profile_entity.dart`](lib/features/profile/student/domain/entities/user_profile_entity.dart), not presentation-only data classes.
- `id` is `int` (API returns integer, not string).
- `avatarUrl`, `coverUrl`, `bio`, `profession`, `country`, `phone`, `dob`, `gender` are all nullable.
- `socialPlatforms` comes from the top-level `data` array.
- `socialLinks` comes from the `profile` sub-object.

---

## 6. Auth Lifecycle (Complete Flow)

### Registration Flow
1. **Form fields**: Full Name (auto-capitalized), Username, Email, Phone (optional), DOB (Calendar), Gender (Dropdown: Male/Female), Role (Student/Mentor)
2. **Phone field**: Truly optional — omitted from API payload entirely if empty (not sent as empty string or null)
3. **Auto-capitalization**: Name field automatically capitalizes first letter of each word, preserves user's casing for remaining letters (e.g., "jOhN" → "JOhN")
4. **Endpoint**: `POST /auth/register` via `RegisterUseCase → AuthRepository → AuthRemoteDataSource`
5. **JSON conversion**: `RegisterUseCase._paramsToJson()` converts `RegisterParams` to `Map<String, dynamic>` (domain-level helper)
6. **Email persistence**: After successful registration, email is saved to `SharedPreferences` via `AppPreferences.saveLastEmail()`
7. **Navigation**: On success → `VerificationPage`; On email-already-exists → field-level error with auto-focus + conditional "Log in" button

### Login Flow
1. **Email auto-fill** (expert implementation):
   - Checks `SharedPreferences` (persisted from registration)
   - Falls back to route arguments (for unverified login redirect or password reset flow)
   - Implemented in `_checkAutoFillEmail()` in [`LoginPage`](lib/features/auth/presentation/pages/login_page.dart)
2. **Endpoint**: `POST /auth/login` via `LoginUseCase`
3. **EMAIL_NOT_VERIFIED**: If 401, redirects to `VerificationPage` with email
4. **Success**: Saves tokens to `SecureStorage`, saves email to `AppPreferences`, navigates to home

### Email Verification Flow
1. **Endpoint**: `POST /auth/verify-email` (6-digit OTP)
2. **Resend**: `POST /auth/resend-email-verification` — 30s cooldown timer
3. **Honest timer**: Timer only starts AFTER successful API response (no optimistic UI)
4. **Auto-login**: After successful verification, receives tokens and saves to `SecureStorage`
5. **Success page**: Navigates to `PasswordSuccessPage` with dynamic content

### Password Reset Flow
1. **Forgot Password**: `POST /auth/forgot-password` → sends OTP to email
2. **Verify Reset OTP**: `POST /auth/verify-reset-otp` → validates code
3. **Reset Password**: `POST /auth/reset-password` → sets new password (email, code, newPassword)
4. All managed by `PasswordResetProvider` which stores transient state (`_resetEmail`, `_resetCode`)

### Google Sign-In
1. User taps "Login with Google"
2. Google Sign-In sheet appears → ID token retrieved
3. API call: `POST /auth/google` with body `{"idToken": "...", "role": "STUDENT"}`
4. Success → tokens saved, navigates to home
5. Default role: `STUDENT`, overridable via `signIn `signInWithGoogle(role: 'MENTOR')`

### Token Refresh & Auto-Login
1. `SplashPage` calls `AuthProvider.tryRefreshToken()` on startup
2. Reads refresh token from `SecureStorage`
3. Calls `POST /auth/refresh` via `RefreshTokenUseCase → AuthRepository.refreshToken()`
4. On success → saves new token pair, navigates to home
5. On failure → clears tokens, navigates to login

### Logout
1. Calls `POST /auth/logout` with refresh token (server-side invalidation)
2. Always clears local tokens regardless of API success/failure
3. Clears user state, navigates to login

---

## 7. Key Implementation Details

### API Response Envelope
All auth endpoints follow:
```json
{
  "success": true,
  "statusCode": 200,
  "message": "...",
  "data": { ... },
  "errors": null
}
```

### UserEntity Properties
```dart
class UserEntity extends Equatable {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? token;
  final String? refreshToken;
  final String? phone;
  final String? avatarUrl;
  final String? city;
  final int? role;
  final bool? emailVerified;
  final bool? phoneVerified;
  String get fullName => '$firstName $lastName'.trim();
}
```

### AppLogger API
```dart
// All STATIC methods — no instance needed
AppLogger.logRequest('POST', url, body: body);        // 🚀 API REQUEST
AppLogger.logResponse('POST', url, statusCode, body); // ✅ API RESPONSE
AppLogger.logError('POST', url, error);                // ❌ API ERROR
AppLogger.d(message);  // debug
AppLogger.i(message);  // info
AppLogger.e(message);  // error
```

### SecureStorage API
```dart
// Static methods
await SecureStorage.saveTokens(accessToken: ..., refreshToken: ...);
final token = await SecureStorage.getAccessToken();
final token = await SecureStorage.getRefreshToken();
await SecureStorage.clearTokens();
```

### AppPreferences API
```dart
// Requires SharedPreferences injected
AppPreferences(prefs);
await appPreferences.saveLastEmail(email);
final email = appPreferences.getLastEmail();
```

### Failure Classes
```dart
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);
  List<Object?> get props => [message];
}
class ServerFailure extends Failure { ... }
class CacheFailure extends Failure { ... }
class ValidationFailure extends Failure { ... }
```

---

## 8. Route Map

| Route name | Path | Page |
|------------|------|------|
| `AppRoutes.splash` | `/` | `SplashPage` |
| `AppRoutes.login` | `/login` | `LoginPage` |
| `AppRoutes.register` | `/register` | `RegisterPage` |
| `AppRoutes.home` | `/home` | `HomePage` |
| `AppRoutes.forgotPassword` | `/forgot-password` | `ForgotPasswordPage` |
| `AppRoutes.verification` | `/verification` | `VerificationPage` (args: `{email}`) |
| `AppRoutes.resetVerification` | `/reset-verification` | `ResetVerificationPage` |
| `AppRoutes.passwordSuccess` | `/password-success` | `PasswordSuccessPage` |
| `AppRoutes.resetPassword` | `/reset-password` | `SetNewPasswordPage` |
| `AppRoutes.profilePage` | `/profile` | `StudentProfilePage` |
| `AppRoutes.editProfilePage` | `/edit-profile` | `EditProfilePage` |

**Note**: [`main.dart`](lib/main.dart) currently has routing commented out and uses `home: StudentProfilePage()` for development. Restore routing when ready:
```dart
home: const StudentProfilePage(),  // ← replace with:
// onGenerate: AppRoutes.onGenerateRoute,
// initialRoute: AppRoutes.splash,
```

---

## 9. Common Pitfalls to Avoid

| Pitfall | Why It's Wrong | Correct Approach |
|---------|---------------|------------------|
| `extends UseCase` instead of `implements` | The base class uses `implements` pattern | Use `class MyUseCase implements UseCase<Type, Params>` |
| Direct `Provider.of<T>(context)` in `build` | Rebuilds entire widget on any state change | Use `Consumer<T>` for state-dependent widgets |
| Instantiating DataSource in Provider | Violates Clean Architecture | Create a UseCase that goes through the Repository |
| No input validation in Use Case | Invalid data reaches the API | Validate all inputs at the top of `call()` |
| Hardcoding `baseUrl` or timeouts | Environment changes require hunting through files | Use `AppConfig.baseUrl` and `AppConfig.requestTimeout` |
| Not using `_safeCall<T>()` in repository | Duplicated try-catch blocks | Every repository method is a one-liner using `_safeCall` |
| Not using `_post()`/`_extractData()` in data source | Duplicated HTTP logic | Every endpoint uses these helpers |
| Making `Failure` without `Equatable` | Cannot compare failures by value | `Failure` extends `Equatable` with `message` as props |
| Using `UserEntity` as a generic state bag | Misusing domain entities for temporary state (e.g., storing OTP in `user.id`) | Create dedicated state fields in the Provider |
| Sending empty `phone` field to API | Server may reject empty string for optional fields | Omit the `phone` key from payload entirely when empty |
| Starting timer before API response | Optimistic UI creates jarring timer reversal on failure | Start timer only AFTER successful API response (honest timer pattern) |
| Inline data models + widgets in `profile_page.dart` | Violates Clean Architecture separation of concerns — mixes domain models and presentation logic in one file | Extract inline data classes to `domain/entities/` and widgets to separate files under `presentation/widgets/` |
| `StatelessWidget` profile page that doesn't fetch data | Profile data is never loaded from the API; page shows empty or hardcoded state | Use `StatefulWidget` with `initState` → `addPostFrameCallback` → `provider.fetchProfile()` |
| Hardcoding profile mock data in the page itself | Mock data is not easily replaceable with real API data during integration | Keep mock data only as temporary lists in the page body, and rely on the Provider's data from the API |

---

## 10. Step-by-Step: Adding a New API Endpoint

This section shows how to add a new endpoint following existing patterns. Let's say you need to add `POST /auth/change-password`.

### Step 1: Add to [`AuthEndpoints`](lib/features/auth/data/datasources/auth_endpoints.dart)
```dart
static const String changePassword = 'auth/change-password';
```

### Step 2: Add to [`AuthRemoteDataSource`](lib/features/auth/data/datasources/auth_remote_data_source.dart)
```dart
// Add to abstract interface
Future<void> changePassword(String currentPassword, String newPassword);

// Add to implementation
@override
Future<void> changePassword(String currentPassword, String newPassword) async {
  final body = await _post(
    AuthEndpoints.changePassword,
    body: {'currentPassword': currentPassword, 'newPassword': newPassword},
  );
  _extractData(body);
}
```

### Step 3: Add to [`AuthRepository`](lib/features/auth/domain/repositories/auth_repository.dart)
```dart
Future<Either<Failure, void>> changePassword(
  String currentPassword,
  String newPassword,
);
```

### Step 4: Implement in [`AuthRepositoryImpl`](lib/features/auth/data/repositories/auth_repository_impl.dart)
```dart
@override
Future<Either<Failure, void>> changePassword(
  String currentPassword,
  String newPassword,
) =>
    _safeCall(() => remoteDataSource.changePassword(currentPassword, newPassword));
```

### Step 5: Create Use Case
```dart
class ChangePasswordParams {
  final String currentPassword;
  final String newPassword;
  ChangePasswordParams({
    required this.currentPassword,
    required this.newPassword,
  });
}

class ChangePasswordUseCase implements UseCase<void, ChangePasswordParams> {
  final AuthRepository repository;
  ChangePasswordUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(ChangePasswordParams params) async {
    if (params.currentPassword.isEmpty) {
      return Left(ValidationFailure('Current password is required'));
    }
    if (params.newPassword.isEmpty) {
      return Left(ValidationFailure('New password is required'));
    }
    if (params.newPassword.length < 6) {
      return Left(ValidationFailure('New password must be at least 6 characters'));
    }
    if (params.currentPassword == params.newPassword) {
      return Left(ValidationFailure('New password must differ from current password'));
    }
    return await repository.changePassword(params.currentPassword, params.newPassword);
  }
}
```

### Step 6: Register in DI
```dart
// In _useCases list
ProxyProvider<AuthRepository, ChangePasswordUseCase>(
  update: (_, repo, __) => ChangePasswordUseCase(repo),
),

// In _uiProviders, add to AuthProvider constructor:
// changePasswordUseCase: Provider.of<ChangePasswordUseCase>(context, listen: false),
```

### Step 7: Add method to Provider
```dart
Future<void> changePassword(String currentPassword, String newPassword) async {
  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  final result = await changePasswordUseCase(
    ChangePasswordParams(currentPassword: currentPassword, newPassword: newPassword),
  );

  result.fold(
    (failure) {
      _isLoading = false;
      _errorMessage = failure.message;
      ToastService.showError(failure.message);
      notifyListeners();
    },
    (_) {
      _isLoading = false;
      ToastService.showSuccess('Password changed successfully');
      notifyListeners();
    },
  );
}
```

### Step 8: Create UI Page
Use `Consumer<AuthProvider>` for the submit button (depends on `isLoading`).

---

## 11. Quick Checklist for Any New Feature

Before writing code, verify:

- [ ] **Domain first?** Entity → Repository Interface → Use Cases
- [ ] **Data second?** Model → Data Source → Repository Implementation
- [ ] **Presentation last?** Provider → Pages → Widgets
- [ ] **DI registered?** Added to `provider_setup.dart` (ProxyProvider for use cases, ChangeNotifierProvider for providers)
- [ ] **Input validation?** All use cases validate params before calling repository
- [ ] **Consumer optimized?** State-dependent widgets use `Consumer<T>`
- [ ] **AppConfig used?** No hardcoded URLs or timeouts
- [ ] **Helpers used?** `_post()`/`_put()`/`_extractData()` in data source, `_safeCall<T>()` in repository
- [ ] **Equatable?** `Failure` extends `Equatable`
- [ ] **Toasts centralized?** Provider handles all toasts, not pages
- [ ] **`implements UseCase`** (not `extends UseCase`)

---

## 12. Key Files Reference

| File | Purpose |
|------|---------|
| [`lib/global/core/config/app_config.dart`](lib/global/core/config/app_config.dart) | Centralized config: `baseUrl`, `googleClientId`, `requestTimeout` |
| [`lib/global/core/error/failures.dart`](lib/global/core/error/failures.dart) | `Failure` (Equatable), `ServerFailure`, `ValidationFailure`, `CacheFailure` |
| [`lib/global/core/di/provider_setup.dart`](lib/global/core/di/provider_setup.dart) | All DI registrations (use cases + providers); uses `ProxyProvider` for repos/use cases, `ChangeNotifierProvider` for UI providers |
| [`lib/global/core/usecase/usecase.dart`](lib/global/core/usecase/usecase.dart) | Base `UseCase<Type, Params>` (use `implements`, NOT `extends`) |
| [`lib/global/core/services/logger_service.dart`](lib/global/core/services/logger_service.dart) | `AppLogger` — `logRequest()`, `logResponse()`, `logError()` |
| [`lib/global/core/services/toast_service.dart`](lib/global/core/services/toast_service.dart) | `ToastService` for user-facing notifications |
| [`lib/global/core/services/secure_storage.dart`](lib/global/core/services/secure_storage.dart) | Token persistence (static methods) |
| [`lib/global/core/services/app_preferences.dart`](lib/global/core/services/app_preferences.dart) | SharedPreferences wrapper for email caching |
| [`lib/global/core/theme/app_theme.dart`](lib/global/core/theme/app_theme.dart) | Light/dark theme with Urbanist font |
| [`lib/global/core/routes/app_routes.dart`](lib/global/core/routes/app_routes.dart) | Named routes + onGenerateRoute |
| [`lib/features/auth/data/datasources/auth_endpoints.dart`](lib/features/auth/data/datasources/auth_endpoints.dart) | All auth endpoint path constants |
| [`lib/features/auth/data/datasources/auth_remote_data_source.dart`](lib/features/auth/data/datasources/auth_remote_data_source.dart) | Reference data source with `_post()` and `_extractData()` |
| [`lib/features/auth/data/repositories/auth_repository_impl.dart`](lib/features/auth/data/repositories/auth_repository_impl.dart) | Reference repository with `_safeCall<T>()` |
| [`lib/features/auth/presentation/providers/auth_provider.dart`](lib/features/auth/presentation/providers/auth_provider.dart) | Reference provider (login, register, logout, Google, token refresh) |
| [`lib/features/auth/presentation/providers/email_verification_provider.dart`](lib/features/auth/presentation/providers/email_verification_provider.dart) | Focused single-responsibility provider with timer |
| [`lib/features/auth/presentation/providers/password_reset_provider.dart`](lib/features/auth/presentation/providers/password_reset_provider.dart) | Multi-step flow provider with transient state |
| [`lib/features/auth/presentation/pages/login_page.dart`](lib/features/auth/presentation/pages/login_page.dart) | Reference for `Consumer<T>` optimization + email auto-fill |
| [`lib/features/auth/domain/usecases/login_usecase.dart`](lib/features/auth/domain/usecases/login_usecase.dart) | Reference use case with `implements` pattern |
| [`lib/features/auth/domain/entities/user_entity.dart`](lib/features/auth/domain/entities/user_entity.dart) | Reference entity (Equatable) |
| [`lib/features/auth/data/models/user_model.dart`](lib/features/auth/data/models/user_model.dart) | Reference model (extends entity, fromJson) |
| [`lib/features/profile/student/domain/entities/user_profile_entity.dart`](lib/features/profile/student/domain/entities/user_profile_entity.dart) | `UserProfileEntity` with nested `SocialLink` (platform+url), `ProfileVideo`, `ProfileCourse` domain entities; `id` is `int`, nullable fields for phone/dob/gender/avatarUrl/coverUrl/bio/profession/country; `socialLinks` is `List<SocialLink>` (was `List<String>`) |
| [`lib/features/profile/student/data/datasources/student_remote_data_source.dart`](lib/features/profile/student/data/datasources/student_remote_data_source.dart) | Profile data source with `_get()` (for `profile/me`), `_post()` (legacy), and `_put()` (for `profile/update`) helpers; all use shared `_headers()` for Bearer token from `SecureStorage` |
| [`lib/features/profile/student/data/models/user_profile_model.dart`](lib/features/profile/student/data/models/user_profile_model.dart) | Parses nested API response: `data.profile` sub-object + `data.social_platforms`/`data.videos`/`data.courses` arrays |
| [`lib/features/profile/student/data/repositories/student_repository_impl.dart`](lib/features/profile/student/data/repositories/student_repository_impl.dart) | Repository impl using `_safeCall<T>()`; registered via `ProxyProvider` depending on `StudentRemoteDataSource` |
| [`lib/features/profile/student/domain/usecases/get_profile_usecase.dart`](lib/features/profile/student/domain/usecases/get_profile_usecase.dart) | Use case for `profile/me`; implements `UseCase<UserProfileEntity, NoParams>` |
| [`lib/features/profile/student/presentation/providers/student_profile_provider.dart`](lib/features/profile/student/presentation/providers/student_profile_provider.dart) | Reference provider for GET-only feature; exposes `profile` getter with `videos`/`courses`/`socialPlatforms` pass-throughs |
| [`lib/features/profile/student/presentation/pages/profile_page.dart`](lib/features/profile/student/presentation/pages/profile_page.dart) | `StudentProfilePage` — StatefulWidget fetching data in `initState` via `addPostFrameCallback`; Consumer-driven loading/error/data states; wires provider data into widgets directly |
| [`lib/features/profile/student/presentation/widgets/profile_header_card.dart`](lib/features/profile/student/presentation/widgets/profile_header_card.dart) | Avatar (nullable `avatarUrl`), username, role, stats, and nullable bio with conditional rendering |
| [`lib/features/profile/student/presentation/widgets/skill_badges_row.dart`](lib/features/profile/student/presentation/widgets/skill_badges_row.dart) | Horizontal skill badge chips |
| [`lib/features/profile/student/presentation/widgets/social_links_row.dart`](lib/features/profile/student/presentation/widgets/social_links_row.dart) | Accepts `List<String> platforms` parameter; maps platform names to icons via `_iconFor()`; returns `SizedBox.shrink()` for empty list |
| [`lib/features/profile/student/presentation/widgets/video_list_section.dart`](lib/features/profile/student/presentation/widgets/video_list_section.dart) | Horizontal video cards; accepts `List<ProfileVideo>` domain entities directly (no separate presentation data class) |
| [`lib/features/profile/student/presentation/widgets/completed_courses_list.dart`](lib/features/profile/student/presentation/widgets/completed_courses_list.dart) | Vertical list of completed course items; accepts `List<ProfileCourse>` domain entities directly (no separate presentation data class) |
| [`lib/features/profile/edit/widgets/social_link_form_block_ui.dart`](lib/features/profile/edit/widgets/social_link_form_block_ui.dart) | Reusable social links form block used by `EditProfilePage`; accepts parallel `platformControllers`/`urlControllers` lists plus `onAdd`/`onRemove` callbacks; renders labeled header + dynamic rows + "Add a Social link +" button |
| [`lib/features/profile/student/presentation/widgets/section_header.dart`](lib/features/profile/student/presentation/widgets/section_header.dart) | Reusable section title with optional "See All" |
| [`lib/features/profile/student/presentation/widgets/profile_app_bar.dart`](lib/features/profile/student/presentation/widgets/profile_app_bar.dart) | Custom app bar with back + edit actions; shows dynamic name from `context.watch<StudentProfileProvider>().profile?.name` with 'Profile' fallback |
| [`lib/features/profile/mentor/presentation/mentor_profile_page.dart`](lib/features/profile/mentor/presentation/mentor_profile_page.dart) | Mentor profile page using `ProfileVideo`/`ProfileCourse` entities from `user_profile_entity.dart` |
| [`lib/features/profile/student/domain/usecases/update_profile_usecase.dart`](lib/features/profile/student/domain/usecases/update_profile_usecase.dart) | Use case for `profile/update`; implements `UseCase<UserProfileEntity, UpdateProfileParams>` with nullable-field params class (`toJson()` omits nulls) and `SocialLinkParam`; validates non-empty name/username |
| [`lib/features/profile/student/presentation/providers/edit_profile_provider.dart`](lib/features/profile/student/presentation/providers/edit_profile_provider.dart) | Provider for profile editing; calls `UpdateProfileUseCase` with `UpdateProfileParams`, handles loading/error/success states, shows toasts, exposes `isSuccess` for navigation |
| [`lib/features/profile/edit/presentation/profile_editing_page.dart`](lib/features/profile/edit/presentation/profile_editing_page.dart) | Edit profile UI page with `Consumer<EditProfileProvider>` integration; gender dropdown (`GenderSelectModule`, maps Male→"1"/Female→"0"); dynamic social link rows with add/remove via `_SocialLinkEntry` controllers; pre-fills from `StudentProfileProvider.profile` in `didChangeDependencies`; loading spinner on save button; auto-navigates back on success |

---

## 13. How to Use This File

1. **Give this file to the AI**: "Read `AI_CODING_GUIDE.md` to understand the project architecture and coding standards."
2. **Then give your task**: "Now add a Change Password feature following the patterns in the guide."
3. **The AI will**: Follow the step-by-step patterns, use the correct helpers, maintain Clean Architecture, use `implements UseCase` (not `extends`), and avoid common pitfalls.

---

*Last updated: 2026-05-20*