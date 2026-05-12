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
- **State Management:** Provider
- **Dependency Injection:** Manual DI (via `ProviderSetup`)
- **Functional Programming:** Dartz (for `Either` types)
- **Data Handling:** Equatable, Shared Preferences, HTTP, flutter_secure_storage
- **Logging:** logger package for API request/response visibility
- **UI Notifications:** fluttertoast for centralized toast messages

## Directory Structure
- `lib/`: Main source code
    - `features/`: Feature-based modules
        - `auth/`: Authentication module (Login, Signup)
            - `data/`: Data sources, models, and repository implementations
            - `domain/`: Entities, repository interfaces, and use cases
            - `presentation/`: UI pages, providers (state), and widgets
        - `home/`: Home screen and related features
        - `splash/`: Initial splash screen logic
    - `global/`: Shared components across the app
        - `core/`: Core utilities and base classes
            - `constants/`: App constants (strings, colors, etc.)
            - `di/`: Dependency injection setup (`provider_setup.dart`)
            - `error/`: Failure and Exception handling
            - `routes/`: Navigation routing (`app_routes.dart`)
            - `theme/`: App styling (`app_theme.dart`)
            - `usecase/`: Base UseCase interface
- `assets/`: Static assets like images and fonts

## Key Components
- **Main Entry Point:** `@/lib/main.dart`
- **Routing:** Managed in `@/lib/global/core/routes/app_routes.dart`
- **Theme:** Defined in `@/lib/global/core/theme/app_theme.dart`
- **Provider Setup:** Centralized in `@/lib/global/core/di/provider_setup.dart`

## Authentication Lifecycle
1. **Registration:** `POST /auth/register` -> Collects user details (Name, Username, Email, DOB, Password, Phone (optional), Gender, Role). Phone field is truly optional (omitted from payload if empty).
2. **Email Verification:** `POST /auth/verify-email` -> Validates 6-digit OTP and returns tokens. Handled by `VerificationPage`.
3. **Resend Verification:** `POST /auth/resend-email-verification` -> Triggers new OTP with 30-second cooldown. Uses Optimistic UI pattern.
4. **Login:** `POST /auth/login` -> Authenticates user and returns tokens. Handles 401 unverified redirect to verification.
5. **Token Refresh:** `POST /auth/refresh` -> Swaps old refresh token for new pair. Used in Splash auto-login.
6. **Forgot Password:** `POST /auth/forgot-password` -> Triggers reset code via email.
7. **Verify Reset OTP:** `POST /auth/verify-reset-otp` -> Validates code for password reset. Handled by `ResetVerificationPage`.
8. **Reset Password:** `POST /auth/reset-password` -> Sets new password.
9. **Logout:** `POST /auth/logout` -> Invalidates session and clears SecureStorage.

**Base URL:** `http://108.181.195.154:3000/api/v1/` (Do not change without explicit request)
**Timeouts:** 30 seconds for all endpoints for reliability.

## Key Logic implementations
- **Logging System:** 
  - Centralized in `@/lib/global/core/services/logger_service.dart`.
  - Uses `logger` package for pretty-printing API Requests/Responses in the debug console.
  - Automatically captures Request Methods, URLs, Payloads, Status Codes, and Response Bodies.

- **Email Auto-Fill (Expert Implementation):**
  - **Persistence**: Email is cached in `SharedPreferences` during registration using key `'registered_email'`.
  - **State Sharing**: `PasswordSuccessPage` retrieves email from `AuthProvider` or route arguments and passes to `LoginPage`.
  - **Auto-Fill Logic**: `LoginPage` checks both persistent cache and route arguments in `initState` to populate email field.
  - **Coverage**: Works for both verified users (after registration) and unverified users (after login attempt).
  - **Reliability**: Persists even after app restart due to SharedPreferences.

- **Centralized Toast Handling:**
  - All success/error toasts are managed by `AuthProvider` for consistent UX.
  - UI pages do not make direct toast calls to prevent duplicate notifications.
  - Technical errors are logged for developers while friendly messages are shown to users.

