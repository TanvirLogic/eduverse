# AI Coding Guide — Eduverse Project

> **Purpose**: Give this file to any AI (including me) before asking them to add a feature or implement an API. It explains the project's architecture, patterns, and conventions so the AI can code correctly from the start.

---

## 1. Project Overview

Eduverse is a Flutter EdTech app using **Feature-First Clean Architecture** with **Provider** for state management.

### Tech Stack
| Layer | Technology |
|-------|-----------|
| Framework | Flutter / Dart |
| Architecture | Feature-First Clean Architecture |
| State Management | Provider (ChangeNotifierProvider + ProxyProvider) |
| Functional Errors | `dartz` package (`Either<Failure, Success>`) |
| Networking | `http` package |
| Secure Storage | `flutter_secure_storage` |
| Persistent Storage | `shared_preferences` |
| Logging | `logger` package |
| Toasts | `fluttertoast` |
| Fonts | `google_fonts` (Urbanist) |
| Auth | `google_sign_in` |

---

## 2. Directory Structure

```
lib/
├── features/                    # Feature-based modules
│   └── [feature_name]/          # e.g., auth, home, splash
│       ├── data/
│       │   ├── datasources/     # API calls (remote data sources)
│       │   ├── models/          # JSON serialization (fromJson, toJson)
│       │   └── repositories/    # Repository implementations
│       ├── domain/
│       │   ├── entities/        # Business objects (plain Dart classes)
│       │   ├── repositories/    # Repository interfaces (abstract classes)
│       │   └── usecases/        # Business rules (one class per use case)
│       └── presentation/
│           ├── pages/           # UI screens
│           ├── providers/       # State management (ChangeNotifier)
│           └── widgets/         # Reusable UI components
└── global/
    └── core/
        ├── config/              # AppConfig (baseUrl, timeouts, etc.)
        ├── constants/           # Image paths, string constants
        ├── di/                  # Provider setup (dependency injection)
        ├── error/               # Failure classes
        ├── routes/              # App routing
        ├── services/            # Logger, Toast, SecureStorage
        ├── theme/               # App theme (light/dark)
        └── usecase/             # Base UseCase interface
```

---

## 3. Data Flow (How a Request Travels)

```
UI (Page)
  ↓  calls method on
Provider (ChangeNotifier)
  ↓  calls
UseCase (business rule, validates input)
  ↓  calls
Repository Interface (abstract)
  ↓  implemented by
Repository Implementation
  ↓  calls
Remote Data Source (API calls)
  ↓  uses
http.Client → API → Response
  ↓  returns
Either<Failure, Model>
  ↓  mapped to
Either<Failure, Entity>
  ↓  returned to
Provider → notifyListeners() → UI rebuilds
```

---

## 4. Coding Patterns & Conventions

### 4.1 Creating a New Feature

1. Create the folder structure: `lib/features/[feature]/data/`, `domain/`, `presentation/`
2. Start with **Domain layer**:
   - Entity (plain Dart class)
   - Repository interface (abstract class with methods returning `Either<Failure, ...>`)
   - Use Cases (one per operation, extends `UseCase<Params, Type>`)
3. Then **Data layer**:
   - Model (extends Entity, adds `fromJson`/`toJson`)
   - Remote Data Source (API calls using `_post()` helper)
   - Repository Implementation (implements interface, uses `_safeCall<T>()`)
4. Finally **Presentation layer**:
   - Provider (extends `ChangeNotifier`)
   - Pages (UI)
   - Widgets (reusable components)

### 4.2 Use Case Pattern

Every use case must:
- Extend `UseCase<Params, ReturnType>` (or `NoParams` if no params needed)
- Validate inputs before calling the repository
- Return `Left(ValidationFailure(...))` for invalid inputs
- Return the repository result directly (which is already `Either<Failure, ...>`)

```dart
class LoginUseCase extends UseCase<UserEntity, LoginParams> {
  final AuthRepository repository;
  LoginUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    // --- Input Validation ---
    if (params.email.trim().isEmpty) {
      return Left(ValidationFailure('Email is required'));
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(params.email.trim())) {
      return Left(ValidationFailure('Enter a valid email address'));
    }
    if (params.password.isEmpty) {
      return Left(ValidationFailure('Password is required'));
    }
    if (params.password.length < 6) {
      return Left(ValidationFailure('Password must be at least 6 characters'));
    }
    // --- Business Logic ---
    return await repository.login(params);
  }
}
```

