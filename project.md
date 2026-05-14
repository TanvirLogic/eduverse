# EdTech Project Documentation

## Project Role & Workflow
- **Senior Flutter Engineer (AI):** Responsible for architectural decisions, state management, logic implementation, and API integration.
- **UI Developer (User):** Responsible for UI design and layout preferences.
- **Workflow:** Every change (by AI or User) must be documented here immediately to maintain an accurate project map.

## Project Overview
This is a Flutter-based EdTech application designed with a **Clean Architecture** approach. It focuses on modularity, testability, and scalability.

## Tech Stack
- **Framework:** Flutter
- **Language:** Dart
- **State Management:** Provider (3 focused providers: `AuthProvider`, `EmailVerificationProvider`, `PasswordResetProvider`)
- **Dependency Injection:** Manual DI (via `ProviderSetup` with `ProxyProvider`)
- **Functional Programming:** Dartz (for `Either` types)
- **Data Handling:** Equatable, Shared Preferences, HTTP, flutter_secure_storage
- **Logging:** logger package for API request/response visibility
- **UI Notifications:** fluttertoast for centralized toast messages
- **Authentication:** google_sign_in for Google OAuth

## Directory Structure
- `lib/`: Main source code
    - `features/`: Feature-based modules
        - `auth/`: Authentication module (Login, Signup, Password Recovery)
            - `data/`: Data sources, models, and repository implementations
            - `domain/`: Entities, repository interfaces, and use cases
            - `presentation/`: UI pages, providers (state), and widgets
        - `home/`: Home screen and related features
        - `splash/`: Initial splash screen logic
    - `global/`: Shared components across the app
        - `core/`: Core utilities and base classes
            - `config/`: Centralized environment configuration (`app_config.dart`)
            - `constants/`: App constants (strings, colors, etc.)
            - `di/`: Dependency injection setup (`provider_setup.dart`)
            - `error/`: Failure and Exception handling
            - `routes/`: Navigation routing (`app_routes.dart`)
            - `theme/`: App styling (`app_theme.dart`)
            - `usecase/`: Base UseCase interface
- `assets/`: Static assets like images and fonts

## Key Components
- **Main Entry Point:** [`lib/main.dart`](lib/main.dart)
- **Routing:** Managed in [`lib/global/core/routes/app_routes.dart`](lib/global/core/routes/app_routes.dart)
- **Theme:** Defined in [`lib/global/core/theme/app_theme.dart`](lib/global/core/theme/app_theme.dart)
- **Provider Setup:** Centralized in [`lib/global/core/di/provider_setup.dart`](lib/global/core/di/provider_setup.dart)
- **App Config:** Centralized in [`lib/global/core/config/app_config.dart`](lib/global/core/config/app_config.dart)

## Authentication Lifecycle
1. **Registration:** `POST /auth/register` -> Collects user details (Name, Username, Email, DOB, Password, Phone (optional), Gender, Role). Phone field is truly optional (omitted from payload if empty).
2. **Email Verification:** `POST /auth/verify-email` -> Validates 6-digit OTP and returns tokens. Handled by `VerificationPage` using `EmailVerificationProvider`.
3. **Resend Verification:** `POST /auth/resend-email-verification` -> Triggers new OTP with 30-second cooldown. Timer starts only after successful API response (honest UX pattern).
4. **Login:** `POST /auth/login` -> Authenticates user and returns tokens. Handles 401 unverified redirect to verification.
5. **Token Refresh:** `POST /auth/refresh` -> Swaps old refresh token for new pair. Used in Splash auto-login. Goes through `RefreshTokenUseCase` -> `AuthRepository`.
6. **Forgot Password:** `POST /auth/forgot-password` -> Triggers reset code via email. Managed by `PasswordResetProvider`.
7. **Verify Reset OTP:** `POST /auth/verify-reset-otp` -> Validates code for password reset. Handled by `ResetVerificationPage` using `PasswordResetProvider`.
8. **Reset Password:** `POST /auth/reset-password` -> Sets new password. Managed by `PasswordResetProvider`.
9. **Google Sign-In:** `POST /auth/google` -> Authenticates via Google ID token with role selection. Request body: `{ "idToken": "...", "role": "STUDENT" }`. Returns user data and tokens on success.
10. **Logout:** `POST /auth/logout` -> Invalidates session and clears SecureStorage.

