# Architecture Log - EdTech Application

This file tracks the technical evolution, architectural decisions, and current roadmap of the project.

## 🏛️ Architecture: Feature-First Clean Architecture
- **Decision**: Adopt Feature-First structure to ensure high modularity. Each feature (e.g., `auth`) contains its own Data, Domain, and Presentation layers.
- **Global Layer**: Houses shared logic like `core` (error handling, base usecases), `di` (dependency injection), `routes`, and `theme`.

## Standardized API Responses
All authentication endpoints follow this structure:
- **Success:**
  ```json
  {
    "success": true,
    "statusCode": 200 | 201,
    "message": "...",
    "data": { ... },
    "errors": null
  }
  ```
- **Error:**
  ```json
  {
    "success": false,
    "statusCode": 400 | 401 | 409 | 500,
    "message": "Detailed error message",
    "data": null,
    "errors": [ ... ]
  }
  ```

## ⚙️ State Management & DI
- **Provider**: Chosen for its simplicity and efficiency in the Flutter ecosystem.
- **Dependency Injection**: Centralized in [`lib/global/core/di/provider_setup.dart`](lib/global/core/di/provider_setup.dart). Uses `ProxyProvider`/`ProxyProvider2` to inject dependencies down the layers following a 4-tier registration pattern: External deps (`Provider<T>`) → Data Sources (`ProxyProvider`/`ProxyProvider2`) → Repositories/UseCases (`ProxyProvider`) → UI Providers (`ChangeNotifierProvider`).
- **TokenService**: [`TokenService`](lib/global/core/services/token_service.dart) wraps `flutter_secure_storage` under `global/core/services/` to prevent direct imports from the presentation layer. Injected into `AuthProvider`, `EmailVerificationProvider`, and `StudentRemoteDataSource`.
- **GoogleSignInService**: [`GoogleSignInService`](lib/features/auth/data/services/google_sign_in_service.dart) encapsulates the Google Sign-In SDK in the data layer. Injected into `AuthProvider`, removing the direct `google_sign_in` import from the presentation layer.
- **Three Focused Providers (Refactored)**: The original monolithic `AuthProvider` (479 lines) was split into three single-responsibility providers:
  1. **`AuthProvider`** ([`lib/features/auth/presentation/providers/auth_provider.dart`](lib/features/auth/presentation/providers/auth_provider.dart)) — Handles login, register, logout, Google sign-in, token refresh, password visibility toggle.
  2. **`EmailVerificationProvider`** ([`lib/features/auth/presentation/providers/email_verification_provider.dart`](lib/features/auth/presentation/providers/email_verification_provider.dart)) — Handles email verification and resend with 30-second cooldown timer.
  3. **`PasswordResetProvider`** ([`lib/features/auth/presentation/providers/password_reset_provider.dart`](lib/features/auth/presentation/providers/password_reset_provider.dart)) — Handles forgot password, verify reset OTP, and set new password flows.
- **Expert Email Auto-Fill**: Implemented a multi-layered auto-fill strategy.
  1. **Persistence**: Email is cached in `SharedPreferences` during registration.
  2. **State Sharing**: `PasswordSuccessPage` retrieves email from `AuthProvider` or route arguments and passes it to `LoginPage`.
  3. **Auto-Fill Logic**: `LoginPage` checks both persistent cache and route arguments in `initState` to ensure the email field is populated, even after a full app restart.
- **End-to-End UX Flow (Enhanced)**: Registration -> Verification -> Success -> Login journey now preserves email context throughout, significantly reducing user friction.
- **Centralized Toasts**: All providers handle success/error toasts automatically for a consistent UX.
- **Verification Flow**: Integrated resend logic with a 30-second cooldown timer (timer only starts after successful API response — fixed from previous optimistic UI bug).
- **UI Cleanup**: Removed redundant toast calls from page-level logic (e.g., `RegisterPage`).
- **Persistence:** `flutter_secure_storage` stores `accessToken` and `refreshToken`.
- **Auto-Login:** SplashPage uses `tryRefreshToken` to restore sessions.

## 🔌 API Integration Status
### Base URL
- **Current Base URL**: `http://108.181.195.154:3000/api/v1/`
- **Configuration**: Centralized in [`lib/global/core/config/app_config.dart`](lib/global/core/config/app_config.dart) as `AppConfig.baseUrl`.
- **Note**: This is the production/staging server URL. Do not change without explicit user request.