- **Optimistic UI Pattern:**
  - Used in resend email verification to provide immediate feedback.
  - Shows success toast and starts timer before API response returns.
  - Self-healing: If background request fails, reverts timer and shows error.

- **Smart Email Registration Error Handling:**
  - **Field-Level Validation**: Email already registered errors appear under email field, not as toast messages.
  - **Auto-Focus**: Email field gets focused when registration fails due to existing email.
  - **Conditional Login Button**: "Already have an account? Log in" button only appears when email error is present.
  - **Seamless Navigation**: Clicking the login button caches email and navigates to login page with pre-filled email.

- **Intelligent Name Formatting:**
  - **Auto-Capitalization**: Name field automatically capitalizes first letter of each word.
  - **User Preference**: Preserves user's original casing for rest of letters (e.g., "jOhN" → "JOhN").
  - **Real-Time Formatting**: Applies formatting as user types with cursor position preservation.
  - **Smart Logic**: Handles edge cases like single-letter words and empty spaces.

- **Enhanced Form UX:**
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
- **Timer**: 30-second countdown for resending the code.
- **Optimistic UI**: Shows success toast and starts timer immediately before API response returns for perceived performance.
- **Auto-Login**: After successful verification, the app receives tokens and logs the user in automatically.
- **Security**: Tokens are always cleared locally during logout or failed refresh.
- **UI/UX**: 
  - **Toast Notifications**: Uses `ToastService` with `fluttertoast` for user-friendly error mapping (hides technical dev errors).
  - **Country Code**: Phone number field uses `+880` prefix.
  - **Responsiveness**: All forms use `SingleChildScrollView`.
  - **Centralized Feedback**: All toasts are managed by `AuthProvider` to prevent duplicate notifications.

## Project Map & Component Tracking

### Authentication Module (`lib/features/auth/`)
- **Presentation (Pages):**
    - `@/lib/features/auth/presentation/pages/login_page.dart`: Login UI & Validation. Includes email auto-fill logic.
    - `@/lib/features/auth/presentation/pages/register_page.dart`: Registration Form. Phone field is optional (omitted from payload if empty).
    - `@/lib/features/auth/presentation/pages/forgot_password_page.dart`: Email recovery.
    - `@/lib/features/auth/presentation/pages/verification_page.dart`: Registration email verification.
    - `@/lib/features/auth/presentation/pages/reset_verification_page.dart`: Password reset OTP verification.
    - `@/lib/features/auth/presentation/pages/set_new_password_page.dart`: Password reset.
    - `@/lib/features/auth/presentation/pages/password_success_page.dart`: Reusable dynamic success page. Passes email to login page.
- **Business Logic:**
    - `@/lib/features/auth/presentation/providers/auth_provider.dart`: State management for all auth flows. Handles all toast notifications centrally.
    - `@/lib/features/auth/domain/usecases/login_usecase.dart`: Login business rule.
    - `@/lib/features/auth/domain/usecases/register_usecase.dart`: Signup business rule. Phone parameter is optional (`String?`).
- **Data Handling:**
    - `@/lib/features/auth/data/datasources/auth_remote_data_source.dart`: API calls with logging and 30-second timeouts.
    - `@/lib/features/auth/data/models/user_model.dart`: User data mapping. Phone field can be null.
    - `@/lib/features/auth/data/repositories/auth_repository_impl.dart`: Repository implementation.**

## Coding Standards
- **Validation:** Real-world, user-friendly error messages with specific hints.
- **Architecture:** Strict adherence to Clean Architecture (lib/features/x/...).
- **State Management:** All state changes go through Providers, not directly in UI.
- **Error Handling:** Technical errors logged for developers, friendly messages shown to users via ToastService.
- **API Timeouts:** 30 seconds for all endpoints for reliability.
- **Logging:** All API calls logged via AppLogger for visibility.
- **Toast Handling:** Centralized in AuthProvider to prevent duplicate notifications.

## Setup and Run
1. Ensure Flutter SDK is installed.
2. Run `flutter pub get` to install dependencies.
3. Use `flutter run` to launch the application.

---
*This file serves as a quick reference and is updated after every change.*
