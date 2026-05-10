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
- **Dependency Injection**: Centralized in `lib/global/core/di/provider_setup.dart`. Uses `ProxyProvider` to inject dependencies down the layers.
- **AuthProvider:** Single source of truth for authentication state.
- **Persistence:** `flutter_secure_storage` stores `accessToken` and `refreshToken`.
- **Auto-Login:** SplashPage uses `tryRefreshToken` to restore sessions.

## 🔌 API Integration Status
### Authentication (Login)
- **Endpoint**: `https://ecom-rs8e.onrender.com/api/auth/login`
- **Mapping**: Robust `UserModel` handling nested profile data and verification statuses.
- **Model**: `UserModel` maps API fields like `_id`, `first_name`, `last_name`, and `email_verified` to domain properties.

## ✅ Completed Tasks
- [x] Initialized Project with Clean Architecture folders.
- [x] Configured Global Theme (Light/Dark support).
- [x] Implemented Centralized Routing (`AppRoutes`).
- [x] Created Reusable UI components (`CustomTextField`, `AuthButton`).
- [x] Integrated Real Login API with full data mapping.
- [x] Built Post-Login Success Page (`HomePage`) for verification.
- [x] Fixed Repository implementation logic to handle Map-based registration data.
- [x] **Integrated Real Registration API**: 
    - Endpoint: `http://localhost:3000/api/v1/auth/register`
    - Logic: Handled 201 (OTP sent) and 409 (Conflict).
    - Data Mapping: Gender (0/1) and Role (STUDENT/MENTOR).
- [x] **Global Typography Update**: Implemented `Urbanist` (Weight 500) globally via `GoogleFonts` in `@/lib/global/core/theme/app_theme.dart`.
- [x] **UI/UX Optimization**: All auth-related pages now support scrolling and maintain layout integrity using `SingleChildScrollView` and `IntrinsicHeight`.
- [x] **Dynamic Success Screens**: Refactored `PasswordSuccessPage` to accept dynamic titles and messages, supporting both "Email Verified" and "Password Changed" flows.
- [x] **Resend OTP Logic**: Connected "Resend Code" buttons to actual API calls (reusing `forgotPassword` for reset flow).
- [x] **API Stability Fixes**: Increased API timeouts to 15s to handle local network latency and replaced broken network images with stable UI icons.
- [x] **Logging Infrastructure**: Integrated `AppLogger` using the `logger` package. All `AuthRemoteDataSource` calls are now automatically logged (Request/Response) to the debug console.

## Flow Redirections
- **Login (Unverified):** If a user logs in but isn't verified (401), the app throws `EMAIL_NOT_VERIFIED` and redirects to `VerificationPage`.
- **OTP Verification Separation:** 
  - `VerificationPage`: Handles registration email verification -> navigates to `AppRoutes.passwordSuccess` with "Email Verified" content.
  - `ResetVerificationPage`: Dedicated to password reset OTP -> navigates to `AppRoutes.resetPassword`.
- **Reset Password Completion:** After setting a new password, user is routed to `AppRoutes.passwordSuccess` with "Password Changed" content.

## Debugging & Observability
- **AppLogger:** Implemented at `@/lib/global/core/services/logger_service.dart`.
- **API Visibility:** Every request and response in the `AuthRemoteDataSource` is logged with emojis, status codes, and formatted JSON bodies.
- **Error Mapping:** Combined with `ToastService`, technical errors are logged for developers while friendly messages are shown to users.

## 🛠️ Current Status
- **Current Feature**: Auth (Login, Registration, Password Reset, Verification).
- **Architecture Health**: Excellent. High modularity maintained across all features.

## 📋 Pending Roadmap
- [ ] **Persistence**: Integrate `shared_preferences` for Token Storage and Auto-Login logic.
- [ ] **Networking**: Add an `AuthInterceptor` to automatically attach tokens to headers for protected routes.
- [ ] **Feature**: Dashboard / Course Listing (Design and Implementation).
- [ ] **Profile**: User profile management and avatar upload.