### Authentication (Login)
- **Endpoint**: `POST /auth/login`
- **Mapping**: Robust `UserModel` handling nested profile data and verification statuses.
- **Model**: `UserModel` maps API fields like `id`, `first_name`, `last_name`, and `email_verified` to domain properties.
- **Error Handling**: Specifically handles `EMAIL_NOT_VERIFIED` (401) to redirect users to verification.
- **Timeout**: 30 seconds (configured via `AppConfig.requestTimeout`).

### Registration
- **Endpoint**: `POST /auth/register`
- **Fields**: Name, Username, Email, DOB, Password, Phone (optional), Gender (0/1), Role (STUDENT/MENTOR).
- **Phone Field**: Truly optional. If empty, the `phone` field is completely omitted from the API payload (not sent as empty string or null).
- **Implementation**:
  - `RegisterParams.phone` is `String?`
  - `toJson()` conditionally includes phone only if not null and not empty
  - `register_page.dart` passes `null` when phone field is empty
- **Loader/Timer Fix**: Added `await` to the registration call to ensure the app waits for API response before navigation.
- **Navigation Logic**: Relies on centralized `AuthProvider` error state for success/failure checks.
- **Timeout**: 30 seconds to accommodate slow server email processing.
- **Error Parsing**: Robust parser for the `errors` object (extracts specific validation messages like "Email is already registered").

### Email Verification
- **Endpoint**: `POST /auth/verify-email`
- **Fields**: Email, 6-digit OTP code.
- **Resend Endpoint**: `POST /auth/resend-email-verification`
- **Timer**: 30-second countdown for resending codes.
- **Optimistic UI (Fixed)**: Timer now only starts AFTER a successful API response. Previously, the timer started immediately (optimistic), which caused a self-healing revert on failure. Now the UX is honest — no timer unless the API actually succeeded.
- **Auto-Login**: After successful verification, receives tokens and logs user in automatically.
- **Timeout**: 30 seconds.

### Password Recovery
- **Forgot Password**: `POST /auth/forgot-password` - Triggers reset code.
- **Verify Reset OTP**: `POST /auth/verify-reset-otp` - Validates code for reset.
- **Reset Password**: `POST /auth/reset-password` - Sets new password.
- **Timeouts**: 30 seconds for all password-related endpoints.

### Token Management
- **Refresh Token**: `POST /auth/refresh` - Swaps old refresh token for new pair.
- **Logout**: `POST /auth/logout` - Server-side session invalidation.
- **Storage**: Uses `flutter_secure_storage` for `accessToken` and `refreshToken`.
- **Auto-Login**: `SplashPage` attempts automatic token refresh on startup.
- **Clean Architecture Compliance**: Token refresh now goes through `RefreshTokenUseCase` -> `AuthRepository.refreshToken()` instead of directly instantiating the data source in the provider.

### Email Auto-Fill (Expert Implementation)
- **Persistence**: Email is cached in `SharedPreferences` during registration using key `'registered_email'`.
- **State Sharing**: `PasswordSuccessPage` retrieves email from `AuthProvider` or route arguments and passes to `LoginPage`.
- **Auto-Fill Logic**: `LoginPage` checks both persistent cache and route arguments in `initState` to populate email field.
- **Coverage**: Works for both verified users (after registration) and unverified users (after login attempt).
- **Reliability**: Persists even after app restart due to SharedPreferences.

## ✅ Completed Tasks
- [x] Initialized Project with Clean Architecture folders.
- [x] Configured Global Theme (Light/Dark support).
- [x] Implemented Centralized Routing (`AppRoutes`).
- [x] Created Reusable UI components (`CustomTextField`, `AuthButton`).
- [x] Integrated Real Login API with full data mapping.
- [x] Built Post-Login Success Page (`HomePage`) for verification.
- [x] Fixed Repository implementation logic to handle Map-based registration data.
- [x] **Integrated Real Registration API**:
    - Endpoint: `POST /auth/register`
    - Logic: Handled 201 (OTP sent) and 409 (Conflict).
    - Data Mapping: Gender (0/1) and Role (STUDENT/MENTOR).
    - Phone Field: Truly optional (omitted from payload if empty).
