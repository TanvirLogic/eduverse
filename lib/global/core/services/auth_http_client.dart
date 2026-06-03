import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../error/failures.dart';
import 'logger_service.dart';
import 'token_service.dart';

/// [http.Client] wrapper that auto-injects Bearer tokens, intercepts 401s,
/// refreshes the token, and retries the request. Auth endpoints (auth/) are
/// passed through unmodified to avoid refresh loops.
///
/// On refresh failure, clears all tokens and throws [SessionExpiredFailure].
/// Uses `implements` (not `extends`) — [http.Client] has only factory
/// constructors, making subclassing impossible.
class AuthHttpClient implements http.Client {
  final http.Client _inner;
  final TokenService _tokenService;

  /// Whether a token refresh is currently in progress.
  bool _isRefreshing = false;

  /// Completers waiting for the current refresh to finish.
  final List<_PendingRequest> _pending = [];

  AuthHttpClient({
    required http.Client inner,
    required TokenService tokenService,
  }) : _inner = inner,
       _tokenService = tokenService;

  // ── Auth endpoint detection ──────────────────────────────────────────

  /// Public auth endpoints that do NOT require a Bearer token and should
  /// never trigger 401 interception / token refresh.
  static const _noAuthPaths = <String>{
    'auth/login',
    'auth/register',
    'auth/forgot-password',
    'auth/verify-reset-otp',
    'auth/reset-password',
    'auth/google',
    'auth/verify-email',
    'auth/resend-email-verification',
  };

  String _relativePath(Uri url) {
    final basePath = Uri.parse(AppConfig.baseUrl).path;
    final path = url.path;
    return path.startsWith(basePath)
        ? path.substring(basePath.length)
        : path;
  }

  /// Returns `true` if [url] is a public auth endpoint that should
  /// bypass token injection and 401 interception.
  bool _isNoAuthEndpoint(Uri url) {
    final relative = _relativePath(url);
    return _noAuthPaths.contains(relative);
  }

  // ── Core send() — the interceptor ────────────────────────────────────

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final isNoAuth = _isNoAuthEndpoint(request.url);

    // ── Authenticated endpoints: attach the current access token ──────
    if (!isNoAuth) {
      final token = await _tokenService.getAccessToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }

    // Send the request
    final response = await _inner.send(request);

    // If not 401, return immediately
    if (response.statusCode != 401) return response;

    // No-auth endpoints (login, register, etc.) never retry on 401
    if (isNoAuth) return response;

    // 401 — attempt token refresh
    AppLogger.w(
      'AuthHttpClient: received 401 for ${request.url}, '
      'attempting token refresh',
    );

    final refreshSuccess = await _refreshToken();

    if (!refreshSuccess) {
      // Refresh failed — clear tokens and force logout
      await _tokenService.clearTokens();
      throw const SessionExpiredFailure(
        'Session expired. Please log in again.',
      );
    }

    // Retry the original request with the new token
    final newToken = await _tokenService.getAccessToken();
    if (newToken != null) {
      final retryRequest = _cloneRequest(request);
      retryRequest.headers['Authorization'] = 'Bearer $newToken';
      return _inner.send(retryRequest);
    }

