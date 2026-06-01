# Project Performance Planner — Eduverse

> Use this document when adding features, integrating APIs, or refactoring. It describes
> the app's current performance posture and the patterns to follow so the app stays smooth.

---

## 1. Current Architecture Overview

| Aspect | Current State |
|--------|---------------|
| State Management | Provider (ChangeNotifier + ProxyProvider) via `ProviderSetup` |
| Networking | `http` package, singleton `http.Client`, `AuthHttpClient` wraps/ intercepts 401s |
| HTTP Timeout | 30s (`AppConfig.requestTimeout`) |
| Retry | 401 token refresh only — no retry for timeouts / 5xx |
| Image Loading | Raw `NetworkImage` / `Image.network` — **no cache** |
| SVG Rendering | Custom `SvgImage` widget loads via `rootBundle.loadString` + data URI — **inefficient** |
| JSON Parsing | Synchronous `json.decode` / `json.encode` on main isolate |
| App Lifecycle | **Not handled** — no `WidgetsBindingObserver` |
| Scrollables | Mix of builder / non-builder — acceptable for current data sizes |
| Controllers | `TextEditingController` / `FocusNode` — **all disposed** ✅ |
| Code Splitting | None — all routes eagerly imported |
| Tab Pages | `IndexedStack` — all 4 pages always in memory |

---

## 2. Prioritized Action Items

### P0 — Must Fix Before Production

#### 2.1 Add image caching via `cached_network_image`

All `NetworkImage` / `Image.network` usages download the full image every time the widget
rebuilds. For avatars, covers, course thumbnails, and review avatars this causes unnecessary
network traffic and visible re-loading.

**Files to update:**

| File | Line | Current | Replace With |
|------|------|---------|--------------|
| `lib/features/hub/presentation/pages/hub_page.dart` | 164 | `NetworkImage(avatarUrl)` | `CachedNetworkImageProvider(avatarUrl)` |
| `lib/features/courses/presentation/widgets/course_reviews_tab_view.dart` | 75 | `NetworkImage(imageUrl)` | `CachedNetworkImageProvider(imageUrl)` |
| `lib/features/profile/mentor/presentation/widgets/mentor_hero_banner.dart` | 62 | `NetworkImage(coverUrl!)` | `CachedNetworkImageProvider(coverUrl!)` |
| `lib/features/profile/mentor/presentation/widgets/mentor_hero_banner.dart` | 181 | `NetworkImage(avatarUrl!)` | `CachedNetworkImageProvider(avatarUrl!)` |
| `lib/features/profile/student/presentation/widgets/profile_header_card.dart` | 45 | `NetworkImage(student.avatarUrl!)` | `CachedNetworkImageProvider(student.avatarUrl!)` |
| `lib/features/profile/student/presentation/widgets/completed_courses_list.dart` | 37 | `Image.network(item.image)` | `CachedNetworkImage(...)` |
| `lib/features/profile/student/presentation/widgets/video_list_section.dart` | 235 | `Image.network(video.image)` | `CachedNetworkImage(...)` |
| `lib/features/profile/avatar/presentation/pages/full_screen_image_viewer.dart` | 47-84 | `Image.network(...)` | `CachedNetworkImage(...)` |

**Pattern to follow:**

```dart
// Instead of:
CircleAvatar(backgroundImage: NetworkImage(url))

// Use:
CircleAvatar(backgroundImage: CachedNetworkImageProvider(url))

// Instead of:
Image.network(url, fit: BoxFit.cover)

// Use:
CachedNetworkImage(imageUrl: url, fit: BoxFit.cover, placeholder: (_, __) => shimmerPlaceholder)
```

**Package**: Add `cached_network_image: ^3.4.0` to `pubspec.yaml`.

---

#### 2.2 Fix `SvgImage` widget — use `SvgPicture.asset` instead

`lib/global/core/widgets/svg_image.dart` loads the SVG file as a raw string via
`rootBundle.loadString()`, URL-encodes the entire string, wraps it in a data URI, then passes
it to `Image.network()` which re-decodes it. This is CPU-intensive and memory-heavy.