- [x] **Global Typography Update**: Implemented `Urbanist` (Weight 500) globally via `GoogleFonts`.
- [x] **UI/UX Optimization**: All auth-related pages support scrolling using `SingleChildScrollView` and `IntrinsicHeight`.
- [x] **Dynamic Success Screens**: Refactored `PasswordSuccessPage` to accept dynamic titles and messages.
- [x] **Resend OTP Logic**: Connected "Resend Code" buttons to actual API calls.
- [x] **API Stability**: Increased API timeouts to 30 seconds for reliability.
- [x] **Logging Infrastructure**: Integrated `AppLogger` using `logger` package. All `AuthRemoteDataSource` calls are automatically logged.
- [x] **Centralized Toast Handling**: All providers manage success/error toasts for consistent UX.
- [x] **Double Toast Fix**: Removed redundant toast calls from UI pages.
- [x] **Email Auto-Fill**: Implemented expert solution using SharedPreferences and route arguments.
- [x] **End-to-End Email Preservation**: Registration -> Verification -> Success -> Login journey preserves email context.
- [x] **Smart Email Registration Error Handling**: Implemented field-level validation for email already registered errors with auto-focus and conditional login button.
- [x] **Intelligent Name Formatting**: Added real-time name capitalization that preserves user's original casing for remaining letters.
- [x] **Enhanced Form UX**: Implemented focus management, auto-validation, and optimized gender field behavior.
- [x] **Font Management Refactoring**: Centralized font usage in theme, removed redundant GoogleFonts.urbanist calls throughout the app.
- [x] **Google Sign-In API Integration**: Fixed `signInWithGoogle` to send correct request body `{ "idToken": "...", "role": "STUDENT" }` instead of `{ "token": "..." }`. Updated all layers (DataSource, Repository, UseCase, Provider) to pass `role` parameter. Added `SignInWithGoogleParams` class for clean typed parameters.
- [x] **AppConfig Centralized Configuration**: Created [`lib/global/core/config/app_config.dart`](lib/global/core/config/app_config.dart) to centralize `baseUrl`, `googleClientId`, and `requestTimeout`. Eliminated hardcoded values across the codebase.
- [x] **Failure Hierarchy Enhancement**: Made `Failure` extend `Equatable` for proper value equality. Added `ValidationFailure` class for input validation errors.
- [x] **DataSource Helper Extraction**: Extracted `_post()` and `_extractData()` helper methods in [`auth_remote_data_source.dart`](lib/features/auth/data/datasources/auth_remote_data_source.dart) to eliminate repeated try-catch-log patterns. All 9 endpoints now use these shared helpers.
- [x] **Repository Helper Extraction**: Extracted `_safeCall<T>()` helper in [`auth_repository_impl.dart`](lib/features/auth/data/repositories/auth_repository_impl.dart) to eliminate repeated try-catch patterns. All repository methods are now concise one-liners.
- [x] **Input Validation in All Use Cases**: All 9 use cases now validate inputs before making API calls, returning `Left(ValidationFailure(...))` for invalid inputs (empty fields, invalid email format, short passwords, etc.).
- [x] **RefreshTokenUseCase**: Created [`refresh_token_usecase.dart`](lib/features/auth/domain/usecases/refresh_token_usecase.dart) to maintain Clean Architecture boundaries. Added `refreshToken()` method to `AuthRepository` interface with `RefreshTokenResult` return type.
- [x] **AuthProvider Split**: Split the monolithic 479-line `AuthProvider` into 3 focused providers:
    - `AuthProvider` — login, register, logout, Google sign-in, token refresh
    - `EmailVerificationProvider` — email verification, resend with timer
    - `PasswordResetProvider` — forgot password, verify OTP, reset password
- [x] **Consumer-Based Rebuild Optimization**: Wrapped `_LoginForm` password field and login button in `Consumer<AuthProvider>` to prevent full-form rebuilds on state changes. `_GoogleButton` also uses `Consumer<AuthProvider>`.
- [x] **Optimistic UI Bug Fix**: Fixed `resendEmailVerification` in `EmailVerificationProvider` — the 30-second timer now only starts AFTER a successful API response, not before. This eliminates the self-healing revert pattern.
- [x] **Clean Architecture Violation Fix**: Removed direct `AuthRemoteDataSource` instantiation from `AuthProvider`. Token refresh now properly goes through `RefreshTokenUseCase` -> `AuthRepository`.

