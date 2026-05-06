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

## Features Implemented
- **Password Reset Flow:**
    - Forgot password page.
    - Verification code entry.
    - New password setup.
    - Password change success confirmation.
- **Splash Screen:**
    - Centered logo with a 3-second delay.
    - Automatic redirection to the Login screen.
- **Authentication:**
    - Login flow (Initial route) with full form validation (email, password, space detection).
    - Signup flow with comprehensive validation (name, username, phone, email, password security, gender, age).
    - Clean Architecture pattern (Data-Domain-Presentation).

## Coding Standards
- **Validation:** Real-world, user-friendly error messages with specific hints.
- **Architecture:** Strict adherence to Clean Architecture (lib/features/x/...).

## Setup and Run
1. Ensure Flutter SDK is installed.
2. Run `flutter pub get` to install dependencies.
3. Use `flutter run` to launch the application.

---
*This file serves as a quick reference and is updated after every change.*
