import 'dart:convert';
import 'package:edtech/global/core/config/app_config.dart';
import 'package:edtech/global/core/services/logger_service.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../../../../global/core/error/failures.dart';
import 'auth_endpoints.dart';

/// Interface for Remote Authentication Data Source
abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(Map<String, dynamic> userData);
  Future<UserModel> verifyEmail(String email, String code);
  Future<String> resendEmailVerification(String email);
  Future<Map<String, String>> refreshToken(String refreshToken);
  Future<void> logout(String refreshToken);
  Future<void> forgotPassword(String email);
  Future<void> verifyResetOtp(String email, String code);
  Future<void> resetPassword(String email, String code, String newPassword);
  Future<UserModel> signInWithGoogle(String idToken, String role);
}

/// Implementation of Remote Authentication Data Source using HTTP
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSourceImpl({required this.client});

  // ── Helper: shared request logic ──────────────────────────────────────

  /// Sends a POST request, logs it, and returns parsed JSON.
  /// Throws [ServerFailure] on error.
  Future<Map<String, dynamic>> _post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final url = '${AppConfig.baseUrl}$endpoint';
    AppLogger.logRequest('POST', url, body: body);
    try {
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: body != null ? json.encode(body) : null,
          )
          .timeout(AppConfig.requestTimeout);

      AppLogger.logResponse('POST', url, response.statusCode, response.body);
      return json.decode(response.body) as Map<String, dynamic>;
    } catch (e) {
      AppLogger.logError('POST', url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  /// Parses the common success/data envelope and returns the data map.
  Map<String, dynamic> _extractData(Map<String, dynamic> responseBody) {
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

  // ── Auth endpoints ────────────────────────────────────────────────────

  @override
  Future<UserModel> login(String email, String password) async {
    final body = await _post(
      AuthEndpoints.login,
      body: {'email': email, 'password': password},
    );

    if (body['success'] != true) {
      final message = body['message']?.toString() ?? '';
      if (message.contains('Email not verified')) {
        throw ServerFailure('EMAIL_NOT_VERIFIED');
      }
    }

    final data = _extractData(body);
    return UserModel.fromJson(
      data['user'] as Map<String, dynamic>,
      token: data['accessToken'],
      refreshToken: data['refreshToken'],
    );
  }

  @override
  Future<UserModel> register(Map<String, dynamic> userData) async {
    final body = await _post(AuthEndpoints.register, body: userData);
    final data = _extractData(body);

    return UserModel(
      id: data['userId']?.toString() ?? '',
      email: userData['email'] ?? '',
      firstName: userData['first_name'] ?? '',
      lastName: userData['last_name'] ?? '',
      token: '',
    );
  }

  @override
  Future<UserModel> verifyEmail(String email, String code) async {
    final body = await _post(
      AuthEndpoints.verifyEmail,
      body: {'email': email, 'code': code},
    );
    final data = _extractData(body);

    return UserModel(
      id: '',
      email: email,
      firstName: '',
      lastName: '',
      token: data['accessToken'],
      refreshToken: data['refreshToken'],
    );
  }

  @override
  Future<String> resendEmailVerification(String email) async {
    final body = await _post(
      AuthEndpoints.resendEmailVerification,
      body: {'email': email},
    );
    _extractData(body);
    // Return the API message (e.g. "A New OTP sent" or "Email is already verified")
    return body['message']?.toString() ?? 'Verification code sent';
  }

  @override
  Future<Map<String, String>> refreshToken(String refreshToken) async {
    final body = await _post(
      AuthEndpoints.refreshToken,
      body: {'refreshToken': refreshToken},
    );
    final data = _extractData(body);

    return {
      'accessToken': data['accessToken']?.toString() ?? '',
      'refreshToken': data['refreshToken']?.toString() ?? '',
    };
  }

  @override
  Future<void> logout(String refreshToken) async {
    final body = await _post(
      AuthEndpoints.logout,
      body: {'refreshToken': refreshToken},
    );
    _extractData(body);
  }

  @override
  Future<void> forgotPassword(String email) async {
    final body = await _post(
      AuthEndpoints.forgotPassword,
      body: {'email': email},
    );
    _extractData(body);
  }

  @override
  Future<void> verifyResetOtp(String email, String code) async {
    final body = await _post(
      AuthEndpoints.verifyResetOtp,
      body: {'email': email, 'code': code},
    );
    _extractData(body);
  }

  @override
  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    final body = await _post(
      AuthEndpoints.resetPassword,
      body: {'email': email, 'code': code, 'newPassword': newPassword},
    );
    _extractData(body);
  }

  @override
  Future<UserModel> signInWithGoogle(String idToken, String role) async {
    final body = await _post(
      AuthEndpoints.googleAuth,
      body: {'idToken': idToken, 'role': role},
    );
    final data = _extractData(body);

    final userJson = data['user'] as Map<String, dynamic>? ?? {};
    return UserModel.fromJson(
      userJson,
      token: data['accessToken'],
      refreshToken: data['refreshToken'],
    );
  }
}