## Flow Redirections
- **Login (Unverified):** If a user logs in but isn't verified (401), the app throws `EMAIL_NOT_VERIFIED` and redirects to `VerificationPage`.
- **OTP Verification Separation:**
  - `VerificationPage`: Handles registration email verification -> navigates to `AppRoutes.passwordSuccess` with "Email Verified" content.
  - `ResetVerificationPage`: Dedicated to password reset OTP -> navigates to `AppRoutes.resetPassword`.
- **Reset Password Completion:** After setting a new password, user is routed to `AppRoutes.passwordSuccess` with "Password Changed" content.

## Debugging & Observability
- **AppLogger:** Implemented at [`lib/global/core/services/logger_service.dart`](lib/global/core/services/logger_service.dart).
- **API Visibility:** Every request and response in the `AuthRemoteDataSource` is logged with emojis, status codes, and formatted JSON bodies.
- **Error Mapping:** Combined with `ToastService`, technical errors are logged for developers while friendly messages are shown to users.

## 🛠️ Current Status
- **Current Feature**: Auth (Login, Registration, Password Reset, Verification, Google Sign-In).
- **Architecture Health**: Excellent. High modularity maintained across all features. Provider split eliminated God Object anti-pattern. Global base classes (`BaseRemoteDataSource`, `BaseRepository`) eliminate data-layer duplication. Serialization mappers keep domain layer pure. `TokenService`/`GoogleSignInService` wrappers prevent presentation-layer infrastructure imports. 4-tier DI pattern ensures clean dependency chains. All Clean Architecture boundaries respected.

## 🏗️ Recent Architectural Decisions

### Provider Split — Eliminating God Object Anti-Pattern
- **Decision**: Split the monolithic `AuthProvider` (479 lines) into 3 focused providers
- **Motivation**: The original `AuthProvider` violated the Single Responsibility Principle by handling login, registration, email verification, password reset, Google sign-in, and token refresh in one class. This made the class hard to maintain, test, and reason about.
- **Implementation**:
  - `AuthProvider` — login, register, logout, Google sign-in, token refresh, password visibility toggle
  - `EmailVerificationProvider` — verify email, resend verification, 30-second cooldown timer
  - `PasswordResetProvider` — forgot password, verify reset OTP, reset password, 30-second cooldown timer
- **DI Update**: [`provider_setup.dart`](lib/global/core/di/provider_setup.dart) now registers all 3 providers with their specific use case dependencies
- **Page Updates**: All 4 affected pages (`verification_page.dart`, `forgot_password_page.dart`, `reset_verification_page.dart`, `set_new_password_page.dart`) updated to use the correct provider
- **Benefits**: Single responsibility, easier testing, better code navigation, reduced cognitive load

### AppConfig — Centralized Environment Configuration
- **Decision**: Create [`AppConfig`](lib/global/core/config/app_config.dart) to centralize all environment-specific values
- **Motivation**: Hardcoded `baseUrl`, `googleClientId`, and timeout values were scattered across multiple files, making configuration changes error-prone
- **Implementation**: Single static class with `baseUrl`, `googleClientId`, and `requestTimeout` constants
- **Benefits**: Single source of truth for environment config, easy to switch between dev/staging/production

### Helper Extraction — DRY Data Source & Repository (Refactored)
- **Decision**: Extract shared patterns into helper methods
- **Data Source**: Extracted shared HTTP helpers (`get()`, `post()`, `put()`, `extractData()`) into [`BaseRemoteDataSource`](lib/global/core/data/base_remote_data_source.dart) class under `global/core/data/`. All data sources (Auth, Student) extend this base class.
- **Repository**: Extracted `safeCall<T>()` into [`BaseRepository`](lib/global/core/data/base_repository.dart) mixin under `global/core/data/`. All repository implementations use `with BaseRepository`.
- **Why Public Methods**: Dart's `_` prefix makes methods **library-private (file-scoped)**, not class-private. Previous `_post()`/`_safeCall()` could not be used from other files via `extends` or `with`. Renamed to public methods to enable cross-file reuse.
- **Benefits**: Eliminated ~100 lines of duplicated code, consistent error handling, reusable across features, easier to modify request logic globally

