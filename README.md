# EdTech Mobile Application - Production Grade

Eduverse is a modern EdTech platform built with Flutter, focusing on scalability and clean code.

## Architecture: Feature-First Clean Architecture

The project follows a strict **Clean Architecture** pattern, separated into three layers per feature:

1.  **Presentation Layer:** Widgets, UI logic, and `Provider` for state management.
2.  **Domain Layer:** Business logic (Entities, UseCases, and Repository Interfaces).
3.  **Data Layer:** Data retrieval (Models, DataSources, and Repository Implementations).

### Tech Stack
- **Framework:** Flutter
- **State Management:** Provider (with `ProxyProvider` for DI)
- **Functional Programming:** Dartz (Either type)
- **Data Handling:** Equatable, HTTP, Shared Preferences

## Key Features

### Authentication
- **Login:** Full validation and API integration with automatic unverified user redirect.
- **Registration:** Comprehensive form (Name, Username, Email, Phone (optional), DOB, Gender, Role) with backend integration. Phone field is truly optional (omitted from payload if empty).
- **Password Recovery:** Complete flow from Email verification to resetting password.
- **Email Verification:** OTP-based verification with resend functionality and 30-second cooldown.
- **Email Auto-Fill:** Registered email is automatically pre-filled on the login page using SharedPreferences.
- **Splash Screen:** Branded entry point with automatic routing logic and token refresh.

### UI/UX
- **Responsive Layouts:** Uses `SingleChildScrollView` to support various screen sizes.
- **Custom Components:** Reusable `CustomTextField` and `AuthButton` for design consistency.
- **Theme Support:** Pre-configured Light and Dark themes with Urbanist font (weight 500).
- **Centralized Toasts:** All success/error notifications managed by AuthProvider for consistent UX.
- **Optimistic UI:** Immediate feedback pattern for resend verification to improve perceived performance.

### Technical Features
- **Clean Architecture:** Feature-first structure with Data, Domain, and Presentation layers.
- **State Management:** Provider with ProxyProvider for dependency injection.
- **Secure Storage:** flutter_secure_storage for token persistence.
- **API Logging:** Comprehensive request/response logging via AppLogger.
- **Error Handling:** User-friendly error messages with technical logging for developers.

## Project Structure
```text
lib/
├── features/       # Feature-based modules (auth, home, splash)
│   └── [feature]/
│       ├── data/         # Models, DataSources, Repositories
│       ├── domain/       # Entities, UseCases, Repo Interfaces
│       └── presentation/ # Pages, Providers, Widgets
└── global/         # Shared core logic, routing, and theme
```

## Getting Started

1.  Clone the repository.
2.  Run `flutter pub get`.
3.  Run `flutter run`.

## API Configuration
- **Base URL:** `http://108.181.195.154:3000/api/v1/`
- **Timeout:** 30 seconds for all endpoints
- **Note:** Do not change the base URL without explicit user request.

## Documentation
- `ARCHITECTURE_LOG.md`: Detailed technical evolution, architectural decisions, and roadmap.
- `project.md`: Quick reference for project structure, components, and coding standards.
- `full_app_readme.md`: Comprehensive overview of the application architecture and features.

---
*Maintained by the AI Senior Flutter Engineer & UI Developer team.*
