# API Implementation Guide — Eduverse

> A complete practical reference for implementing any API endpoint.

**Base URL:** `AppConfig.baseUrl` = `http://108.181.195.154:3000/api/v1/`

---

## Easiest Integration (Quick Start)

Follow these minimal steps to integrate any API feature into the project with the least friction. This assumes you already have `BaseRemoteDataSource`, `BaseRepository` and `ToastService` available.

1. Register the minimal DI entries (raw `http.Client`, `TokenService`, `AuthHttpClient` override):

```dart
// provider_setup.dart (snippet)
Provider<http.Client>(create: (_) => http.Client()),
Provider<TokenService>(create: (_) => TokenService()),
ProxyProvider2<http.Client, TokenService, AuthHttpClient>(
  update: (_, rawClient, tokenService, __) =>
      AuthHttpClient(inner: rawClient, tokenService: tokenService),
),
// Override http.Client to use AuthHttpClient for non-auth data sources
ProxyProvider<AuthHttpClient, http.Client>(
  update: (_, authClient, __) => authClient,
),
```

2. Add a minimal remote data source extending `BaseRemoteDataSource`:

```dart
class CourseRemoteDataSource extends BaseRemoteDataSource {
  CourseRemoteDataSource({required http.Client client}) : super(client: client);

  Future<List<CourseModel>> getCourses() async {
    final response = await get('courses');
    final raw = response['data'] as List<dynamic>? ?? [];
    return raw.map((e) => CourseModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
```

3. Implement repository + use case using `safeCall` (keep logic thin):

```dart
class CourseRepositoryImpl with BaseRepository implements CourseRepository {
  final CourseRemoteDataSource remote;
  CourseRepositoryImpl({required this.remote});

  Future<Either<Failure, List<CourseEntity>>> getCourses() =>
      safeCall(() => remote.getCourses());
}

class GetCoursesUseCase implements UseCase<List<CourseEntity>, NoParams> {
  final CourseRepository repository;
  GetCoursesUseCase(this.repository);
  Future<Either<Failure, List<CourseEntity>>> call(NoParams p) => repository.getCourses();
}
```

4. Register the data source, repository and use case in DI and add a `ChangeNotifier` provider for UI consumption.

5. In UI, use the provider and call `ToastService.showError(failure.message)` on failures. Prefer `ToastService.friendlyMessage(...)` for inline text.

Outcome: following these five steps gives a working, minimal integration path for any new endpoint with predictable error handling and token/auth behavior.


## Table of Contents