### Input Validation in Use Cases
- **Decision**: Add input validation to all 9 use cases
- **Motivation**: Previously, use cases passed invalid data (empty emails, short passwords) directly to the API, resulting in server-side errors that were harder to debug
- **Implementation**: Each use case validates its `Params` before calling the repository, returning `Left(ValidationFailure(...))` for invalid inputs
- **ValidationFailure**: New failure type in [`failures.dart`](lib/global/core/error/failures.dart) that carries a user-friendly `message`
- **Benefits**: Early validation, cleaner error messages, reduced unnecessary API calls

### Failure Hierarchy Enhancement
- **Decision**: Make `Failure` extend `Equatable` and add `ValidationFailure`
- **Motivation**: Without `Equatable`, `Failure` instances couldn't be compared by value, causing issues in state management comparisons
- **Implementation**: `Failure` now extends `Equatable` with `message` and `code` as props. Added `ValidationFailure` for input validation errors.
- **Benefits**: Proper value equality, cleaner error type hierarchy

### Consumer-Based Rebuild Optimization
- **Decision**: Use `Consumer<Provider>` instead of `Provider.of()` for targeted widget rebuilds
- **Motivation**: `Provider.of<AuthProvider>(context)` in `_LoginForm` caused the entire form to rebuild on ANY state change (e.g., timer tick, error message update), even when only the password visibility toggle changed
- **Implementation**: Wrapped the password field (depends on `isPasswordObscure`) and login button (depends on `isLoginLoading`) in separate `Consumer<AuthProvider>` widgets. The email field is outside any Consumer since it doesn't depend on provider state.
- **Benefits**: Reduced unnecessary rebuilds, better scroll position preservation, improved form UX

### Optimistic UI Bug Fix — Honest Timer Pattern
- **Decision**: Remove optimistic UI from resend email verification
- **Motivation**: The previous pattern started the 30-second timer immediately (before API response), then reverted on failure. This created a jarring UX where the timer would appear, then disappear with an error.
- **Implementation**: The 30-second timer in `EmailVerificationProvider` now only starts AFTER a successful API response
- **Benefits**: Honest UX, no jarring timer reversals, simpler state management

### Clean Architecture Boundary Enforcement
- **Decision**: Remove direct data source instantiation from presentation layer
- **Motivation**: `AuthProvider` was directly creating `AuthRemoteDataSource(http.Client())` for token refresh, violating Clean Architecture boundaries
- **Implementation**: Created `RefreshTokenUseCase` that delegates to `AuthRepository.refreshToken()`. Added `refreshToken()` to the `AuthRepository` interface with `RefreshTokenResult` return type.
- **Benefits**: Full Clean Architecture compliance, testable token refresh flow

### Global Base Classes — Shared RemoteDataSource & Repository
- **Decision**: Extract shared HTTP and error-handling logic into global base classes under [`global/core/data/`](lib/global/core/data/)
- **Motivation**: Both `AuthRemoteDataSourceImpl` and `StudentRemoteDataSource` had identical HTTP request patterns (try-catch-log, JSON parsing, timeout, error handling). Similarly, `AuthRepositoryImpl` and `StudentRepositoryImpl` duplicated the same `try { return Right(...); } on Failure catch(e) { return Left(e); } catch(e) { return Left(ServerFailure(...)); }` pattern.
- **Implementation**:
  - [`BaseRemoteDataSource`](lib/global/core/data/base_remote_data_source.dart) — Shared class with public `get()`, `post()`, `put()`, and `extractData()` methods. All data sources extend this base class instead of duplicating HTTP logic.
  - [`BaseRepository`](lib/global/core/data/base_repository.dart) — Shared mixin with `safeCall<T>()` method. All repository implementations use `with BaseRepository` for consistent error handling.
- **Critical Dart Discovery**: Dart's `_` prefix makes methods **library-private (file-scoped)**, NOT class-private. Previous `_post()`/`_safeCall()` could not be used from other files via `extends` or `with`. All renamed to public methods (`post()`, `safeCall()`, etc.).
- **Benefits**: ~100 lines of code eliminated, consistent error handling across features, single point of change for HTTP logic

