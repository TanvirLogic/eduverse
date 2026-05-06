# EdTech Mobile Application - Production Grade

A scalable Flutter application built with **Feature-First Clean Architecture**, designed for high performance and maintainability.

## 🏗️ Architecture: Feature-First Clean Architecture
The project is structured to keep business logic independent of UI and data sources.

### Layer Breakdown:
- **Presentation Layer**: UI Widgets, Pages, and Providers (using `provider` package).
- **Domain Layer**: The heart of the app. Contains `Entities`, `Repository Interfaces`, and `UseCases`.
- **Data Layer**: Concrete implementations of repositories, `Models` (DTOs), and `DataSources` (API/Local).

## 🛠️ Tech Stack
- **State Management**: Provider (ChangeNotifier)
- **Functional Programming**: Dartz (for `Either` type error handling)
- **Network**: http
- **DI**: Manual DI via `ProxyProvider` in `provider_setup.dart`
- **Data Persistence**: (Planned: Shared Preferences/Secure Storage)

## 📂 Project Structure
```text
lib/
 ├── features/
 │    └── auth/
 │         ├── data/            # Models, DataSources, Repo Impl
 │         ├── domain/          # Entities, Repo Interfaces, UseCases
 │         └── presentation/    # Pages, Widgets, Providers
 ├── global/
 │    ├── core/                 # DI, Theme, Routes, Error handling
 │    ├── services/             # Shared external services
 │    └── utils/                # Helpers & Constants
 └── main.dart
```

## 🚀 Getting Started
1. Run `flutter pub get`.
2. Connect a device or start an emulator.
3. Run `flutter run`.

## 📝 Recent Decision Log
Refer to `ARCHITECTURE_LOG.md` for a technical history of decisions, API mappings, and pending feature roadmap.