### 4.3 Data Source Pattern

Use the `_post()` and `_extractData()` helpers from the existing data source:

```dart
Future<Map<String, dynamic>> _post(
  String endpoint,
  Map<String, dynamic> body,
) async {
  AppLogger.info('📤 POST $endpoint', data: body);
  try {
    final response = await client
        .post(Uri.parse('${AppConfig.baseUrl}$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body))
        .timeout(AppConfig.requestTimeout);
    AppLogger.info('📥 Response $endpoint', data: {
      'statusCode': response.statusCode,
      'body': response.body,
    });
    return jsonDecode(response.body) as Map<String, dynamic>;
  } catch (e) {
    AppLogger.error('❌ Network Error $endpoint', error: e);
    rethrow;
  }
}

Map<String, dynamic> _extractData(Map<String, dynamic> response) {
  if (response['success'] == true && response['data'] != null) {
    return response['data'] as Map<String, dynamic>;
  }
  throw Exception(response['message'] ?? 'Unknown error');
}
```

### 4.4 Repository Pattern

Use the `_safeCall<T>()` helper:

```dart
Future<Either<Failure, T>> _safeCall<T>(Future<T> Function() call) async {
  try {
    final result = await call();
    return Right(result);
  } on Exception catch (e) {
    AppLogger.error('❌ Repository Error', error: e);
    return Left(ServerFailure(e.toString()));
  }
}
```

Every repository method is a one-liner:
```dart
@override
Future<Either<Failure, UserEntity>> login(LoginParams params) =>
    _safeCall(() async {
      final response = await remoteDataSource.login(params);
      return response.toEntity();
    });
```

### 4.5 Provider Pattern

```dart
class MyFeatureProvider extends ChangeNotifier {
  final SomeUseCase someUseCase;

  MyFeatureProvider({required this.someUseCase});

  // --- State ---
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // --- Methods ---
  Future<void> doSomething(SomeParams params) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await someUseCase(params);
    result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
        notifyListeners();
      },
      (data) {
        _isLoading = false;
        // handle success
        ToastService.showSuccess('Operation successful');
        notifyListeners();
      },
    );
  }
}
```

### 4.6 DI Registration Pattern

In [`provider_setup.dart`](lib/global/core/di/provider_setup.dart):

```dart
ProxyProvider<SomeUseCase, MyFeatureProvider>(
  update: (_, useCase, __) => MyFeatureProvider(someUseCase: useCase),
),
```

### 4.7 Consumer Optimization Pattern

Use `Consumer<T>` for widgets that depend on provider state to avoid full-page rebuilds:

```dart
// ❌ BAD: Rebuilds entire form on any state change
Widget build(BuildContext context) {
  final provider = Provider.of<MyProvider>(context);
  return Column(
    children: [
      TextField(/* ... */),           // doesn't need provider
      TextField(/* ... */),           // doesn't need provider
      if (provider.isLoading) ...     // needs provider
    ],
  );
}

// ✅ GOOD: Only rebuilds the button when isLoading changes
Widget build(BuildContext context) {
  return Column(
    children: [
      TextField(/* ... */),           // outside Consumer — never rebuilds
      TextField(/* ... */),           // outside Consumer — never rebuilds
      Consumer<MyProvider>(
        builder: (_, provider, __) => ElevatedButton(
          onPressed: provider.isLoading ? null : () {},
          child: provider.isLoading ? CircularProgressIndicator() : Text('Submit'),
        ),
      ),
    ],
  );
}
```

---

## 5. Step-by-Step: Adding a New API Endpoint

Let's say you need to add a "Change Password" API: `POST /auth/change-password`

### Step 1: Add to Data Source

In [`auth_remote_data_source.dart`](lib/features/auth/data/datasources/auth_remote_data_source.dart):

```dart
Future<Map<String, dynamic>> changePassword({
  required String currentPassword,
  required String newPassword,
}) async {
  final response = await _post('/auth/change-password', {
    'currentPassword': currentPassword,
    'newPassword': newPassword,
  });
  return _extractData(response);
}
```