**Base URL:** `http://108.181.195.154:3000/api/v1/` (configured in `AppConfig.baseUrl` — do not change without explicit request)
**Timeouts:** 30 seconds for all endpoints (configured via `AppConfig.requestTimeout`).

## Key Logic Implementations

### Logging System
- Centralized in [`lib/global/core/services/logger_service.dart`](lib/global/core/services/logger_service.dart).
- Uses `logger` package for pretty-printing API Requests/Responses in the debug console.
- Automatically captures Request Methods, URLs, Payloads, Status Codes, and Response Bodies.

### Email Auto-Fill (Expert Implementation)
- **Persistence**: Email is cached in `SharedPreferences` during registration using key `'registered_email'`.
- **State Sharing**: `PasswordSuccessPage` retrieves email from `AuthProvider` or route arguments and passes to `LoginPage`.
- **Auto-Fill Logic**: `LoginPage` checks both persistent cache and route arguments in `initState` to populate email field.
- **Coverage**: Works for both verified users (after registration) and unverified users (after login attempt).
- **Reliability**: Persists even after app restart due to SharedPreferences.

### Centralized Toast Handling
- All success/error toasts are managed by providers for consistent UX.
- UI pages do not make direct toast calls to prevent duplicate notifications.
- Technical errors are logged for developers while friendly messages are shown to users.

### Provider Architecture (3 Focused Providers)
- **`AuthProvider`** — Handles login, register, logout, Google sign-in, token refresh, password visibility toggle. Injected with: `LoginUseCase`, `RegisterUseCase`, `LogoutUseCase`, `SignInWithGoogleUseCase`, `RefreshTokenUseCase`.
- **`EmailVerificationProvider`** — Handles email verification and resend with 30-second cooldown timer. Injected with: `VerifyEmailUseCase`, `ResendEmailVerificationUseCase`.
- **`PasswordResetProvider`** — Handles forgot password, verify reset OTP, and reset password flows. Injected with: `ForgotPasswordUseCase`, `VerifyResetOtpUseCase`, `ResetPasswordUseCase`.
- **Benefits**: Single responsibility, easier testing, better code navigation, reduced cognitive load.

### Consumer-Based Rebuild Optimization
- `_LoginForm` uses `Consumer<AuthProvider>` for the password field (depends on `isPasswordObscure`) and login button (depends on `isLoginLoading`).
- Email field is outside any Consumer since it doesn't depend on provider state.
- `_GoogleButton` uses `Consumer<AuthProvider>` to avoid full-page rebuilds.
- **Benefits**: Reduced unnecessary rebuilds, better scroll position preservation.

### Input Validation in Use Cases
- All 9 use cases validate inputs before making API calls.
- Invalid inputs return `Left(ValidationFailure(...))` with user-friendly messages.
- Validated fields include: empty email, invalid email format, empty password, short password, empty name, empty OTP code, etc.

### Data Source Helpers
- `_post()` — Shared POST request logic with logging, timeout, and error handling.
- `_extractData()` — Parses the `success`/`data` API envelope consistently.
- All 9 endpoints use these helpers, eliminating ~100 lines of duplicated code.

### Repository Helper
- `_safeCall<T>()` — Wraps try/catch with `Left(ServerFailure(...))` fallback.
- All repository methods are concise one-liners delegating to `_safeCall`.

### Smart Email Registration Error Handling
- **Field-Level Validation**: Email already registered errors appear under email field, not as toast messages.
- **Auto-Focus**: Email field gets focused when registration fails due to existing email.
- **Conditional Login Button**: "Already have an account? Log in" button only appears when email error is present.
- **Seamless Navigation**: Clicking the login button caches email and navigates to login page with pre-filled email.

