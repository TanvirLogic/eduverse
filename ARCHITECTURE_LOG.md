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
- [x] **Implemented Form Validation in Login Page**: Added `GlobalKey<FormState>`, regex-based email validation, and length-based password validation.
- [x] **Enhanced User UX**: Added functional password toggle (eye icon) and user-friendly hints/error messages.

## 🛠️ Current Status
- **Current Feature**: Auth (Functional Login, Robust Validation, Basic UI).
- **Architecture Health**: Excellent. Strict separation maintained.

## 📋 Pending Roadmap
- [ ] **Auth**: Implement Registration API integration.
- [ ] **Persistence**: Integrate `shared_preferences` for Token Storage.
- [ ] **Networking**: Add an `AuthInterceptor` to automatically attach tokens to headers.
- [ ] **Feature**: Dashboard / Course Listing (Next Feature).
