# Architecture Log - EdTech Application

This file tracks the technical evolution, architectural decisions, and current roadmap of the project.

## 🏛️ Architecture: Feature-First Clean Architecture
- **Decision**: Adopt Feature-First structure to ensure high modularity. Each feature (e.g., `auth`) contains its own Data, Domain, and Presentation layers.
- **Global Layer**: Houses shared logic like `core` (error handling, base usecases), `di` (dependency injection), `routes`, and `theme`.

## ⚙️ State Management & DI
- **Provider**: Chosen for its simplicity and efficiency in the Flutter ecosystem.
- **Dependency Injection**: Centralized in `lib/global/core/di/provider_setup.dart`. Uses `ProxyProvider` to inject dependencies down the layers.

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
- [x] **Implemented Full Registration Logic**: Updated Data, Domain, and Presentation layers to support a comprehensive signup form (First Name, Last Name, Phone, Age, Gender).
- [x] **UI/UX Optimization**: Added `SingleChildScrollView` to all Auth pages (`LoginPage`, `RegisterPage`, `ForgotPasswordPage`, `VerificationPage`, `SetNewPasswordPage`) to ensure scrollability and prevent layout overflows.
- [x] **Refined Provider Logic**: Enhanced `AuthProvider` with clearer error handling and loading states for both Login and Registration.

## 🛠️ Current Status
- **Current Feature**: Auth (Login, Registration, Password Reset, Verification).
- **Architecture Health**: Excellent. High modularity maintained across all features.

## 📋 Pending Roadmap
- [ ] **Persistence**: Integrate `shared_preferences` for Token Storage and Auto-Login logic.
- [ ] **Networking**: Add an `AuthInterceptor` to automatically attach tokens to headers for protected routes.
- [ ] **Feature**: Dashboard / Course Listing (Design and Implementation).
- [ ] **Profile**: User profile management and avatar upload.