### Serialization Mappers — Separating Domain from Serialization
- **Decision**: Extract JSON serialization logic from domain use cases into data-layer mappers
- **Motivation**: `RegisterUseCase` contained `_paramsToJson()` and `UpdateProfileUseCase` contained `toJson()`, placing serialization concerns (a data-layer responsibility) inside the domain layer, violating Clean Architecture.
- **Implementation**:
  - [`register_params_mapper.dart`](lib/features/auth/data/mappers/register_params_mapper.dart) — Contains `registerParamsToJson(RegisterParams)` function. Called by `AuthRepositoryImpl` to serialize before API calls.
  - [`update_profile_params_mapper.dart`](lib/features/auth/data/mappers/update_profile_params_mapper.dart) — Contains `updateProfileParamsToJson(UpdateProfileParams)` function. Called by `StudentRepositoryImpl` to serialize before API calls.
- **Repository Signature Change**: `AuthRepository.register()` changed from `register(Map<String, dynamic>)` to `register(RegisterParams params)`. `StudentRepository.updateProfile()` changed from `updateProfile(Map<String, dynamic>)` to `updateProfile(UpdateProfileParams params)`. This means the domain layer now works exclusively with typed objects — raw JSON Maps never leak beyond the data layer.
- **Benefits**: Domain layer has zero serialization logic, typed parameters throughout, cleaner Clean Architecture boundaries

### GoogleSignInService & TokenService — Eliminating Presentation Layer SDK Imports
- **Decision**: Wrap `google_sign_in` and `flutter_secure_storage` SDKs in service classes to prevent direct presentation-layer imports
- **Motivation**: `AuthProvider` directly imported `google_sign_in` and `flutter_secure_storage`, and `RegisterPage` directly imported `SharedPreferences`. This violated Clean Architecture by coupling the presentation layer to infrastructure SDKs.
- **Implementation**:
  - [`GoogleSignInService`](lib/features/auth/data/services/google_sign_in_service.dart) — Encapsulates `GoogleSignIn` SDK logic in the auth data layer. `AuthProvider` now injects this service via DI instead of importing `google_sign_in` directly.
  - [`TokenService`](lib/global/core/services/token_service.dart) — Wraps `SecureStorage` (which wraps `flutter_secure_storage`) under `global/core/services/`. Injected into `AuthProvider`, `EmailVerificationProvider`, and `StudentRemoteDataSource`. Presentation layer no longer imports any secure storage package.
- **DI Pattern**: `TokenService` and `GoogleSignInService` are registered as simple `Provider<T>()` (external dependencies), while data sources use `ProxyProvider`/`ProxyProvider2` to receive them. This follows the 4-tier registration hierarchy.
- **Benefits**: Presentation layer has zero infrastructure imports, easier testing (services can be mocked), cleaner architecture boundaries

### Dead Code Removal — UserProfileEntity Cleanup
- **Decision**: Remove 194 lines of commented-out dead code from [`UserProfileEntity`](lib/features/profile/student/domain/entities/user_profile_entity.dart)
- **Motivation**: The file contained massive commented-out blocks of old legacy classes (Autogenerated, Data, Profile, Videos, Courses) that were never used. These were ~30% of the file's total content and caused confusion during navigation.
- **Benefits**: Cleaner entity file, reduced cognitive load, no misleading dead code

### Repository Serialization — Mapper Integration in Data Layer
- **Decision**: `AuthRepositoryImpl` and `StudentRepositoryImpl` now call mapper functions before passing data to data sources
- **Implementation**:
  - `AuthRepositoryImpl.register()` calls `registerParamsToJson(params)` and passes the resulting `Map<String, dynamic>` to `AuthRemoteDataSource.register()`
  - `StudentRepositoryImpl.updateProfile()` calls `updateProfileParamsToJson(params)` and passes the result to `StudentRemoteDataSource.updateProfile()`
- **Motivation**: Previously, raw serialization was either in the domain layer or the presentation layer. Now, serialization happens in the data layer where it belongs.
- **Benefits**: Clear responsibility separation, domain entities remain pure Dart objects without serialization concerns