**Fix**: Replace with `SvgPicture.asset()` which is already available (`flutter_svg` is a dependency).

```dart
// Instead of custom SvgImage:
SvgImage(height: 24, width: 24, path: 'assets/icons/nav_hub.svg')

// Use:
SvgPicture.asset('assets/icons/nav_hub.svg', height: 24, width: 24)
```

---

#### 2.3 Fix `Provider.of<AuthProvider>(context)` without `listen: false` in `register_page.dart:151`

This causes the **entire 600-line registration form** to rebuild on every `AuthProvider` state
change (loading spinner, validation errors, etc.).

```dart
// BAD — line 151:
final authProvider = Provider.of<AuthProvider>(context);

// GOOD:
final authProvider = Provider.of<AuthProvider>(context, listen: false);
```

Then wrap only the parts that need to react (submit button loading state, error text) in
`Consumer<AuthProvider>` instead.

---

#### 2.4 Add app lifecycle handling via `WidgetsBindingObserver`

The app has no lifecycle awareness. A global observer should be added to:

- Refresh tokens when the app resumes from background.
- Pause/resume video playback.
- Save critical draft state (e.g., course upload form) on app pause.
- Clear sensitive data from memory when app is backgrounded.

**Files to create/update:**

| Action | Details |
|--------|---------|
| Create `lib/global/core/services/app_lifecycle_observer.dart` | Single `ChangeNotifier` that exposes `isPaused` / `isResumed` / `isDetached` |
| Register in `ProviderSetup._externalDependencies` | `Provider<AppLifecycleObserver>(create: (_) => AppLifecycleObserver()..start())` |
| Wire in `main.dart` | Wrap `MaterialApp` with `Consumer<AppLifecycleObserver>` to handle lifecycle |

**Pattern:**

```dart
class AppLifecycleObserver extends ChangeNotifier implements WidgetsBindingObserver {
  AppLifecycleState? _state;
  AppLifecycleState? get state => _state;

  void start() => WidgetsBinding.instance.addObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _state = state;
    notifyListeners();
    if (state == AppLifecycleState.resumed) {
      // Trigger token refresh check
    } else if (state == AppLifecycleState.paused) {
      // Save drafts, pause videos
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
```

---

#### 2.5 Move JSON parsing off the main isolate for large payloads

`json.decode(response.body)` and `json.encode(body)` in `BaseRemoteDataSource` run
synchronously on the UI thread. For large profiles with videos + courses + social links,
this can cause frame drops.

**Fix**: Use `compute()` (from `flutter/foundation.dart`) for decoding:

```dart
// In BaseRemoteDataSource, add:
import 'package:flutter/foundation.dart';

Future<Map<String, dynamic>> get(String endpoint, ...) async {
  final response = await client.get(...).timeout(AppConfig.requestTimeout);
  // Use compute for JSON parsing
  return await compute(_parseJson, response.body);
}

static Map<String, dynamic> _parseJson(String body) {
  return json.decode(body) as Map<String, dynamic>;
}
```

**Note**: Only needed if profiles routinely exceed ~50KB of JSON. Monitor with actual API
responses before implementing — premature optimization adds complexity.

---

### P1 — Should Fix Before Feature Growth

#### 2.6 Add retry logic for transient network failures

Currently only 401s are retried. Timeouts, 5xx, and connection errors fail immediately.

**Approach 1** (recommended): Add retry in `BaseRemoteDataSource` with exponential backoff.

```dart
Future<Map<String, dynamic>> _retryableCall(
  Future<http.Response> Function() call,
  {int maxRetries = 2},
) async {
  for (var attempt = 0; attempt <= maxRetries; attempt++) {
    try {
      final response = await call().timeout(AppConfig.requestTimeout);
      return _handleResponse(response);
    } on SocketException catch (_) {
      if (attempt == maxRetries) rethrow;
      await Future.delayed(Duration(seconds: 1 << attempt)); // 1s, 2s
    } on TimeoutException catch (_) {
      if (attempt == maxRetries) rethrow;
      await Future.delayed(Duration(seconds: 1 << attempt));
    }
  }
  throw ServerFailure('Request failed after $maxRetries retries');
}
```