### Intelligent Name Formatting
- **Auto-Capitalization**: Name field automatically capitalizes first letter of each word.
- **User Preference**: Preserves user's original casing for rest of letters (e.g., "jOhN" → "JOhN").
- **Real-Time Formatting**: Applies formatting as user types with cursor position preservation.
- **Smart Logic**: Handles edge cases like single-letter words and empty spaces.

### Enhanced Form UX
- **Focus Management**: Tapping outside text fields dismisses keyboard and removes focus.
- **Gender Field Optimization**: Removed validation to prevent red border on register button tap.
- **Phone Number Format**: Updated hint to "01XXXXXXXXX" with "+88" country code prefix.
- **Auto-Validation**: TextFields use `AutovalidateMode.onUserInteraction` for real-time feedback.

### Registration Flow
- **Fields**: Full Name (auto-capitalized), Username, Email, Phone (optional - omitted from payload if empty), DOB (Calendar), Gender (Dropdown: Male/Female), Role (Student/Mentor).
- **Endpoint**: `POST /auth/register`
- **Response Handling**:
  - Success: Checks for `success: true` and proceeds to email verification.
  - Failure: Email already registered errors appear as field validation (not toast), other errors show as toast messages.
- **Smart Error Handling**:
  - Email registration errors trigger field-level validation with auto-focus
  - Conditional login button appears for seamless navigation to login page
- **Verification**: After registration, the user is navigated to the Email Verification page.
- **Email Auto-Fill**: Registered email is persisted in `SharedPreferences` for auto-fill on login page.

### Email Verification Flow
- **Fields**: 6-digit OTP code.
- **Endpoint**: `POST /auth/verify-email`
- **Resend Endpoint**: `POST /auth/resend-email-verification` (Sends `{ "email": "..." }`)
- **Timer**: 30-second countdown for resending the code. Timer starts only after successful API response.
- **Auto-Login**: After successful verification, the app receives tokens and logs the user in automatically.
- **Security**: Tokens are always cleared locally during logout or failed refresh.
- **UI/UX**:
  - **Toast Notifications**: Uses `ToastService` with `fluttertoast` for user-friendly error mapping (hides technical dev errors).
  - **Country Code**: Phone number field uses `+880` prefix.
  - **Responsiveness**: All forms use `SingleChildScrollView`.
  - **Centralized Feedback**: All toasts are managed by providers to prevent duplicate notifications.

## Project Map & Component Tracking

### Google Sign-In Implementation
- **Endpoint**: `POST /auth/google`
- **Request Body**: `{ "idToken": "...", "role": "STUDENT" }` — sends the Google ID token and user role
- **Response**: Standard API response with user data, accessToken, and refreshToken on success
- **Error Handling**: Invalid Google tokens return 401 with "Invalid Google token" message
- **Flow**: User taps "Login with Google" → Google Sign-In sheet appears → ID token retrieved → API call with `idToken` + `role` → tokens saved to SecureStorage → navigated to home
- **Role**: Defaults to `STUDENT`, can be overridden via `signInWithGoogle(role: 'MENTOR')`
- **Dependencies**: Uses `google_sign_in` package for native Google authentication

### Authentication Module (`lib/features/auth/`)
- **Presentation (Pages):**
    - [`login_page.dart`](lib/features/auth/presentation/pages/login_page.dart): Login UI & Validation. Includes email auto-fill logic and `Consumer<AuthProvider>` for targeted rebuilds.
    - [`register_page.dart`](lib/features/auth/presentation/pages/register_page.dart): Registration Form. Phone field is optional (omitted from payload if empty).
    - [`forgot_password_page.dart`](lib/features/auth/presentation/pages/forgot_password_page.dart): Email recovery. Uses `PasswordResetProvider`.
    - [`verification_page.dart`](lib/features/auth/presentation/pages/verification_page.dart): Registration email verification. Uses `EmailVerificationProvider`.
    - [`reset_verification_page.dart`](lib/features/auth/presentation/pages/reset_verification_page.dart): Password reset OTP verification. Uses `PasswordResetProvider`.
    - [`set_new_password_page.dart`](lib/features/auth/presentation/pages/set_new_password_page.dart): Password reset. Uses `PasswordResetProvider`.
    - [`password_success_page.dart`](lib/features/auth/presentation/pages/password_success_page.dart): Reusable dynamic success page. Passes email to login page.