1. [API Response Reference](#1-api-response-reference)
2. [Project Structure](#2-project-structure)
3. [Recipe: Simple CRUD Endpoint](#3-recipe-simple-crud-endpoint)
4. [Recipe: Auth Endpoint](#4-recipe-auth-endpoint)
5. [Recipe: Image Upload](#5-recipe-image-upload)
6. [Recipe: Paginated List](#6-recipe-paginated-list)
7. [Recipe: Search / Filter](#7-recipe-search--filter)
8. [Recipe: File Download](#8-recipe-file-download)
9. [DI Registration Guide](#9-di-registration-guide)
10. [Error Handling Reference](#10-error-handling-reference)
11. [Common Mistakes](#11-common-mistakes)

---

## 1. API Response Reference

### ✅ 1a. Success — Single Object

```json
{
  "success": true,
  "data": {
    "_id": "665f1a2b3c4d5e6f7a8b9c0d",
    "name": "John Doe",
    "email": "john@example.com",
    "role": "STUDENT"
  },
  "message": "Profile fetched successfully"
}
```

**Usage:** Call `extractData(body)` → returns the `data` map. Then `MyModel.fromJson(data)`.

### ✅ 1b. Success — List (Array)

```json
{
  "success": true,
  "data": [
    { "_id": "...", "title": "Course 1", "price": 49.99 },
    { "_id": "...", "title": "Course 2", "price": 79.99 }
  ]
}
```

**Usage:** `extractData(body)` returns `{}` because `data` is a `List`, not a `Map`. You must handle list data **directly in the data source**:

```dart
final response = await get('courses');
final rawData = response['data'] as List<dynamic>? ?? [];
return rawData.map((e) => CourseModel.fromJson(e)).toList();
```

### ✅ 1c. Success — Paginated List

```json
{
  "success": true,
  "data": {
    "items": [
      { "_id": "...", "title": "Course 1" },
      { "_id": "...", "title": "Course 2" }
    ],
    "total": 42,
    "page": 1,
    "limit": 10,
    "totalPages": 5
  }
}
```

**Usage:** `extractData(body)` returns the data map. Extract list from `data['items']`, pagination metadata from `data['page']`, `data['totalPages']`, etc.

### ✅ 1d. Success — Empty / Void

```json
{ "success": true, "data": {}, "message": "Profile updated" }
```

**Usage:** `extractData(body)` returns `{}`. Repository returns `Right(null)` or `Right(unit)`.

### ✅ 1e. Success — With Token (Login)

```json
{
  "success": true,
  "data": {
    "user": { "_id": "...", "email": "...", "role": "STUDENT" },
    "accessToken": "eyJhbGciOiJIUzI1NiIs...",
    "refreshToken": "eyJhbGciOiJIUzI1NiIs..."
  }
}
```

**Usage:** `UserModel.fromJson(data['user'], token: data['accessToken'], refreshToken: data['refreshToken'])`.

### ✅ 1f. Error — Server Error

```json
{
  "success": false,
  "message": "Invalid email or password",
  "data": {}
}
```

**Usage:** `extractData(body)` throws `ServerFailure('Invalid email or password')`.

### ✅ 1g. Error — Validation Errors

```json
{
  "success": false,
  "message": "Validation failed",
  "errors": {
    "email": ["Email is required"],
    "password": ["Password must be at least 8 characters"]
  }
}
```

**Usage:** `extractData(body)` extracts the first error message from `errors` map and throws `ServerFailure('Email is required')`.

### ✅ 1h. Error — 401 Unauthorized

```json
{
  "success": false,
  "message": "Unauthorized",
  "data": {}
}
```

**Usage:** If sent to a non-auth endpoint, `AuthHttpClient` catches the 401 status code and automatically tries token refresh. If refresh fails → `SessionExpiredFailure` → force logout.

### ✅ 1i. Error — Network / Timeout

```json
// Not a JSON response — SocketException or TimeoutException
```

**Usage:** `BaseRemoteDataSource` catches these and wraps in `ServerFailure`. `ToastService` maps them to user-friendly messages:

| Exception | User Message |
|-----------|-------------|
| `SocketException` | "Unable to connect. Please check your internet connection." |
| `TimeoutException` | "The server is taking too long to respond. Please try again later." |
| `HttpException` (404) | "Requested resource not found." |
| `HttpException` (500) | "Server is currently busy. Please try again in a moment." |
| Unknown | "An unexpected error occurred. Please try again later." |

### ✅ 1j. Success — Presigned URL Upload

```json
{
  "success": true,
  "data": {
    "uploadUrl": "https://s3.ap-south-1.amazonaws.com/...?AWSAccessKeyId=...&Signature=...",
    "fileUrl": "https://eduverse-uploads.s3.ap-south-1.amazonaws.com/avatars/uuid.jpg",
    "key": "avatars/uuid.jpg"
  }
}
```

**Usage:** Used in 2-step upload flow — get presigned URL from API, then HTTP PUT directly to S3.

---

## 2. Project Structure

Every feature must follow Clean Architecture. Use this template when creating a new feature:

```
lib/features/{feature_name}/
├── data/
│   ├── datasources/
│   │   └── {feature}_remote_data_source.dart
│   ├── models/
│   │   └── {feature}_model.dart
│   ├── repositories/
│   │   └── {feature}_repository_impl.dart
│   └── mappers/
│       └── {feature}_mappers.dart          (optional)
├── domain/
│   ├── entities/
│   │   └── {feature}_entity.dart
│   ├── repositories/
│   │   └── {feature}_repository.dart
│   └── usecases/
│       ├── get_{feature}_usecase.dart
│       ├── create_{feature}_usecase.dart
│       └── update_{feature}_usecase.dart
└── presentation/
    ├── pages/
    │   └── {feature}_page.dart
    ├── providers/
    │   └── {feature}_provider.dart
    └── widgets/
        └── {feature}_widget.dart
```

**Existing features (reference):**
- `auth/` — login, register, verify, password reset, Google Sign-In
- `student/` — student profile (CRUD)
- `mentor/` — mentor profile (CRUD)
- `avatar/` — avatar & cover image upload

**Endpoint constants convention:**
```dart
// lib/features/{feature}/data/datasources/{feature}_endpoints.dart
class FeatureEndpoints {
  static const String list = 'feature/list';
  static const String get = 'feature/';     // + id
  static const String create = 'feature/create';
  static const String update = 'feature/';  // + id
  static const String delete = 'feature/';  // + id
}
```

---

## 3. Recipe: Simple CRUD Endpoint

### Step 1 — Entity

```dart
// features/courses/domain/entities/course_entity.dart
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

### Step 2 — Model

```dart
// features/courses/data/models/course_model.dart
class CourseModel extends CourseEntity {
  const CourseModel({
    required super.id,
    required super.title,
    super.description,
    required super.price,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) => CourseModel(
    id: json['_id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    description: json['description']?.toString(),
    price: (json['price'] as num?)?.toDouble() ?? 0.0,
  );

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'price': price,
  };
}
```

### Step 3 — Data Source

```dart
// features/courses/data/datasources/course_remote_data_source.dart
class CourseRemoteDataSource extends BaseRemoteDataSource {
  CourseRemoteDataSource({required http.Client client}) : super(client: client);

  Future<List<CourseModel>> getCourses() async {
    final response = await get('courses');
    final rawData = response['data'] as List<dynamic>? ?? [];
    return rawData.map((e) => CourseModel.fromJson(e)).toList();
  }

  Future<CourseModel> getCourse(String id) async {
    final response = await get('courses/$id');
    final data = extractData(response);
    return CourseModel.fromJson(data);
  }

  Future<CourseModel> createCourse(Map<String, dynamic> body) async {
    final response = await post('courses/create', body: body);
    final data = extractData(response);
    return CourseModel.fromJson(data);
  }

  Future<CourseModel> updateCourse(String id, Map<String, dynamic> body) async {
    final response = await put('courses/$id', body: body);
    final data = extractData(response);
    return CourseModel.fromJson(data);
  }

  Future<void> deleteCourse(String id) async {
    await delete('courses/$id');
  }
}
```

### Step 4 — Abstract Repository

```dart
// features/courses/domain/repositories/course_repository.dart
abstract class CourseRepository {
  Future<Either<Failure, List<CourseEntity>>> getCourses();
  Future<Either<Failure, CourseEntity>> getCourse(String id);
  Future<Either<Failure, CourseEntity>> createCourse(Map<String, dynamic> body);
  Future<Either<Failure, CourseEntity>> updateCourse(String id, Map<String, dynamic> body);
  Future<Either<Failure, void>> deleteCourse(String id);
}
```

### Step 5 — Repository Implementation

```dart
// features/courses/data/repositories/course_repository_impl.dart
class CourseRepositoryImpl with BaseRepository implements CourseRepository {
  final CourseRemoteDataSource remoteDataSource;

  CourseRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CourseEntity>>> getCourses() =>
      safeCall(() => remoteDataSource.getCourses());

  @override
  Future<Either<Failure, CourseEntity>> getCourse(String id) =>
      safeCall(() => remoteDataSource.getCourse(id));

  @override
  Future<Either<Failure, CourseEntity>> createCourse(Map<String, dynamic> body) =>
      safeCall(() => remoteDataSource.createCourse(body));

  @override
  Future<Either<Failure, CourseEntity>> updateCourse(String id, Map<String, dynamic> body) =>
      safeCall(() => remoteDataSource.updateCourse(id, body));

  @override
  Future<Either<Failure, void>> deleteCourse(String id) =>
      safeCall(() => remoteDataSource.deleteCourse(id));
}
```

### Step 6 — Use Case

```dart
// features/courses/domain/usecases/get_courses_usecase.dart
class GetCoursesUseCase implements UseCase<List<CourseEntity>, NoParams> {
  final CourseRepository repository;
  GetCoursesUseCase(this.repository);

  @override
  Future<Either<Failure, List<CourseEntity>>> call(NoParams params) async {
    return repository.getCourses();
  }
}
```

With params and validation:
```dart
// features/courses/domain/usecases/create_course_usecase.dart
class CreateCourseParams {
  final String title;
  final String? description;
  final double price;
  CreateCourseParams({
    required this.title,
    this.description,
    required this.price,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'price': price,
  };
}

class CreateCourseUseCase implements UseCase<CourseEntity, CreateCourseParams> {
  final CourseRepository repository;
  CreateCourseUseCase(this.repository);

  @override
  Future<Either<Failure, CourseEntity>> call(CreateCourseParams params) async {
    if (params.title.isEmpty) {
      return Left(ValidationFailure('Course title is required'));
    }
    if (params.price <= 0) {
      return Left(ValidationFailure('Price must be greater than zero'));
    }
    return repository.createCourse(params.toJson());
  }
}
```

### Step 7 — Provider

```dart
// features/courses/presentation/providers/course_provider.dart
class CourseProvider extends ChangeNotifier {
  final GetCoursesUseCase getCoursesUseCase;
  final CreateCourseUseCase createCourseUseCase;

  CourseProvider({
    required this.getCoursesUseCase,
    required this.createCourseUseCase,
  });

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<CourseEntity>? _courses;
  List<CourseEntity>? get courses => _courses;

  Future<void> loadCourses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getCoursesUseCase(NoParams());

    result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
        notifyListeners();
      },
      (data) {
        _isLoading = false;
        _courses = data;
        notifyListeners();
      },
    );
  }

  Future<void> createCourse(String title, String? description, double price) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await createCourseUseCase(
      CreateCourseParams(title: title, description: description, price: price),
    );

    result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
        notifyListeners();
      },
      (course) {
        _isLoading = false;
        _courses?.add(course);
        ToastService.showSuccess('Course created successfully');
        notifyListeners();
      },
    );
  }
}
```

### Step 8 — UI

```dart
Consumer<CourseProvider>(
  builder: (context, provider, _) {
    if (provider.isLoading) return const Center(child: CircularProgressIndicator());
    if (provider.courses == null) return const Text("No courses");
    return ListView.builder(
      itemCount: provider.courses!.length,
      itemBuilder: (context, index) => ListTile(
        title: Text(provider.courses![index].title),
        subtitle: Text("\$${provider.courses![index].price}"),
      ),
    );
  },
)
```

---

## 4. Recipe: Auth Endpoint

Auth endpoints are special because they use the **raw** `http.Client` (no Bearer token, no 401 interception).

### Register (pattern for any auth mutation)

**API Request:**
```
POST {baseUrl}auth/register
Body: {"name": "...", "email": "...", "password": "...", "role": "STUDENT"}
```

**API Response:**
```json
{
  "success": true,
  "data": { "userId": "665f...", "email": "john@example.com" },
  "message": "Registration successful. Please verify your email."
}
```

**Data Source method:**
```dart
Future<UserModel> register(Map<String, dynamic> body) async {
  final response = await post('auth/register', body: body);
  final data = extractData(response);
  return UserModel(
    id: data['userId']?.toString() ?? '',
    email: data['email']?.toString() ?? '',
    firstName: data['first_name']?.toString() ?? '',
    lastName: data['last_name']?.toString() ?? '',
    token: '',                   // No token on register
    refreshToken: '',
  );
}
```

### Login (returns tokens)

**Data Source method:**
```dart
Future<UserModel> login(String email, String password) async {
  final response = await post('auth/login', body: {'email': email, 'password': password});

  // Special sentinel — backend returns this message for unverified email
  if (response['message']?.toString().contains('Email not verified') == true) {
    throw ServerFailure('EMAIL_NOT_VERIFIED');
  }

  final data = extractData(response);
  return UserModel.fromJson(
    data['user'] as Map<String, dynamic>,
    token: data['accessToken']?.toString() ?? '',
    refreshToken: data['refreshToken']?.toString() ?? '',
  );
}
```

**Provider (token persistence outside fold):**
```dart
final result = await loginUseCase(LoginParams(email: email, password: password));

result.fold(
  (failure) {
    _isLoginLoading = false;
    _errorMessage = failure.message;
    ToastService.showError(failure.message);
    notifyListeners();
  },
  (user) async {
    // ──── CRITICAL: await outside fold() ────
    await _saveTokens(user);
    await _saveUserRole(user);
    appPreferences.saveLastEmail(email);

    _isLoginLoading = false;
    _user = user;
    ToastService.showSuccess('Welcome back!');

    // Navigate to home
    if (mounted) Navigator.pushReplacementNamed(context, AppRoutes.home);
    notifyListeners();
  },
);
```

### Complete list of auth endpoints:

| Endpoint | Method | Body | Returns |
|----------|--------|------|---------|
| `auth/login` | POST | email, password | User + tokens |
| `auth/register` | POST | name, email, password, role, dob, gender, phone | userId (no tokens) |
| `auth/google` | POST | idToken, role | User + tokens |
| `auth/verify-email` | POST | email, code | accessToken, refreshToken |
| `auth/resend-email-verification` | POST | email | message |
| `auth/forgot-password` | POST | email | message |
| `auth/verify-reset-otp` | POST | email, code | message |
| `auth/reset-password` | POST | email, code, password | message |
| `auth/refresh` | POST | refreshToken | accessToken, refreshToken |
| `auth/logout` | POST | refreshToken | message |

---

## 5. Recipe: Image Upload (Presigned URL)

This is a **3-step** flow used by avatar & cover upload. Copy-paste this pattern for any image upload feature.

### Backend API calls:

| Step | Endpoint | Method | Body | Response |
|------|----------|--------|------|----------|
| 1 | `profile/{type}/upload-url` | POST | `{filename, contentType}` | `{uploadUrl, fileUrl, key}` |
| 2 | `{uploadUrl}` (S3) | PUT | File bytes (streamed) | 200 OK |
| 3 | `profile/{type}/confirm` | PUT | `{fileUrl}` | `{success: true}` |

### Step 1 — Get Presigned URL (Data Source)

```dart
Future<AvatarUploadUrlModel> getUploadUrl(GetAvatarUploadUrlParams params) async {
  final response = await post('profile/avatar/upload-url', body: params.toJson());
  final data = extractData(response);
  return AvatarUploadUrlModel.fromJson(data);
}
```

### Step 2 — Upload to S3 (Provider, NOT data source)

Uses raw `http.Client` directly (bypasses API envelope):

```dart
Future<void> uploadToS3(String url, XFile file) async {
  final uri = Uri.parse(url);
  final bytes = await file.readAsBytes();
  final request = http.MultipartRequest('PUT', uri)
    ..headers['Content-Type'] = _contentType(file.name)
    ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: file.name));

  final streamedResponse = await request.send().timeout(Duration(seconds: 120));
  if (streamedResponse.statusCode != 200) {
    throw HttpException('S3 upload failed (${streamedResponse.statusCode})');
  }
}
```

**With progress tracking (64KB chunks):**
```dart
final fileStream = http.ByteStream.fromBytes(bytes);
final totalBytes = bytes.length;
int offset = 0;

final request = http.StreamedRequest('PUT', uri);
request.headers['Content-Type'] = _contentType(file.name);
request.headers['Content-Length'] = totalBytes.toString();

fileStream.listen(
  (chunk) {
    request.sink.add(chunk);
    offset += chunk.length;
    _uploadProgress = offset / totalBytes;
    notifyListeners();
  },
  onDone: () => request.sink.close(),
);
```

### Step 3 — Confirm Upload (Data Source)

```dart
Future<void> confirmUpload(String fileUrl) async {
  await put('profile/avatar/confirm', body: {'fileUrl': fileUrl});
}
```

**Full provider flow:**
```dart
Future<void> uploadImage() async {
  // 1. Pick image (max 4096px to prevent OOM)
  final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 4096, maxHeight: 4096);
  if (file == null) return;

  _isLoading = true;
  notifyListeners();

  // 2. Crop (optional)
  final cropped = await ImageCropper().cropImage(sourcePath: file.path, ...);
  if (cropped == null) { _isLoading = false; notifyListeners(); return; }

  // 3. Get upload URL
  final urlResult = await getUploadUrlUseCase(GetAvatarUploadUrlParams(filename: '...', contentType: '...'));

  urlResult.fold(
    (failure) { _isLoading = false; ToastService.showError(failure.message); notifyListeners(); },
    (uploadData) async {
      // 4. Upload to S3
      try { await _uploadToS3(uploadData.uploadUrl, XFile(cropped.path)); }
      catch (e) { _isLoading = false; ToastService.showError('Upload failed'); notifyListeners(); return; }

      // 5. Confirm
      final confirmResult = await confirmUploadUseCase(ConfirmAvatarUploadParams(fileUrl: uploadData.fileUrl));
      confirmResult.fold(
        (failure) { _isLoading = false; ToastService.showError(failure.message); notifyListeners(); },
        (_) { _isLoading = false; ToastService.showSuccess('Upload complete!'); notifyListeners(); },
      );
    },
  );
}
```

---

## 6. Recipe: Paginated List

### API format expected:

```
GET courses?page=1&limit=10
```

```json
{
  "success": true,
  "data": {
    "items": [{ "_id": "...", "title": "..." }],
    "total": 42,
    "page": 1,
    "limit": 10,
    "totalPages": 5
  }
}
```

### Data Source

```dart
class PaginatedResult<T> {
  final List<T> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasMore;

  PaginatedResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasMore,
  });
}

Future<PaginatedResult<CourseModel>> getCourses(int page, {int limit = 10}) async {
  final response = await get('courses?page=$page&limit=$limit');
  final data = extractData(response);

  final items = (data['items'] as List<dynamic>?)
      ?.map((e) => CourseModel.fromJson(e))
      .toList() ?? [];

  return PaginatedResult(
    items: items,
    total: data['total'] as int? ?? 0,
    page: data['page'] as int? ?? page,
    limit: data['limit'] as int? ?? limit,
    totalPages: data['totalPages'] as int? ?? 0,
    hasMore: (data['page'] as int? ?? page) < (data['totalPages'] as int? ?? 0),
  );
}
```

### Repository

```dart
@override
Future<Either<Failure, PaginatedResult<CourseEntity>>> getCourses(int page, {int limit = 10}) =>
    safeCall(() => remoteDataSource.getCourses(page, limit: limit));
```

### Provider (infinite scroll)

```dart
List<CourseEntity>? _courses;
bool _isLoadingMore = false;
bool get isLoadingMore => _isLoadingMore;
bool _hasMore = true;

Future<void> loadCourses({bool refresh = false}) async {
  if (refresh) {
    _currentPage = 1;
    _courses = null;
    _hasMore = true;
  }

  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  final result = await getCoursesUseCase(PaginationParams(page: _currentPage, limit: 10));

  result.fold(
    (failure) { ... },
    (data) {
      _isLoading = false;
      _hasMore = data.hasMore;
      _courses = refresh ? data.items : [...?_courses, ...data.items];
      _currentPage++;
      notifyListeners();
    },
  );
}

Future<void> loadMore() async {
  if (_isLoadingMore || !_hasMore) return;
  _isLoadingMore = true;
  notifyListeners();
  await loadCourses();
  _isLoadingMore = false;
  notifyListeners();
}
```

### UI (with scroll detection)

```dart
NotificationListener<ScrollNotification>(
  onNotification: (scrollInfo) {
    if (scrollInfo is ScrollEndNotification && scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 100) {
      provider.loadMore();
    }
    return false;
  },
  child: ListView.builder(
    itemCount: provider.courses!.length + (provider.isLoadingMore ? 1 : 0),
    itemBuilder: (context, index) {
      if (index == provider.courses!.length) {
        return const Center(child: CircularProgressIndicator());
      }
      return ListTile(title: Text(provider.courses![index].title));
    },
  ),
)
```

---

## 7. Recipe: Search / Filter

### API format:

```
GET courses/search?q=machine+learning&level=beginner&sortBy=price&order=asc
```

### Data Source

```dart
Future<List<CourseModel>> searchCourses({
  required String query,
  String? level,
  String? sortBy,
  String? order,
}) async {
  final params = <String, String>{
    'q': query,
    if (level != null) 'level': level,
    if (sortBy != null) 'sortBy': sortBy,
    if (order != null) 'order': order,
  };
  final queryString = Uri(queryParameters: params).query;
  final response = await get('courses/search?$queryString');
  final rawData = response['data'] as List<dynamic>? ?? [];
  return rawData.map((e) => CourseModel.fromJson(e)).toList();
}
```

### Use Case

```dart
class SearchCoursesParams {
  final String query;
  final String? level;
  final String? sortBy;
  final String? order;

  SearchCoursesParams({
    required this.query,
    this.level,
    this.sortBy,
    this.order,
  });
}

class SearchCoursesUseCase implements UseCase<List<CourseEntity>, SearchCoursesParams> {
  final CourseRepository repository;
  SearchCoursesUseCase(this.repository);

  @override
  Future<Either<Failure, List<CourseEntity>>> call(SearchCoursesParams params) async {
    if (params.query.trim().isEmpty) {
      return Left(ValidationFailure('Search query cannot be empty'));
    }
    return repository.searchCourses(params);
  }
}
```

### Provider (debounced search)

```dart
Timer? _debounce;

void onSearchChanged(String query) {
  _debounce?.cancel();
  _debounce = Timer(const Duration(milliseconds: 500), () {
    searchCourses(query);
  });
}

Future<void> searchCourses(String query) async { ... }
```

---

## 8. Recipe: File Download

### API format:

```
GET courses/665f.../download/material.pdf
```

Response: Binary file stream (not JSON).

### Data Source

```dart
Future<List<int>> downloadFile(String courseId, String fileName) async {
  final endpoint = 'courses/$courseId/download/$fileName';
  final uri = Uri.parse('${AppConfig.baseUrl}$endpoint');

  // Use the injected client (which may be AuthHttpClient for auth headers)
  final response = await client.get(uri, headers: defaultHeaders);

  if (response.statusCode != 200) {
    throw ServerFailure('Download failed (${response.statusCode})');
  }

  return response.bodyBytes;
}
```

### Save to device (Provider)

```dart
Future<void> downloadAndSave(String courseId, String fileName) async {
  _isDownloading = true;
  notifyListeners();

  final result = await downloadUseCase(DownloadParams(courseId: courseId, fileName: fileName));

  result.fold(
    (failure) {
      _isDownloading = false;
      ToastService.showError(failure.message);
      notifyListeners();
    },
    (bytes) async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);
      _isDownloading = false;
      ToastService.showSuccess('Downloaded: $fileName');
      notifyListeners();
    },
  );
}
```

---

## 9. DI Registration Guide

### Registration order (is critical!)

```dart
static final List<SingleChildWidget> _externalDependencies = [
  // 1. Raw http.Client first (for auth data sources)
  Provider<http.Client>(create: (_) => http.Client()),
  Provider<TokenService>(create: (_) => TokenService()),

  // 2. AuthHttpClient wraps raw client
  ProxyProvider2<http.Client, TokenService, AuthHttpClient>(
    update: (_, rawClient, tokenService, __) =>
        AuthHttpClient(inner: rawClient, tokenService: tokenService),
  ),
];