**Approach 2**: Use `retry` package for cleaner retry semantics.

---

#### 2.7 Extract inline `LinearGradient` and `TextStyle` objects to `const`

Multiple build methods recreate `LinearGradient` and `TextStyle` objects on every frame:

| Location | What |
|----------|------|
| `courses_page.dart` ~291-295 | `LinearGradient(colors: [0xFF2564EA, 0xFF134BBF])` |
| `course_details_page.dart` ~114-119 | LinearGradient for thumbnail overlay |
| `enrolled_course_page.dart` ~131-135 | LinearGradient for thumbnail overlay |
| `auth_button.dart` | `LinearGradient` in every button build |
| All GoogleFonts usages in build | `GoogleFonts.urbanist(fontSize: ..., color: ...)` |

```dart
// BAD — re-created on every build:
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(colors: [Color(0xFF2564EA), Color(0xFF134BBF)]),
  ),
)

// GOOD — created once:
const _kPrimaryGradient = LinearGradient(
  colors: [Color(0xFF2564EA), Color(0xFF134BBF)],
);
```

---

#### 2.8 Narrow `Consumer<T>` scope to prevent oversized rebuilds

Several pages wrap their entire body in a single `Consumer<T>`, causing the full page to
rebuild when any state changes.

| File | Current | Fix |
|------|---------|-----|
| `student_profile_page.dart` ~54 | `Consumer<StudentProfileProvider>` wraps entire `_ProfileBody` | Wrap only sections that depend on profile data (name, avatar, videos, courses). The page structure (titles, layout) shouldn't rebuild. |
| `mentor_profile_page.dart` ~64 | Same | Same |
| `course_details_page.dart` ~37 | `Consumer<CourseDetailProvider>` wraps entire body | Wrap only sections that depend on course data |
| `enrolled_course_page.dart` ~35 | Same | Same |
| `profile_editing_page.dart` ~269 | `Consumer<EditProfileProvider>` wraps entire form | Wrap only loading overlay and error text |
| `hub_page.dart` ~37-38 | `context.watch` for profile data rebuilds entire HubPage | Move to `Consumer` wrapping only `_HubHeader` |

---

### P2 — Fix When Time Permits

#### 2.9 Lazy-load tab pages instead of `IndexedStack`

`MainNavShell` uses `IndexedStack` which builds and keeps all 4 pages in memory.
For low-memory devices, consider strategy below.

