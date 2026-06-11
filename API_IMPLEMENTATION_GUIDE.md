# API Implementation Guide — Eduverse

> Copy-paste your API docs into the prompt below and paste to your AI assistant. It will generate all files with correct paths.

## Base URL

```
AppConfig.baseUrl = http://108.181.195.154:3000/api/v1/
```

## The Prompt Template

Copy the block below, fill in your API details, and paste to your AI:

```
You are implementing a new API feature in the Eduverse Flutter project (Clean Architecture + Provider).

## Project context
- Base URL: AppConfig.baseUrl = http://108.181.195.154:3000/api/v1/
- All API responses wrap in { "success": bool, "data": {...} | [...], "message": "..." }
- Data sources extend BaseRemoteDataSource — use get(), post(), put(), delete() helpers
- Repositories mix in BaseRepository — use safeCall() to wrap data source calls
- UseCases implement UseCase<ReturnType, ParamsType>
- Providers extend ChangeNotifier
- DI is manual in lib/global/core/di/provider_setup.dart
- Auth endpoints use RAW http.Client (no Bearer token)
- Non-auth endpoints use AuthHttpClient (auto-attaches Bearer token, handles 401 refresh)
- Import paths are relative within features/, package:edtech/ for cross-feature

## API Details

Feature name: {feature_name}
Sub-feature (if any, e.g. upload/browse/manage): {sub_feature}

Endpoint: {method} {path}
Example: POST courses/create

Request body (JSON):
```json
{
  "field1": "string",
  "field2": 123
}
```

Response (JSON):
```json
{
  "success": true,
  "data": { ... }
}
```

## Required files

Generate ALL of the following files with correct relative imports:

1. **Entity** — `lib/features/{feature}/domain/entities/{name}_entity.dart`
   - extends Equatable, no dart:json, pure Dart fields

2. **Model** — `lib/features/{feature}/data/models/{name}_model.dart`
   - extends Entity, has fromJson() factory + toJson()

3. **Data Source** — `lib/features/{feature}/data/datasources/{name}_remote_data_source.dart`
   - extends BaseRemoteDataSource
   - Uses get()/post()/put()/delete() helpers
   - Handles list data directly (extractData only works for Map data)

4. **Abstract Repository** — `lib/features/{feature}/domain/repositories/{name}_repository.dart`
   - Each method returns Future<Either<Failure, T>>

5. **Repository Impl** — `lib/features/{feature}/data/repositories/{name}_repository_impl.dart`
   - with BaseRepository, uses safeCall()

6. **Use Case(s)** — `lib/features/{feature}/domain/usecases/{action}_{name}_usecase.dart`
   - implements UseCase<ReturnType, ParamsType>
   - Params class with toJson() if needed
   - Validate inputs in call(), return Left(ValidationFailure(...)) for bad input

7. **Provider** — `lib/features/{feature}/presentation/providers/{name}_provider.dart`
   - extends ChangeNotifier
   - _isLoading, _errorMessage, state getters
   - result.fold() pattern with ToastService.showError on failure
   - Guard: if (_isLoading) return; at start

8. **DI Registration** — Provide the exact lines to add in provider_setup.dart:
   - Data source in _dataSources
   - Repository in _repositories
   - Use case(s) in _useCases
   - Provider in _uiProviders

Output each file with its FULL path as a comment on the first line, like:
```dart
// lib/features/{feature}/domain/entities/{name}_entity.dart
```

Do NOT skip any file. Do NOT use placeholder comments.
```

---

## Example: What you paste to AI

Here's a real filled-out example:

```
You are implementing a new API feature in the Eduverse Flutter project (Clean Architecture + Provider).

## Project context
- Base URL: AppConfig.baseUrl = http://108.181.195.154:3000/api/v1/
- All API responses wrap in { "success": bool, "data": {...} | [...], "message": "..." }
- Data sources extend BaseRemoteDataSource — use get(), post(), put(), delete() helpers
- Repositories mix in BaseRepository — use safeCall() to wrap data source calls
- UseCases implement UseCase<ReturnType, ParamsType>
- Providers extend ChangeNotifier
- DI is manual in lib/global/core/di/provider_setup.dart
- Auth endpoints use RAW http.Client (no Bearer token)
- Non-auth endpoints use AuthHttpClient (auto-attaches Bearer token, handles 401 refresh)
- Import paths are relative within features/, package:edtech/ for cross-feature

## API Details

Feature name: courses
Sub-feature: browse

Endpoint: GET courses

Response (JSON):
```json
{
  "success": true,
  "data": [
    { "_id": "665f...", "title": "Flutter 101", "description": "Learn Flutter", "price": 49.99 }
  ]
}
```

## Required files

Generate ALL of the following files with correct relative imports:

1. **Entity** — `lib/features/courses/domain/entities/course_entity.dart`
2. **Model** — `lib/features/courses/browse/data/models/course_model.dart`
3. **Data Source** — `lib/features/courses/browse/data/datasources/courses_remote_data_source.dart`
4. **Abstract Repository** — `lib/features/courses/browse/domain/repositories/courses_repository.dart`
5. **Repository Impl** — `lib/features/courses/browse/data/repositories/courses_repository_impl.dart`
6. **Use Case** — `lib/features/courses/browse/domain/usecases/get_courses_usecase.dart`
7. **Provider** — `lib/features/courses/browse/presentation/providers/courses_provider.dart`
8. **DI Registration** — Lines to add in provider_setup.dart
```

---

## Response Template (what AI returns)

Each file will start with a comment showing its full path:

```dart
// lib/features/courses/domain/entities/course_entity.dart
class CourseEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final double price;

  const CourseEntity({
    required this.id,
    required this.title,
    this.description,
    required this.price,
  });

  @override
  List<Object?> get props => [id, title, description, price];
}
```

Simply copy each file's content into the path shown in the comment.

---

## Important Rules

1. **List responses**: When `data` is an array `[...]`, handle it directly — `extractData()` won't work
2. **Auth vs non-auth**: Auth endpoints (login, register, etc.) go BEFORE the `http.Client` override in DI
3. **Token persistence**: Do NOT save tokens inside `fold()` callback — do it outside
4. **Loading guard**: Always check `if (_isLoading) return;` at method start in providers
5. **Fold callbacks**: Keep them synchronous — `await` goes OUTSIDE the `fold()` block

---

## Key Files Reference

| File | Path |
|------|------|
| Base HTTP helpers | `lib/global/core/data/base_remote_data_source.dart` |
| Base repository mixin | `lib/global/core/data/base_repository.dart` |
| UseCase interface | `lib/global/core/usecase/usecase.dart` |
| Failure types | `lib/global/core/error/failures.dart` |
| Auth HTTP client | `lib/global/core/services/auth_http_client.dart` |
| Token persistence | `lib/global/core/services/token_service.dart` |
| SnackBar messages | `lib/global/core/services/toast_service.dart` |
| App config | `lib/global/core/config/app_config.dart` |
| DI registry | `lib/global/core/di/provider_setup.dart` |