### Step 2: Add to Repository Interface

In [`auth_repository.dart`](lib/features/auth/domain/repositories/auth_repository.dart):

```dart
Future<Either<Failure, Unit>> changePassword({
  required String currentPassword,
  required String newPassword,
});
```

### Step 3: Implement in Repository

In [`auth_repository_impl.dart`](lib/features/auth/data/repositories/auth_repository_impl.dart):

```dart
@override
Future<Either<Failure, Unit>> changePassword({
  required String currentPassword,
  required String newPassword,
}) =>
    _safeCall(() async {
      await remoteDataSource.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return unit;
    });
```

### Step 4: Create Use Case

Create `lib/features/auth/domain/usecases/change_password_usecase.dart`:

```dart
import 'package:dartz/dartz.dart';
import '../../../../global/core/error/failures.dart';
import '../../../../global/core/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

class ChangePasswordParams {
  final String currentPassword;
  final String newPassword;
  ChangePasswordParams({
    required this.currentPassword,
    required this.newPassword,
  });
}

class ChangePasswordUseCase extends UseCase<Unit, ChangePasswordParams> {
  final AuthRepository repository;
  ChangePasswordUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(ChangePasswordParams params) async {
    // --- Input Validation ---
    if (params.currentPassword.isEmpty) {
      return Left(ValidationFailure('Current password is required'));
    }
    if (params.newPassword.isEmpty) {
      return Left(ValidationFailure('New password is required'));
    }
    if (params.newPassword.length < 6) {
      return Left(ValidationFailure('New password must be at least 6 characters'));
    }
    if (params.currentPassword == params.newPassword) {
      return Left(ValidationFailure('New password must differ from current password'));
    }
    // --- Business Logic ---
    return await repository.changePassword(
      currentPassword: params.currentPassword,
      newPassword: params.newPassword,
    );
  }
}
```

### Step 5: Register in DI

In [`provider_setup.dart`](lib/global/core/di/provider_setup.dart):

```dart
// Add to use cases list
ProxyProvider<AuthRepository, ChangePasswordUseCase>(
  update: (_, repo, __) => ChangePasswordUseCase(repo),
),
```

### Step 6: Add to Provider

In [`auth_provider.dart`](lib/features/auth/presentation/providers/auth_provider.dart):

```dart
final ChangePasswordUseCase changePasswordUseCase;

// In constructor:
// required this.changePasswordUseCase

Future<void> changePassword({
  required String currentPassword,
  required String newPassword,
}) async {
  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  final result = await changePasswordUseCase(
    ChangePasswordParams(
      currentPassword: currentPassword,
      newPassword: newPassword,
    ),
  );

  result.fold(
    (failure) {
      _isLoading = false;
      _errorMessage = failure.message;
      ToastService.showError(failure.message);
      notifyListeners();
    },
    (_) {
      _isLoading = false;
      ToastService.showSuccess('Password changed successfully');
      notifyListeners();
    },
  );
}
```

### Step 7: Create UI Page