static final List<SingleChildWidget> _dataSources = [
  // 3. Auth data source gets RAW client (no 401 interception)
  ProxyProvider<http.Client, AuthRemoteDataSource>(...),

  // 4. Override: all subsequent http.Client → AuthHttpClient
  ProxyProvider<AuthHttpClient, http.Client>(
    update: (_, authClient, __) => authClient,
  ),

  // 5. All other data sources get AuthHttpClient
  ProxyProvider<http.Client, StudentRemoteDataSource>(...),
  ProxyProvider<http.Client, MentorRemoteDataSource>(...),
  ProxyProvider<http.Client, AvatarRemoteDataSource>(...),

  // New feature data source goes here:
  // ProxyProvider<http.Client, CourseRemoteDataSource>(...),
];

static final List<SingleChildWidget> _repositories = [
  ProxyProvider<AuthRemoteDataSource, AuthRepository>(...),
  ProxyProvider<StudentRemoteDataSource, StudentRepository>(...),
  ProxyProvider<MentorRemoteDataSource, MentorRepository>(...),
  ProxyProvider<AvatarRemoteDataSource, AvatarRepository>(...),
  // ProxyProvider<CourseRemoteDataSource, CourseRepository>(...),
];

static final List<SingleChildWidget> _useCases = [
  // ... existing use cases
  // ProxyProvider<CourseRepository, GetCoursesUseCase>(...),
  // ProxyProvider<CourseRepository, CreateCourseUseCase>(...),
];

