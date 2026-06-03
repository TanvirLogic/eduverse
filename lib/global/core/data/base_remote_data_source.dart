import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../error/failures.dart';
import '../services/logger_service.dart';

/// Base class for remote data sources providing common HTTP helpers.
///
/// Subclasses call [get], [post], [put] and parse responses with
/// [extractData].  Override [defaultHeaders] if a Bearer token (or other
/// custom headers) is needed for a particular data source.
class BaseRemoteDataSource {
  final http.Client client;

  BaseRemoteDataSource({required this.client});

  // ── Override in subclasses to add auth headers ─────────────────────────

  /// Default headers sent with every request.
  Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
  };

  // ── HTTP verbs ─────────────────────────────────────────────────────────

  /// Sends a GET request and returns the parsed JSON body.
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? extraHeaders,
  }) async {
    final url = '${AppConfig.baseUrl}$endpoint';
    final headers = {
      ...defaultHeaders,
      if (extraHeaders != null) ...extraHeaders,
    };
    AppLogger.logRequest('GET', url);

    try {
      final response = await client
          .get(Uri.parse(url), headers: headers)
          .timeout(AppConfig.requestTimeout);

      AppLogger.logResponse('GET', url, response.statusCode, response.body);
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (e) {
      AppLogger.logError('GET', url, e.toString());
      if (e is TimeoutException) throw const ServerFailure('timeout');
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  /// Sends a POST request and returns the parsed JSON body.
  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? extraHeaders,
  }) async {
    final url = '${AppConfig.baseUrl}$endpoint';
    final headers = {
      ...defaultHeaders,
      if (extraHeaders != null) ...extraHeaders,
    };
    AppLogger.logRequest('POST', url, body: body);

    try {
      final response = await client
          .post(
            Uri.parse(url),
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(AppConfig.requestTimeout);

      AppLogger.logResponse('POST', url, response.statusCode, response.body);
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (e) {
      AppLogger.logError('POST', url, e.toString());
      if (e is TimeoutException) throw ServerFailure('timeout');
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  /// Sends a PUT request and returns the parsed JSON body.
  Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? extraHeaders,
  }) async {
    final url = '${AppConfig.baseUrl}$endpoint';
    final headers = {
      ...defaultHeaders,
      if (extraHeaders != null) ...extraHeaders,
    };
    AppLogger.logRequest('PUT', url, body: body);

    try {
      final response = await client
          .put(
            Uri.parse(url),
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(AppConfig.requestTimeout);

      AppLogger.logResponse('PUT', url, response.statusCode, response.body);
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (e) {
      AppLogger.logError('PUT', url, e.toString());
      if (e is TimeoutException) throw const ServerFailure('timeout');
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  // ── Response parsing ──────────────────────────────────────────────────

  /// Parses the common `{ success, data, message, errors }` envelope.
  ///
  /// Throws [ServerFailure] when `success` is not `true`.
  Map<String, dynamic> extractData(Map<String, dynamic> responseBody) {
    if (responseBody['success'] == true) {
      return responseBody['data'] as Map<String, dynamic>? ?? {};
    }

    final message = responseBody['message']?.toString() ?? 'Request failed';

    // Handle validation errors structure
    if (responseBody['errors'] != null) {
      final errors = responseBody['errors'] as Map<String, dynamic>;
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) {
          throw ServerFailure(value.first.toString());
        }
      }
    }
    throw ServerFailure(message);
  }
}