### 4-Tier Dependency Injection Pattern
- **Decision**: Adopt a structured 4-tier DI registration hierarchy in [`provider_setup.dart`](lib/global/core/di/provider_setup.dart)
- **Tiers**:
  1. **External Dependencies** — Registered with `Provider<T>(() => ...)`. Includes `http.Client`, `TokenService`, `GoogleSignInService`
  2. **Data Sources** — Registered with `ProxyProvider<T, DataSource>()` or `ProxyProvider2<A, B, DataSource>()`. Receives external deps. Includes `AuthRemoteDataSource`, `StudentRemoteDataSource`
  3. **Repositories & Use Cases** — Registered with `ProxyProvider<T, Interface>()`. Receives data sources. Includes `AuthRepository`, `StudentRepository`, all use cases
  4. **UI Providers** — Registered with `ChangeNotifierProvider<T>()`. Receives use cases/services. Includes `AuthProvider`, `EmailVerificationProvider`, `PasswordResetProvider`
- **ProxyProvider2 Usage**: `StudentRemoteDataSource` needs both `http.Client` and `TokenService`, requiring `ProxyProvider2<http.Client, TokenService, StudentRemoteDataSource>` instead of the standard `ProxyProvider`.
- **Benefits**: Clear dependency chain, prevents circular dependencies, easy to swap implementations

### AuthRepository Dead Method Removal
- **Decision**: Remove `getCurrentUser()` from `AuthRepository` interface
- **Motivation**: The method was declared in the abstract interface but never implemented in `AuthRepositoryImpl` and never called anywhere in the codebase. It was dead code in the contract.
- **Benefits**: Cleaner interface, no misleading abstract methods

### Completed Tasks Update
- [x] **Clean Architecture Refactoring**: Extracted shared `BaseRemoteDataSource` and `BaseRepository` to `global/core/data/`. Created `TokenService` wrapper. Created `GoogleSignInService` in data layer. Extracted serialization to `mappers/`. Removed dead code from `UserProfileEntity`. Fixed AuthRepository/StudentRepository to use typed params. Applied 4-tier DI pattern. Removed all presentation-layer infrastructure imports. `flutter analyze` passes with 0 errors, 0 warnings.

### Smart Email Registration Error Handling
- **Decision**: Move email already registered errors from toast messages to field-level validation
- **Implementation**:
  - Added conditional error state management in `_RegistrationFormState`
  - Implemented auto-focus on email field when registration fails
  - Added conditional "Already have an account? Log in" button that only appears when email error is present
  - Used SharedPreferences caching with correct key `'registered_email'` for seamless login page navigation
- **Benefits**: Improved UX with contextual error display and seamless navigation flow

### Intelligent Name Formatting System
- **Decision**: Implement real-time name capitalization while preserving user preferences
- **Implementation**:
  - Added `onChanged` parameter to `CustomTextField` widget
  - Created smart capitalization logic that only affects first letter of each word
  - Preserved user's original casing for remaining letters (e.g., "jOhN" → "JOhN")
  - Maintained cursor position during formatting to prevent UX disruption
- **Benefits**: Professional name presentation without forcing full uppercase on users

### Enhanced Form UX Architecture
- **Decision**: Implement focus management and validation optimizations
- **Implementation**:
  - Added `GestureDetector` with `FocusScope.of(context).unfocus()` for keyboard dismissal
  - Removed gender field validator to prevent red border on register button tap
  - Updated phone number format to "01XXXXXXXXX" with "+88" prefix
  - Added `AutovalidateMode.onUserInteraction` for real-time validation feedback
- **Benefits**: Smoother form interaction and reduced validation friction

### Font Management Refactoring
- **Decision**: Centralize font management to eliminate redundancy
- **Implementation**:
  - Removed manual `GoogleFonts.urbanist` calls from all widget and page files
  - Relied on global theme configuration in `app_theme.dart` for consistent font usage
  - Maintained Urbanist font application across the entire app
- **Benefits**: Cleaner codebase, easier maintenance, and consistent typography

## 📋 Pending Roadmap
- [ ] **AuthInterceptor**: Add an `AuthInterceptor` to automatically attach tokens to headers for protected routes.
- [ ] **Feature**: Dashboard / Course Listing (Design and Implementation).
- [ ] **Profile**: User profile management and avatar upload.
- [ ] **Course Details**: Individual course viewing and enrollment.
- [ ] **Video Player**: Integration for course content playback.
- [ ] **Notifications**: Push notification system for course updates.
