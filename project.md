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
- **Data Handling:** Equatable, Shared Preferences, HTTP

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
1. **Registration:** `auth/register` (POST) -> `userId` in `data`.
2. **Email Verification:** `auth/verify-email` (POST) -> Tokens in `data`. Handled by `VerificationPage`.
3. **Login:** `auth/login` (POST) -> User & Tokens in `data`. Handles 401 unverified redirect.
4. **Token Refresh:** `auth/refresh` (POST) -> New tokens in `data`. Used in Splash auto-login.
5. **Forgot Password:** `auth/forgot-password` (POST) -> Triggers reset code.
6. **Verify Reset OTP:** `auth/verify-reset-otp` (POST) -> Validates code for reset. Handled by `ResetVerificationPage`.
7. **Reset Password:** `auth/reset-password` (POST) -> Sets new password.
8. **Logout:** `auth/logout` (POST) -> Invalidate session & clears SecureStorage.

## Key Logic implementations
- **Logging System:** 
  - Centralized in `@/lib/global/core/services/logger_service.dart`.
  - Uses `logger` package for pretty-printing API Requests/Responses in the debug console.
  - Automatically captures Request Methods, URLs, Payloads, Status Codes, and Response Bodies.

### Registration Flow
- **Fields**: First Name, Last Name, Username, Email, Phone (optional), DOB (Calendar), Gender (Dropdown), Role (Student/Mentor).
- **Endpoint**: `POST /auth/register`
- **Response Handling**:
  - Success: Checks for `success: true` and proceeds to email verification.
  - Failure: Parses specific validation errors (e.g., "Email already registered") from the `errors` object and shows them as toasts.
- **Verification**: After registration, the user is navigated to the Email Verification page.

### Email Verification Flow
- **Fields**: 6-digit OTP code.
- **Endpoint**: `POST /auth/verify-email`
- **Resend Endpoint**: `POST /auth/resend-email-verification` (Sends `{ "email": "..." }`)
- **Timer**: 30-second countdown for resending the code.
- **Auto-Login**: After successful verification, the app receives tokens and logs the user in automatically.
- **Security:** Tokens are always cleared locally during logout or failed refresh.
- **UI/UX:** 
  - **Toast Notifications:** Uses `ToastService` with `fluttertoast` for user-friendly error mapping (hides technical dev errors).
  - **Country Code:** Phone number field uses `+880` prefix.
  - **Responsiveness:** All forms use `SingleChildScrollView`.

## Project Map & Component Tracking

### Authentication Module (`lib/features/auth/`)
- **Presentation (Pages):**
    - `@/lib/features/auth/presentation/pages/login_page.dart`: Login UI & Validation.
    - `@/lib/features/auth/presentation/pages/register_page.dart`: Registration Form.
    - `@/lib/features/auth/presentation/pages/forgot_password_page.dart`: Email recovery.
    - `@/lib/features/auth/presentation/pages/verification_page.dart`: Registration email verification.
    - `@/lib/features/auth/presentation/pages/reset_verification_page.dart`: Password reset OTP verification.
    - `@/lib/features/auth/presentation/pages/set_new_password_page.dart`: Password reset.
    - `@/lib/features/auth/presentation/pages/password_success_page.dart`: Reusable dynamic success page.
- **Business Logic:**
    - `@/lib/features/auth/presentation/providers/auth_provider.dart`: State management for all auth flows.
    - `@/lib/features/auth/domain/usecases/login_usecase.dart`: Login business rule.
    - `@/lib/features/auth/domain/usecases/register_usecase.dart`: Signup business rule.
- **Data Handling:**

## Coding Standards
- **Validation:** Real-world, user-friendly error messages with specific hints.
- **Architecture:** Strict adherence to Clean Architecture (lib/features/x/...).

## Setup and Run
1. Ensure Flutter SDK is installed.
2. Run `flutter pub get` to install dependencies.
3. Use `flutter run` to launch the application.

---
*This file serves as a quick reference and is updated after every change.*