static final List<SingleChildWidget> _uiProviders = [
  // ... existing providers
  // ChangeNotifierProvider(create: (context) => CourseProvider(
  //   getCoursesUseCase: Provider.of<GetCoursesUseCase>(context, listen: false),
  //   createCourseUseCase: Provider.of<CreateCourseUseCase>(context, listen: false),
  // )),
];
```

### Template for adding a new feature to DI

Find the right section in `_dataSources`, `_repositories`, `_useCases`, or `_uiProviders` and add your entry following the existing pattern. For each layer, you add:

```
_dataSources:   DataSource (1 line)
_repositories:  Repository (1 line)
_useCases:      Each use case (1 line each)
_uiProviders:   Provider widget (1-15 lines depending on dependencies)
```

---

## 10. Error Handling Reference

### Where errors are caught:

```
┌─────────────┐
│   UI Page   │  ← Consumer / context.watch shows error via provider.state
├─────────────┤
│  Provider   │  ← result.fold(failure → set error + ToastService.showError)
├─────────────┤
│  Use Case   │  ← Left(ValidationFailure('...')) for bad input
├─────────────┤
│  Repository │  ← safeCall() catches all exceptions → wraps in Failure
├─────────────┤
│ Data Source │  ← extractData() throws ServerFailure for API errors
├─────────────┤
│  AuthHttp   │  ← 401 intercepted → refresh → retry / SessionExpiredFailure
└─────────────┘
```

### You MUST handle these in every provider pattern:

| Step | Code | What to show user |
|------|------|-------------------|
| Loading start | `_isLoading = true; _errorMessage = null; notifyListeners();` | Spinner |
| Success | `_isLoading = false; _data = data; notifyListeners();` | Data + optional ToastService.showSuccess |
| Failure | `_isLoading = false; _errorMessage = failure.message; ToastService.showError(...); notifyListeners();` | Red snackbar |
| Empty/null | Check `_data == null || _data.isEmpty` | "No items found" |
| Already loading | Guard: `if (_isLoading) return;` | Ignore duplicate calls |

---

## 11. Common Mistakes

| # | Mistake | Fix |
|---|---------|-----|
| 1 | `await` inside `result.fold()` callback | Extract sync result in `fold()`, `await` **after** the `fold()` block |
| 2 | Using `extends UseCase` instead of `implements` | Always `implements UseCase<Type, Params>` |
| 3 | `$e` in user-facing error messages | Write user-friendly text. `ToastService._getFriendlyMessage()` auto-sanitizes, but don't rely on it in use cases |
| 4 | Raw `SnackBar` / `ScaffoldMessenger.of(context)` | Use `ToastService.showSuccess/Error/Info()` |
| 5 | Hardcoded URLs | Always use `AppConfig.baseUrl` + endpoint constant |
| 6 | Forgetting to register DI in correct order | Auth data source before the `http.Client` override; non-auth after |
| 7 | `provider.courses!.length` in build without checking null | Use `if (provider.isLoading)` guard or `??` fallback |
| 8 | Not handling `isEmpty` vs `null` for lists | `List<CourseEntity>? _courses` — check both: `if (_courses == null || _courses!.isEmpty)` |
| 9 | Missing `_isCropping` flag for ImageCropper | Prevents double-call crash on Android 16 |
| 10 | Not capping `maxWidth: 4096` in image_picker | Prevents OOM on large images |
| 11 | `Provider.of<T>(context)` in build without `listen: false` | Use `Consumer<T>` or context.watch/context.read from provider package |
| 12 | Token save inside `fold()` callback | Tokens won't persist because `fold()` doesn't await. Save **outside** fold() |
| 13 | Multiple sequential API calls without loading guards | `if (_isLoading) return;` at start of each method |

---

## Quick Reference: Key Files

| File | Path |
|------|------|
| Base HTTP helpers | `lib/global/core/data/base_remote_data_source.dart` |
| Base repository mixin | `lib/global/core/data/base_repository.dart` |
| UseCase interface | `lib/global/core/usecase/usecase.dart` |
| Failure types | `lib/global/core/error/failures.dart` |
| Auth HTTP client (401) | `lib/global/core/services/auth_http_client.dart` |
| Token persistence | `lib/global/core/services/token_service.dart` |
| SnackBar messages | `lib/global/core/services/toast_service.dart` |
| App config | `lib/global/core/config/app_config.dart` |
| DI registry | `lib/global/core/di/provider_setup.dart` |
| Auth endpoints enum | `lib/features/auth/data/datasources/auth_endpoints.dart` |
| Full auth example | `lib/features/auth/data/datasources/auth_remote_data_source.dart` |
| Full profile example | `lib/features/student/data/datasources/student_remote_data_source.dart` |
| Image upload example | `lib/features/avatar/data/datasources/avatar_remote_data_source.dart` |

*Last updated: 2026-05-26*