- **Business Logic (Providers):**
    - [`auth_provider.dart`](lib/features/auth/presentation/providers/auth_provider.dart): State management for login, register, logout, Google sign-in, token refresh. Handles all toast notifications centrally.
    - [`email_verification_provider.dart`](lib/features/auth/presentation/providers/email_verification_provider.dart): State management for email verification and resend with 30-second cooldown timer.
    - [`password_reset_provider.dart`](lib/features/auth/presentation/providers/password_reset_provider.dart): State management for forgot password, verify reset OTP, and reset password flows.
- **Business Logic (Use Cases):**
    - [`login_usecase.dart`](lib/features/auth/domain/usecases/login_usecase.dart): Login business rule with input validation.
    - [`register_usecase.dart`](lib/features/auth/domain/usecases/register_usecase.dart): Signup business rule. Phone parameter is optional (`String?`). Includes input validation.
    - [`verify_email_usecase.dart`](lib/features/auth/domain/usecases/verify_email_usecase.dart): Email verification with input validation.
    - [`resend_email_verification_usecase.dart`](lib/features/auth/domain/usecases/resend_email_verification_usecase.dart): Resend verification code with input validation.
    - [`forgot_password_usecase.dart`](lib/features/auth/domain/usecases/forgot_password_usecase.dart): Forgot password with input validation.
    - [`verify_reset_otp_usecase.dart`](lib/features/auth/domain/usecases/verify_reset_otp_usecase.dart): Verify reset OTP with input validation.
    - [`reset_password_usecase.dart`](lib/features/auth/domain/usecases/reset_password_usecase.dart): Reset password with input validation.
    - [`sign_in_with_google_usecase.dart`](lib/features/auth/domain/usecases/sign_in_with_google_usecase.dart): Google sign-in with input validation.
    - [`logout_usecase.dart`](lib/features/auth/domain/usecases/logout_usecase.dart): Logout use case.
    - [`refresh_token_usecase.dart`](lib/features/auth/domain/usecases/refresh_token_usecase.dart): Token refresh use case (Clean Architecture compliant).
- **Data Handling:**
    - [`auth_remote_data_source.dart`](lib/features/auth/data/datasources/auth_remote_data_source.dart): API calls with `_post()` and `_extractData()` helpers, logging, and 30-second timeouts.
    - [`user_model.dart`](lib/features/auth/data/models/user_model.dart): User data mapping. Phone field can be null.
    - [`auth_repository_impl.dart`](lib/features/auth/data/repositories/auth_repository_impl.dart): Repository implementation with `_safeCall<T>()` helper.

## Coding Standards
- **Validation:** Real-world, user-friendly error messages with specific hints. Input validation in use cases returns `ValidationFailure`.
- **Architecture:** Strict adherence to Clean Architecture (`lib/features/x/...`). No direct data source access from presentation layer.
- **State Management:** All state changes go through Providers, not directly in UI. Three focused providers for single responsibility.
- **Error Handling:** Technical errors logged for developers, friendly messages shown to users via ToastService. `Failure` extends `Equatable` for value equality.
- **API Timeouts:** 30 seconds for all endpoints (configured via `AppConfig.requestTimeout`).
- **Logging:** All API calls logged via AppLogger for visibility.
- **Toast Handling:** Centralized in providers to prevent duplicate notifications.
- **Configuration:** All environment-specific values centralized in `AppConfig`.
- **Rebuild Optimization:** Use `Consumer<Provider>` for targeted widget rebuilds instead of `Provider.of()`.

## Setup and Run
1. Ensure Flutter SDK is installed.
2. Run `flutter pub get` to install dependencies.
3. Use `flutter run` to launch the application.

---
*This file serves as a quick reference and is updated after every change.*