    // No token after a "successful" refresh — treat as expired
    throw const SessionExpiredFailure('Session expired. Please log in again.');
  }

  // ── Token refresh (with concurrency coalescing) ─────────────────────

  /// Refreshes the access token. Multiple concurrent 401s are coalesced
  /// so that only one refresh network call is made.
  Future<bool> _refreshToken() async {
    if (_isRefreshing) {
      // Another refresh is in progress — wait for it
      final completer = Completer<bool>();
      _pending.add(_PendingRequest(completer));
      return completer.future;
    }

    _isRefreshing = true;
    var refreshSuccess = false;

    try {
      final refreshToken = await _tokenService.getRefreshToken();
      if (refreshToken == null) return false;

      // Use _inner directly — never re-enter AuthHttpClient for the
      // refresh call itself.
      final response = await _inner.post(
        Uri.parse('${AppConfig.baseUrl}auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refreshToken': refreshToken}),
      );

      // Any non-200 response (including 401) means refresh failed
      if (response.statusCode != 200) {
        AppLogger.w('AuthHttpClient: refresh returned ${response.statusCode}');
        return false;
      }

      final body = json.decode(response.body) as Map<String, dynamic>;
      if (body['success'] != true) return false;

      final data = body['data'] as Map<String, dynamic>?;
      if (data == null) return false;

      final newAccess = data['accessToken']?.toString();
      final newRefresh = data['refreshToken']?.toString();
      if (newAccess == null || newRefresh == null) return false;

      await _tokenService.saveTokens(
        accessToken: newAccess,
        refreshToken: newRefresh,
      );

      AppLogger.i('AuthHttpClient: token refreshed successfully');
      return true;
    } catch (e) {
      AppLogger.e('AuthHttpClient: token refresh failed — $e');
      return false;
    } finally {
      _isRefreshing = false;
      // Resolve all pending waiters with the actual refresh result.
      for (final p in _pending) {
        p.completer.complete(refreshSuccess);
      }
      _pending.clear();
    }
  }

  // ── Convenience HTTP method overrides ───────────────────────────────

  @override
  Future<http.Response> get(Uri url, {Map<String, String>? headers}) async {
    final request = http.Request('GET', url);
    if (headers != null) request.headers.addAll(headers);
    final streamed = await send(request);
    return http.Response.fromStream(streamed);
  }

  @override
  Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) async {
    final request = http.Request('POST', url);
    if (headers != null) request.headers.addAll(headers);
    if (body != null) request.body = body.toString();
    final streamed = await send(request);
    return http.Response.fromStream(streamed);
  }

  @override
  Future<http.Response> put(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) async {
    final request = http.Request('PUT', url);
    if (headers != null) request.headers.addAll(headers);
    if (body != null) request.body = body.toString();
    final streamed = await send(request);
    return http.Response.fromStream(streamed);
  }

  @override
  Future<http.Response> patch(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) async {
    final request = http.Request('PATCH', url);
    if (headers != null) request.headers.addAll(headers);
    if (body != null) request.body = body.toString();
    final streamed = await send(request);
    return http.Response.fromStream(streamed);
  }

  @override
  Future<http.Response> delete(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) async {
    final request = http.Request('DELETE', url);
    if (headers != null) request.headers.addAll(headers);
    if (body != null) request.body = body.toString();
    final streamed = await send(request);
    return http.Response.fromStream(streamed);
  }

  @override
  Future<http.Response> head(Uri url, {Map<String, String>? headers}) async {
    final request = http.Request('HEAD', url);
    if (headers != null) request.headers.addAll(headers);
    final streamed = await send(request);
    return http.Response.fromStream(streamed);
  }

  @override
  Future<String> read(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    return response.body;
  }

  @override
  Future<Uint8List> readBytes(Uri url, {Map<String, String>? headers}) async {
    final response = await get(url, headers: headers);
    return response.bodyBytes;
  }

  // ── Helpers ─────────────────────────────────────────────────────────

  /// Clones an [http.BaseRequest] so the original can be retried with
  /// updated headers.
  http.BaseRequest _cloneRequest(http.BaseRequest original) {
    final cloned = http.Request(original.method, original.url);
    cloned.headers.addAll(original.headers);
    if (original is http.Request && original.bodyBytes.isNotEmpty) {
      cloned.bodyBytes = original.bodyBytes;
    }
    return cloned;
  }

  @override
  void close() {
    _inner.close();
  }
}

/// Internal helper to represent a request waiting for a token refresh.
class _PendingRequest {
  final Completer<bool> completer;
  _PendingRequest(this.completer);
}
