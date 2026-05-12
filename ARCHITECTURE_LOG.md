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
  - **Expert Email Auto-Fill (Updated)**: Implemented a multi-layered auto-fill strategy. 
    1. **Persistence**: Email is cached in `SharedPreferences` during registration.
    2. **State Sharing**: `PasswordSuccessPage` retrieves email from `AuthProvider` or route arguments and passes it to `LoginPage`.
    3. **Auto-Fill Logic**: `LoginPage` checks both persistent cache and route arguments in `initState` to ensure the email field is populated, even after a full app restart.
  - **End-to-End UX Flow (Enhanced)**: Registration -> Verification -> Success -> Login journey now preserves email context throughout, significantly reducing user friction.
- **Centralized Toasts**: `AuthProvider` now handles all success/error toasts automatically for a consistent UX.
- **Verification Flow**: Integrated resend logic with a 30-second cooldown timer.
- **UI Cleanup**: Removed redundant toast calls from page-level logic (e.g., `RegisterPage`).
- **Persistence:** `flutter_secure_storage` stores `accessToken` and `refreshToken`.
- **Auto-Login:** SplashPage uses `tryRefreshToken` to restore sessions.

## 🔌 API Integration Status
### Authentication (Login)
- **Endpoint**: `https://ecom-rs8e.onrender.com/api/auth/login`
- **Mapping**: Robust `UserModel` handling nested profile data and verification statuses.
- **Model**: `UserModel` maps API fields like `_id`, `first_name`, `last_name`, and `email_verified` to domain properties.
### Registration
  - **Loader/Timer Fix**: Added `await` to the registration call in `RegisterPage` to ensure the app waits for the API response before attempting to navigate. This fixes the issue where the loader would keep spinning indefinitely.
  - **Navigation Logic**: Cleaned up the success check in `RegisterPage` to rely on the centralized `AuthProvider` error state.
  - **Registration Timeouts**: Increased to **30 seconds** for all registration-related endpoints (register, resend verification) to handle slow server email processing.
  - **Verification UX Fixes**: 
    - Connected the resend button to the countdown timer state properly.
    - Implemented a 30-second cooldown period for resending codes.
    - Simplified UI logic by moving all success/error feedback into the `AuthProvider`.
  - **Registration Error**: Robust parser for the new `errors` object (extracts specific validation messages like "Email is already registered").
  - **Resend Verification**: 
    - Implemented `POST /auth/resend-email-verification`.
    - **Senior Engineer Approach (Optimistic UI)**: To fix the perception of slowness, the app now provides immediate feedback by showing a success toast and starting the countdown timer *before* the API response returns. This makes the app feel instantaneous while the email sending happens in the background.
    - **Self-Healing State**: If the background request actually fails (e.g., user not found), the app reverts the timer and shows a descriptive error toast.
  - **Timeouts**: Increased registration timeout to **30 seconds** to accommodate slow email servers.
  - **Phone Field (Updated)**: The phone number field in registration is now truly optional. If the user leaves the phone field empty, it is completely omitted from the API payload (not sent as empty string or null). This is achieved by making the phone parameter optional in `RegisterParams` and conditionally including it in the `toJson()` method only when it has a value.
- **Base URL**: Reverted to local development IP `192.168.1.105`.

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
