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
### Base URL
- **Current Base URL**: `http://108.181.195.154:3000/api/v1/`
- **Note**: This is the production/staging server URL. Do not change without explicit user request.

### Authentication (Login)
- **Endpoint**: `POST /auth/login`
- **Mapping**: Robust `UserModel` handling nested profile data and verification statuses.
- **Model**: `UserModel` maps API fields like `id`, `first_name`, `last_name`, and `email_verified` to domain properties.
- **Error Handling**: Specifically handles `EMAIL_NOT_VERIFIED` (401) to redirect users to verification.
- **Timeout**: 30 seconds for reliability.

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
- **Optimistic UI**: Shows success toast and starts timer immediately before API response returns for perceived performance.
- **Self-Healing**: If background request fails, reverts timer and shows descriptive error.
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
- [x] **Centralized Toast Handling**: `AuthProvider` manages all success/error toasts for consistent UX.
- [x] **Double Toast Fix**: Removed redundant toast calls from UI pages.
- [x] **Email Auto-Fill**: Implemented expert solution using SharedPreferences and route arguments.
- [x] **Optimistic UI for Resend**: Implemented immediate feedback pattern for resend verification.
- [x] **End-to-End Email Preservation**: Registration -> Verification -> Success -> Login journey preserves email context.
- [x] **Smart Email Registration Error Handling**: Implemented field-level validation for email already registered errors with auto-focus and conditional login button.
- [x] **Intelligent Name Formatting**: Added real-time name capitalization that preserves user's original casing for remaining letters.
- [x] **Enhanced Form UX**: Implemented focus management, auto-validation, and optimized gender field behavior.
- [x] **Font Management Refactoring**: Centralized font usage in theme, removed redundant GoogleFonts.urbanist calls throughout the app.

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

## 🏗️ Recent Architectural Decisions

### Smart Email Registration Error Handling (Latest)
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
