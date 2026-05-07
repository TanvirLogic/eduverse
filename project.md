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

## Project Map & Component Tracking

### Authentication Module (`lib/features/auth/`)
- **Presentation (Pages):**
    - `@/lib/features/auth/presentation/pages/login_page.dart`: Login UI & Validation.
    - `@/lib/features/auth/presentation/pages/register_page.dart`: Registration Form.
    - `@/lib/features/auth/presentation/pages/forgot_password_page.dart`: Email recovery.
    - `@/lib/features/auth/presentation/pages/verification_page.dart`: OTP entry.
    - `@/lib/features/auth/presentation/pages/set_new_password_page.dart`: Password reset.
- **Business Logic:**
    - `@/lib/features/auth/presentation/providers/auth_provider.dart`: State management for all auth flows.
    - `@/lib/features/auth/domain/usecases/login_usecase.dart`: Login business rule.
    - `@/lib/features/auth/domain/usecases/register_usecase.dart`: Signup business rule.
- **Data Handling:**
    - `@/lib/features/auth/data/models/user_model.dart`: API data mapping.
    - `@/lib/features/auth/data/repositories/auth_repository_impl.dart`: Repository implementation.

### Global & Core (`lib/global/`)
- **DI:** `@/lib/global/core/di/provider_setup.dart`: Central dependency injection.
- **Routing:** `@/lib/global/core/routes/app_routes.dart`: App navigation map.
- **Theme:** `@/lib/global/core/theme/app_theme.dart`: Colors and styles.

## Features Implemented
- **Password Reset Flow:**
    - Forgot password page.
    - Verification code entry.
    - New password setup.
    - Password change success confirmation.
- **Splash Screen:**
    - Centered logo with a 3-second delay.
    - Automatic redirection to the Login screen.
- **Registration Flow:** Full integration from UI to API, including field mapping (first_name, phone, etc.) and validation feedback.
- **UI UX:** Added `SingleChildScrollView` to all Auth pages to prevent overflow issues on smaller screens.
- **Provider Setup:** Centralized DI using `ProxyProvider` for clean architecture plumbing.

## Coding Standards
- **Validation:** Real-world, user-friendly error messages with specific hints.
- **Architecture:** Strict adherence to Clean Architecture (lib/features/x/...).

## Setup and Run
1. Ensure Flutter SDK is installed.
2. Run `flutter pub get` to install dependencies.
3. Use `flutter run` to launch the application.

---
*This file serves as a quick reference and is updated after every change.*
