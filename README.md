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
- **Login:** Full validation and API integration.
- **Registration:** Comprehensive form (Name, Email, Phone, Age, Gender, Role) with backend integration.
- **Password Recovery:** Complete flow from Email verification to resetting password.
- **Splash Screen:** Branded entry point with automatic routing logic.

### UI/UX
- **Responsive Layouts:** Uses `SingleChildScrollView` to support various screen sizes.
- **Custom Components:** Reusable `CustomTextField` and `AuthButton` for design consistency.
- **Theme Support:** Pre-configured Light and Dark themes.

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

---
*Maintained by the AI Senior Flutter Engineer & UI Developer team.*
