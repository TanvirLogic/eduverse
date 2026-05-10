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
- **OTP Verification:** 
  - `VerificationPage`: Dedicated to Registration Email Verification (`auth/verify-email`).
  - `ResetVerificationPage`: Dedicated to Password Reset OTP Verification (`auth/verify-reset-otp`).
- **User Feedback:** Uses a centralized `ToastService` with `fluttertoast` to provide professional feedback while masking technical/developer errors.
- **Advanced Logging:** Integrated `AppLogger` for full visibility of backend communication (Requests/Responses) in the IDE debug console, following senior engineering best practices.

### 2. Login & Session Security
- **Smart Login:** Detects unverified accounts and redirects them to the OTP screen automatically.
- **Token Management:** Uses `flutter_secure_storage` to persist `accessToken` and `refreshToken`.
- **Silent Login:** The `SplashPage` attempts an automatic token refresh on startup.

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
- `POST auth/register`: New account creation.
- `POST auth/verify-email`: Activates account and returns tokens.
- `POST auth/login`: Authenticates user.
- `POST auth/refresh`: Swaps old refresh token for a new pair.
- `POST auth/forgot-password`: Requests recovery code.
- `POST auth/verify-reset-otp`: Validates recovery code.
- `POST auth/reset-password`: Updates password.
- `POST auth/logout`: Server-side session invalidation.

## 🎨 UI/UX Features
- **Design System:** Uses the **Urbanist** font globally with a weight of 500 for a premium feel.
- **Responsiveness:** All forms use `SingleChildScrollView` to prevent overflow on smaller devices.
- **Feedback:** Real-time validation and localized SnackBar notifications for all API states.

## 🛠️ Development Setup

1. **API Base URL:** Currently configured to `http://192.168.1.105:3000/api/v1/` in `AuthRemoteDataSource`.
2. **State Management:** Uses `ChangeNotifierProvider` with `ProxyProvider` for dependency injection.
3. **Environment:** Flutter SDK 3.x+ recommended.

---
*This project is actively maintained. Refer to `project.md` and `ARCHITECTURE_LOG.md` for deep technical logs.*
