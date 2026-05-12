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
  - `core/`: Constants, Failures, Services (Storage, API), Routing, and Theme.
  - `di/`: Dependency Injection setup using `ProxyProvider`.

## 🔐 Authentication Ecosystem

Eduverse implements a state-of-the-art authentication lifecycle:

### 1. Registration & Verification
- **Sign Up:** Collects user details with dynamic mapping (Gender: 0/1, Role: STUDENT/MENTOR).
- **Phone Field:** Truly optional. If the user leaves the phone field empty, it is completely omitted from the API payload (not sent as empty string or null).
- **OTP Verification:** 
  - `VerificationPage`: Dedicated to Registration Email Verification (`POST /auth/verify-email`).
  - `ResetVerificationPage`: Dedicated to Password Reset OTP Verification (`POST /auth/verify-reset-otp`).
- **Resend Verification:** `POST /auth/resend-email-verification` with 30-second cooldown and Optimistic UI pattern for immediate feedback.
- **User Feedback:** Uses a centralized `ToastService` with `fluttertoast` to provide professional feedback while masking technical/developer errors.
- **Advanced Logging:** Integrated `AppLogger` for full visibility of backend communication (Requests/Responses) in the IDE debug console, following senior engineering best practices.
- **Email Auto-Fill:** Registered email is persisted in `SharedPreferences` and automatically pre-filled on the login page after registration or verification.

### 2. Login & Session Security
- **Smart Login:** Detects unverified accounts (401) and redirects them to the OTP screen automatically.
- **Email Auto-Fill:** Login page automatically pre-fills the registered email using a dual-layer strategy (SharedPreferences cache + route arguments).
- **Token Management:** Uses `flutter_secure_storage` to persist `accessToken` and `refreshToken`.
- **Silent Login:** The `SplashPage` attempts an automatic token refresh on startup.
- **Centralized Toast Handling:** All success/error toasts are managed by `AuthProvider` to prevent duplicate notifications.

### 3. Password Recovery
- **Forgot Password:** Triggers a server-side reset code.
- **Reset Password:** Standardized flow (Verify OTP -> Set New Password).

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
- `POST /auth/logout`: Server-side session invalidation.

## 🎨 UI/UX Features
- **Design System:** Uses the **Urbanist** font globally with a weight of 500 for a premium feel.
- **Responsiveness:** All forms use `SingleChildScrollView` to prevent overflow on smaller devices.
- **Feedback:** Real-time validation and localized SnackBar notifications for all API states.

## 🛠️ Development Setup

1. **API Base URL:** Currently configured to `http://108.181.195.154:3000/api/v1/` in `AuthRemoteDataSource`. Do not change without explicit user request.
2. **API Timeouts:** All endpoints use 30-second timeouts for reliability.
3. **State Management:** Uses `ChangeNotifierProvider` with `ProxyProvider` for dependency injection.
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

---
*This project is actively maintained. Refer to `project.md` and `ARCHITECTURE_LOG.md` for deep technical logs.*
