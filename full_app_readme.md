# Eduverse - Modern EdTech Platform

Eduverse is a production-grade Flutter application built with **Clean Architecture** and **Provider** state management. It features a complete authentication ecosystem, secure session management, and a robust networking layer.

## 🚀 Architecture Overview (Clean Architecture)

The project follows a feature-first Clean Architecture approach, ensuring separation of concerns and testability.

### 📁 Directory Structure
- `lib/features/`: Contains feature-specific logic.
  - `auth/`: Complete authentication flow.
    - `data/`: Data sources (API), Models (JSON mapping), Repositories implementation.
    - `domain/`: Entities (Business objects), Repositories interface, UseCases (Business rules).
    - `presentation/`: UI Pages, Widgets, and Providers (State).
- `lib/global/`: Shared resources across the app.
  - `core/`: Constants, Config, Failures, Services (Storage, API), Routing, and Theme.
  - `di/`: Dependency Injection setup using `ProxyProvider`.

## 🔐 Authentication Ecosystem

Eduverse implements a state-of-the-art authentication lifecycle:

### 1. Registration & Verification
- **Sign Up:** Collects user details with intelligent form handling (Full Name auto-capitalized, Username, Email, Phone optional, DOB calendar, Gender dropdown, Role selection).
- **Smart Name Formatting:** Name field automatically capitalizes first letter of each word while preserving user's original casing for remaining letters.
- **Phone Field:** Truly optional. If the user leaves the phone field empty, it is completely omitted from the API payload (not sent as empty string or null).
- **Advanced Email Error Handling:**
  - Email already registered errors appear as field validation (not toast messages)
  - Auto-focus on email field when registration fails due to existing email
  - Conditional "Already have an account? Log in" button appears only when email error is present
  - Seamless navigation to login page with pre-filled email using SharedPreferences caching
- **OTP Verification:**
  - `VerificationPage`: Dedicated to Registration Email Verification (`POST /auth/verify-email`). Uses `EmailVerificationProvider`.
  - `ResetVerificationPage`: Dedicated to Password Reset OTP Verification (`POST /auth/verify-reset-otp`). Uses `PasswordResetProvider`.
- **Resend Verification:** `POST /auth/resend-email-verification` with 30-second cooldown. Timer only starts after successful API response (honest UX pattern).
- **User Feedback:** Uses a centralized `ToastService` with `fluttertoast` to provide professional feedback while masking technical/developer errors.
- **Advanced Logging:** Integrated `AppLogger` for full visibility of backend communication (Requests/Responses) in the IDE debug console, following senior engineering best practices.
- **Email Auto-Fill:** Registered email is persisted in `SharedPreferences` and automatically pre-filled on the login page after registration or verification.

### 2. Login & Session Security
- **Smart Login:** Detects unverified accounts (401) and redirects them to the OTP screen automatically.
- **Email Auto-Fill:** Login page automatically pre-fills the registered email using a dual-layer strategy (SharedPreferences cache + route arguments).
- **Token Management:** Uses `flutter_secure_storage` to persist `accessToken` and `refreshToken`.
- **Silent Login:** The `SplashPage` attempts an automatic token refresh on startup via `RefreshTokenUseCase`.
- **Centralized Toast Handling:** All success/error toasts are managed by providers to prevent duplicate notifications.

### 3. Password Recovery
- **Forgot Password:** Triggers a server-side reset code.
- **Reset Password:** Standardized flow (Verify OTP -> Set New Password).
- **State Management:** All password recovery state is managed by `PasswordResetProvider`.

## 📡 Networking & API Standards

All APIs communicate with a local/hosted Node.js backend using a standardized JSON wrapper:

```json
{
  "success": boolean,
  "statusCode": number,
  "message": "string",
  "data": object | null,
  "errors": any | null
}
```

### Endpoints implemented (v1):
- `POST /auth/register`: New account creation. Phone field is optional (omitted from payload if empty).
- `POST /auth/verify-email`: Activates account and returns tokens.
- `POST /auth/resend-email-verification`: Resends verification code with 30-second cooldown.
- `POST /auth/login`: Authenticates user.
- `POST /auth/refresh`: Swaps old refresh token for a new pair.
- `POST /auth/forgot-password`: Requests recovery code.
- `POST /auth/verify-reset-otp`: Validates recovery code.
- `POST /auth/reset-password`: Updates password.
- `POST /auth/google`: Google Sign-In authentication.
- `POST /auth/logout`: Server-side session invalidation.

## 🎨 UI/UX Features
- **Design System:** Uses the **Urbanist** font globally with a weight of 500 for a premium feel.
- **Responsiveness:** All forms use `SingleChildScrollView` to prevent overflow on smaller devices.
- **Feedback:** Real-time validation and localized SnackBar notifications for all API states.
- **Enhanced Form UX:**
  - **Focus Management:** Tapping outside text fields dismisses keyboard and removes focus
  - **Auto-Validation:** TextFields use `AutovalidateMode.onUserInteraction` for real-time feedback
  - **Gender Field Optimization:** Removed validation to prevent red border on register button tap
  - **Phone Number Format:** Updated hint to "01XXXXXXXXX" with "+88" country code prefix
  - **Smart Error Display:** Email registration errors appear as field-level validation with auto-focus
- **Intelligent Interactions:**
  - **Conditional UI Elements:** Login button only appears when email registration error occurs
  - **Seamless Navigation:** Smart routing with email caching and auto-fill
  - **Real-Time Formatting:** Name field auto-capitalization with cursor position preservation
- **Performance:** Targeted widget rebuilds using `Consumer<Provider>` instead of full-form rebuilds

## 🛠️ Development Setup

1. **API Base URL:** Currently configured to `http://108.181.195.154:3000/api/v1/` in [`AppConfig`](lib/global/core/config/app_config.dart). Do not change without explicit user request.
2. **API Timeouts:** All endpoints use 30-second timeouts (configured via `AppConfig.requestTimeout`).
3. **State Management:** Uses `ChangeNotifierProvider` with `ProxyProvider` for dependency injection. Three focused providers:
   - `AuthProvider` — Login, Register, Logout, Google Sign-In, Token Refresh
   - `EmailVerificationProvider` — Email Verification, Resend with Timer
   - `PasswordResetProvider` — Forgot Password, Verify OTP, Reset Password
4. **Environment:** Flutter SDK 3.x+ recommended.
5. **Dependencies:**
   - `provider`: State management
   - `dartz`: Functional programming (Either type)
   - `http`: Networking
   - `flutter_secure_storage`: Secure token storage
   - `shared_preferences`: Persistent data storage
   - `logger`: API request/response logging
   - `fluttertoast`: Centralized toast notifications
   - `google_fonts`: Typography (Urbanist font)
   - `google_sign_in`: Google OAuth authentication

---
*This project is actively maintained. Refer to `project.md` and `ARCHITECTURE_LOG.md` for deep technical logs.*