**Option A**: Replace with `PageView` (no-op on tabs that aren't visible).

**Option B**: Keep `IndexedStack` but add `AutomaticKeepAliveClientMixin`-style
lazy initialization so expensive pages (HubPage with profile fetch) only load data
on first visit.

**Recommended**: Keep `IndexedStack` for now but ensure each page's `initState` is
minimal. The current approach is fine until the app has 6+ tabs or complex pages.

---

#### 2.10 Add shimmer / skeleton loading states for all API-driven pages

Currently, most pages show a `CircularProgressIndicator` while loading. Replace with
shimmer skeletons for a perceived-performance boost:

- `StudentProfilePage` — skeleton for header card + video row + course list
- `HubPage` — skeleton for header + settings groups
- `CoursesPage` — skeleton for course cards
- `SocialPage` — skeleton for posts

**Package**: `shimmer: ^3.0.0` (already commonly used with `cached_network_image`).

---

#### 2.11 Bypass `AuthHttpClient` for static assets / CDN images

The `AuthHttpClient` attaches a Bearer token to every outgoing request, including
`NetworkImage` requests to CDN URLs (avatars, course thumbnails, video posters).
This is unnecessary overhead and may cause CORS/preflight issues.

**Fix**: In `AuthHttpClient.send()`, add a bypass for known CDN domains:

```dart
static final _cdnDomains = RegExp(r'(cloudfront\.net|s3\.amazonaws\.com|unsplash\.com)');

@override
Future<http.StreamedResponse> send(http.BaseRequest request) {
  final url = request.url.toString();
  if (_cdnDomains.hasMatch(url)) {
    return _inner.send(request);
  }
  // ... normal auth flow
}
```

---

#### 2.12 Debounce search input in SocialPage

`social_page.dart` calls `setState` on every keystroke, rebuilding the entire page.
For search, add debouncing:

```dart
Timer? _debounce;

void _onSearchChanged(String query) {
  _debounce?.cancel();
  _debounce = Timer(const Duration(milliseconds: 300), () {
    // Trigger actual search
    setState(() => _searchQuery = query);
  });
}

@override
void dispose() {
  _debounce?.cancel();
  _searchController.dispose();
  super.dispose();
}
```

---

## 3. API Integration Patterns

Use these when implementing the full backend.

### 3.1 Data Fetching

```dart
// ── Provider method pattern ──
Future<void> fetchSomeData() async {
  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  final result = await someUseCase(Params(...));
  result.fold(
    (failure) {
      _isLoading = false;
      _errorMessage = failure.message;
      ToastService.showError(failure.message);
      notifyListeners();
    },
    (data) {
      _isLoading = false;
      _data = data;
      notifyListeners();
    },
  );
}
```

### 3.2 List Pagination

For any list that could grow beyond 50 items (courses, videos, reviews, posts):

```dart
class MyListProvider extends ChangeNotifier {
  int _page = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  List<Item> _items = [];

  Future<void> fetchInitial() async { ... }

  Future<void> fetchMore() async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    final result = await fetchItemsUseCase(PageParams(page: _page + 1));
    result.fold(
      (failure) { /* handle error */ },
      (page) {
        _page++;
        _items.addAll(page.items);
        _hasMore = page.hasMore;
        _isLoadingMore = false;
        notifyListeners();
      },
    );
  }
}
```

### 3.3 Optimistic Updates

For toggles, likes, follows — update the UI immediately, then revert on failure:

```dart
Future<void> toggleLike(String postId) async {
  final index = _posts.indexWhere((p) => p.id == postId);
  if (index == -1) return;

  final original = _posts[index];
  _posts[index] = original.copyWith(isLiked: !original.isLiked);
  notifyListeners();

  final result = await toggleLikeUseCase(ToggleLikeParams(postId));
  result.fold(
    (failure) {
      _posts[index] = original; // revert
      notifyListeners();
      ToastService.showError(failure.message);
    },
    (_) { /* keep optimistic update */ },
  );
}
```

### 3.4 Caching Strategy

| Data Type | Cache Strategy | TTL |
|-----------|---------------|-----|
| User profile (own) | In-memory (provider) + pull-to-refresh | Session |
| Courses list | In-memory + on-screen refresh | 5 min |
| Course details | In-memory + pull-to-refresh | Session |
| Social feed | In-memory + paginated | 2 min |
| Avatars / covers | `CachedNetworkImage` (disk cache) | Unlimited |
| Static assets | `CachedNetworkImage` | Unlimited |
| API responses (rarely-changing) | `in_memory_cache` package with TTL | 10-30 min |

### 3.5 Error Handling Priorities

| Error Type | User-facing Action | Technical Action |
|-----------|-------------------|-----------------|
| 401 Unauthorized | "Session expired — logging out" | Clear tokens, navigate to login |
| 403 Forbidden | "You don't have permission" | Show disabled UI |
| 404 Not Found | "Not found" | Show error state |
| 422 Validation | Show field-level errors | Keep form data |
| 429 Rate Limit | "Too many requests — try later" | Show countdown timer |
| 5xx Server Error | "Something went wrong — try again" | Show error + retry button |
| Timeout / Network | "Check your connection" | Show offline state + retry |
| SocketException | "No internet connection" | Show offline banner |

---

## 4. Widget-Level Optimizations

### 4.1 Use `const` aggressively

```dart
// Extract theme colors once, not per build:
const _primaryGradient = LinearGradient(
  colors: [Color(0xFF2564EA), Color(0xFF134BBF)],
);

// Extract repeat text styles:
const _headingStyle = TextStyle(fontSize: 20, fontWeight: FontWeight.w600);
const _bodyStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w400);
```

### 4.2 Prefer `Consumer<T>` over `context.watch` for large trees

```dart
// BAD — entire page rebuilds on any profile change:
@override
Widget build(BuildContext context) {
  final profile = context.watch<StudentProfileProvider>().profile;
  return Column(children: [ /* 50+ widgets */ ]);
}

// GOOD — only the header rebuilds:
@override
Widget build(BuildContext context) {
  return Column(children: [
    Consumer<StudentProfileProvider>(
      builder: (_, provider, __) => _Header(profile: provider.profile),
    ),
    // ... rest don't rebuild
  ]);
}
```

### 4.3 Always use `listen: false` when reading providers in callbacks

```dart
// In button onPressed:
onPressed: () {
  // CORRECT:
  context.read<AuthProvider>().login(...);
  // WRONG (rebuilds parent on every state change):
  context.watch<AuthProvider>().login(...);
}
```

### 4.4 Use `ListView.builder` / `GridView.builder` for any list > 10 items

```dart
// BAD — all items built upfront:
Column(children: List.generate(items.length, (i) => ItemWidget(items[i])))

// GOOD — lazy, on-demand:
ListView.builder(itemCount: items.length, itemBuilder: (_, i) => ItemWidget(items[i]))
```

### 4.5 Disposed controllers

Always dispose in `State.dispose()`:

```dart
@override
void dispose() {
  _searchController.dispose();
  _focusNode.dispose();
  _animationController.dispose();
  super.dispose();
}
```

---

## 5. Monitoring & Profiling

### 5.1 Add performance markers before shipping

```dart
final stopwatch = Stopwatch()..start();
final result = await repository.fetchData();
stopwatch.stop();
LoggerService.log('fetchData took ${stopwatch.elapsedMilliseconds}ms');
```

### 5.2 Use Flutter DevTools regularly

| Tool | When |
|------|------|
| Performance overlay | During scrolling and list rendering |
| Memory view | After navigating through 5+ pages |
| Network tab | During initial load and pagination |
| Rebuild count | When adding new `Consumer` / `context.watch` |

### 5.3 Check for rebuild storms

Mark every `Consumer.builder` and `build()` method with a `print` during development:

```dart
builder: (context, provider, _) {
  debugPrint('Rebuilding: ProfileHeader');
  return Text(provider.profile?.name ?? '');
}
```

---

## 6. Dependency / Bundle Size

| Package | Size | Purpose | Keep? |
|---------|------|---------|-------|
| `dartz` | ~200KB | `Either<Failure, T>` | ✅ Keep — core architecture |
| `http` | ~120KB | Networking | ✅ Keep |
| `flutter_secure_storage` | ~80KB | Token storage | ✅ Keep |
| `shared_preferences` | ~60KB | Preferences | ✅ Keep |
| `google_fonts` | ~50KB | Urbanist font | ⚠️ Can be replaced with bundled .ttf for faster initial render |
| `flutter_svg` | ~180KB | SVG rendering | ✅ Keep (but fix SvgImage widget) |
| `video_player` | ~400KB | Video playback | ✅ Keep — feature requirement |
| `image_picker` | ~200KB | Photo selection | ✅ Keep |
| `image_cropper` | ~80KB | Crop UI | ✅ Keep |
| `google_sign_in` | ~300KB | Google auth | ✅ Keep |
| `dotted_border` | ~20KB | Crop overlay guide | ✅ Keep |
| `logger` | ~40KB | Debug logging | ⚠️ Remove or disable in release builds |
| `url_launcher` | ~60KB | Open social links | ✅ Keep |

**Note**: `SvgImage` (`lib/global/core/widgets/svg_image.dart`) currently doesn't use
`flutter_svg` at all — it implements raw SVG→data-URI→Image.network, which means the
`flutter_svg` dependency is only used by asset-loaded SVGs elsewhere. Fixing the widget to
use `SvgPicture.asset` would actually remove duplicated logic.

---

## 7. Quick Wins (Implement First)

| # | Task | Effort | Impact | Depends On |
|---|------|--------|--------|------------|
| 1 | Add `cached_network_image` and replace all `NetworkImage` usages | 2h | High — eliminates redundant downloads | pubspec.yaml |
| 2 | Fix `SvgImage` to use `SvgPicture.asset` | 30min | Medium — reduces CPU on SVG rendering | None |
| 3 | Fix `Provider.of` without `listen: false` in register_page | 15min | High — stops 600-line rebuild on every keystroke | None |
| 4 | Extract inline `LinearGradient` / `TextStyle` to `const` | 1h | Medium — reduces GC pressure | None |
| 5 | Add app lifecycle observer | 1h | Medium — prepares for token refresh, video pause | None |
| 6 | Add debounce to social page search | 15min | Medium — reduces rebuilds during typing | None |
| 7 | Add retry with backoff to `BaseRemoteDataSource` | 1h | Medium — better UX on flaky connections | None |

---

## Notification Feature (WIP)

### Current Behavior (Bell Icon — Top-Right of Courses Page)

| Interaction | Action |
|-------------|--------|
| **Tap** | Navigate to in-app `/notifications` page (`NotificationsPage`) |
| **Long press** | Fire system tray notification via `flutter_local_notifications` (`showTestNotification`) |

### In-App Notifications Page (`NotificationsPage`)

- Located at `lib/features/notifications/presentation/pages/notifications_page.dart`
- Route: `AppRoutes.notifications` (`/notifications`)
- Currently uses hardcoded dummy data (`_sampleNotifications`, `_NotificationItem`)
- Each card shows: `Images.eduverseLogo` as prefix icon, title, body, timestamp (time-ago), unread dot indicator
- Bottom card: "Test Push Notification" button to trigger a system notification

### System Notification Service (`NotificationService`)

- Singleton at `lib/global/core/services/notification_service.dart`
- Uses `flutter_local_notifications: ^18.0.0`
- Channel: `test_notifications` / "Test Notifications" (Importance: high)
- Small icon: `eduverse_logo` (white silhouette on `TextColor.appColor` circle, left-aligned)
- Style: `BigTextStyleInformation` for expandable body text
- Android permission: `requestNotificationsPermission()` called on init + before each `show()`
- `AndroidManifest.xml` app label: `"Eduverse"`

### Integration Plan (Future)

1. Replace dummy data with real data from Provider (API calls)
2. Add `unread_count` badge overlay on the bell icon (use `Stack` + `Positioned`)
3. Wire `onDidReceiveNotificationResponse` callback in `NotificationService.init()` to navigate to `/notifications` when user taps system notification
4. Add pull-to-refresh on `NotificationsPage` list
5. Add "Mark all as read" action
6. Paginate notification list (see §3.2 for pattern)
7. Add push notification support (FCM) once backend is ready

---

## 8. Anti-Patterns to Avoid in Future Code

| Anti-pattern | Why | Correct approach |
|-------------|-----|-----------------|
| `context.watch<T>()` at the top of a large `build()` | Rebuilds entire widget subtree on any state change | Use `Consumer<T>` wrapping only the dependent widgets |
| `Provider.of<T>(context)` (no `listen: false`) in `initState` / callbacks | Forces the parent widget to rebuild for no reason | Always add `listen: false` in callbacks |
| `ListView(children: [...])` with dynamic item count | All items built upfront, defeats lazy rendering | Use `ListView.builder` or `ListView.separated` |
| `Image.network()` without cache | Redownloads on every rebuild | Use `CachedNetworkImage` or `CachedNetworkImageProvider` |
| Creating controllers (`TextEditingController`, `AnimationController`) without `dispose()` | Memory leak | Always `dispose()` in `State.dispose()` |
| `json.decode()` / `json.encode()` for large payloads on main thread | Blocks UI, causes frame drops | Use `compute()` for payloads > 50KB |
| Not handling app lifecycle | Videos keep playing in background, tokens expire silently | Add `WidgetsBindingObserver` |
| Inline `LinearGradient()` / `TextStyle()` in build methods | Creates garbage objects on every rebuild | Extract to `const` at file/top level |
| No pagination for list endpoints | App loads infinite data on first request | Always implement `page` / `limit` / `hasMore` |
| Not wrapping `Consumer` around loading/error states | Full page rebuild for a small spinner | Wrap only the spinner/error in `Consumer` |