Create `lib/features/auth/presentation/pages/change_password_page.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/auth_button.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});
  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthProvider>().changePassword(
          currentPassword: _currentPasswordController.text.trim(),
          newPassword: _newPasswordController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              CustomTextField(
                controller: _currentPasswordController,
                label: 'Current Password',
                obscureText: true,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _newPasswordController,
                label: 'New Password',
                obscureText: true,
                validator: (v) =>
                    v == null || v.length < 6 ? 'Min 6 characters' : null,
              ),
              const SizedBox(height: 24),
              Consumer<AuthProvider>(
                builder: (_, provider, __) => AuthButton(
                  text: 'Change Password',
                  isLoading: provider.isLoading,
                  onPressed: _onSubmit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## 6. Common Pitfalls to Avoid

| Pitfall | Why It's Wrong | Correct Approach |
|---------|---------------|------------------|
| Direct `Provider.of<T>(context)` in `build` | Rebuilds entire widget on any state change | Use `Consumer<T>` for state-dependent widgets |
| Instantiating DataSource in Provider | Violates Clean Architecture — presentation layer should not know about data layer | Create a UseCase that goes through the Repository |
| No input validation in Use Case | Invalid data reaches the API, causing hard-to-debug server errors | Validate all inputs at the top of `call()` |
| Hardcoding `baseUrl` or timeouts | Changing environment requires hunting through files | Use `AppConfig.baseUrl` and `AppConfig.requestTimeout` |
| Not using `_safeCall<T>()` in repository | Duplicated try-catch blocks, inconsistent error handling | Every repository method is a one-liner using `_safeCall` |
| Not using `_post()`/`_extractData()` in data source | Duplicated HTTP request code, inconsistent logging | Every endpoint uses these helpers |
| Making `Failure` without `Equatable` | Cannot compare failures by value, causes state management bugs | `Failure` extends `Equatable` with `message` and `code` as props |
| Using `UserEntity` as a generic state bag | Misusing domain entities to carry temporary state (e.g., storing OTP code in `user.id`) | Create dedicated state fields in the Provider |

---

## 7. Key Files Reference

| File | Purpose |
|------|---------|
| [`lib/global/core/config/app_config.dart`](lib/global/core/config/app_config.dart) | Centralized config: `baseUrl`, `googleClientId`, `requestTimeout` |
| [`lib/global/core/error/failures.dart`](lib/global/core/error/failures.dart) | `Failure` (Equatable), `ServerFailure`, `ValidationFailure`, `CacheFailure` |
| [`lib/global/core/di/provider_setup.dart`](lib/global/core/di/provider_setup.dart) | All dependency injection registrations |
| [`lib/global/core/usecase/usecase.dart`](lib/global/core/usecase/usecase.dart) | Base `UseCase<Params, Type>` abstract class |
| [`lib/global/core/services/logger_service.dart`](lib/global/core/services/logger_service.dart) | `AppLogger` for API request/response logging |
| [`lib/global/core/services/toast_service.dart`](lib/global/core/services/toast_service.dart) | `ToastService` for user-facing notifications |
| [`lib/global/core/services/secure_storage.dart`](lib/global/core/services/secure_storage.dart) | Token persistence |
| [`lib/features/auth/data/datasources/auth_remote_data_source.dart`](lib/features/auth/data/datasources/auth_remote_data_source.dart) | Reference implementation of data source with `_post()` and `_extractData()` |
| [`lib/features/auth/data/repositories/auth_repository_impl.dart`](lib/features/auth/data/repositories/auth_repository_impl.dart) | Reference implementation of repository with `_safeCall<T>()` |
| [`lib/features/auth/presentation/providers/auth_provider.dart`](lib/features/auth/presentation/providers/auth_provider.dart) | Reference implementation of provider |
| [`lib/features/auth/presentation/providers/email_verification_provider.dart`](lib/features/auth/presentation/providers/email_verification_provider.dart) | Reference for a focused single-responsibility provider |
| [`lib/features/auth/presentation/providers/password_reset_provider.dart`](lib/features/auth/presentation/providers/password_reset_provider.dart) | Reference for a provider with multi-step flow state |
| [`lib/features/auth/presentation/pages/login_page.dart`](lib/features/auth/presentation/pages/login_page.dart) | Reference for `Consumer<T>` optimization pattern |

---

## 8. Quick Checklist for Any New Feature

Before writing code, verify:

- [ ] **Domain first?** Entity → Repository Interface → Use Cases
- [ ] **Data second?** Model → Data Source → Repository Implementation
- [ ] **Presentation last?** Provider → Pages → Widgets
- [ ] **DI registered?** Added to `provider_setup.dart`
- [ ] **Input validation?** All use cases validate params
- [ ] **Consumer optimized?** State-dependent widgets use `Consumer<T>`
- [ ] **AppConfig used?** No hardcoded URLs or timeouts
- [ ] **Helpers used?** `_post()`/`_extractData()` in data source, `_safeCall<T>()` in repository
- [ ] **Equatable?** `Failure` extends `Equatable`
- [ ] **Toasts centralized?** Provider handles all toasts, not pages

---

## 9. How to Use This File

1. **Give this file to the AI first**: "Read `AI_CODING_GUIDE.md` to understand the project architecture and coding standards."
2. **Then give your task**: "Now add a Change Password feature following the patterns in the guide."
3. **The AI will**: Follow the step-by-step patterns, use the correct helpers, maintain Clean Architecture, and avoid common pitfalls.

---

*Last updated: 2026-05-14*