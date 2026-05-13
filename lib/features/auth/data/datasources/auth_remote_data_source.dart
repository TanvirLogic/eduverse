import 'dart:convert';
import 'package:edtech/global/core/services/logger_service.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../../../../global/core/error/failures.dart';

/// Interface for Remote Authentication Data Source
abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(Map<String, dynamic> userData);
  Future<UserModel> verifyEmail(String email, String code);
  Future<void> resendEmailVerification(String email);
  Future<Map<String, String>> refreshToken(String refreshToken);
  Future<void> logout(String refreshToken);
  Future<void> forgotPassword(String email);
  Future<void> verifyResetOtp(String email, String code);
  Future<void> resetPassword(String email, String code, String newPassword);
  Future<UserModel> signInWithGoogle(String idToken);
}

/// Implementation of Remote Authentication Data Source using HTTP
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSourceImpl({required this.client});

  static const String _v1BaseUrl = 'http://192.168.1.105/api/v1/';

  @override
  Future<UserModel> login(String email, String password) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/login';
    final Map<String, dynamic> body = {'email': email, 'password': password};

    try {
      AppLogger.logRequest(method, url, body: body);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 30)); // Reduced timeout

      AppLogger.logResponse(method, url, response.statusCode, response.body);
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (responseBody['success'] == true) {
        // Response: { "success": true, "data": { "user": {...}, "accessToken": "...", "refreshToken": "..." }, ... }
        final data = responseBody['data'];
        final userJson = data['user'] as Map<String, dynamic>;
        return UserModel(
          id: userJson['id'].toString(),
          email: userJson['email'],
          firstName: userJson['first_name'] ?? '',
          lastName: userJson['last_name'] ?? '',
          token: data['accessToken'],
          refreshToken: data['refreshToken'],
          role: userJson['role'] == 'STUDENT' ? 0 : 1,
        );
      } else if (response.statusCode == 401 ||
          responseBody['statusCode'] == 401) {
        final message = responseBody['message']?.toString() ?? '';
        if (message.contains('Email not verified')) {
          throw ServerFailure('EMAIL_NOT_VERIFIED');
        }
        throw ServerFailure(
          message.isNotEmpty ? message : 'Invalid credentials',
        );
      } else {
        throw ServerFailure(responseBody['message'] ?? 'Login failed');
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  @override
  Future<UserModel> register(Map<String, dynamic> userData) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/register';

    try {
      AppLogger.logRequest(method, url, body: userData);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(userData),
          )
          .timeout(const Duration(seconds: 30)); // Reduced timeout

      final Map<String, dynamic> responseData = json.decode(response.body);
      AppLogger.logResponse(method, url, response.statusCode, response.body);

      if (responseData['success'] == true) {
        // According to latest response, we only get userId on success
        return UserModel(
          id: responseData['data']['userId'].toString(),
          email: userData['email'] ?? '',
          firstName: userData['first_name'] ?? '',
          lastName: userData['last_name'] ?? '',
          token: '', // No token on register, needs verification
        );
      } else {
        // Handle Validation Errors based on the new structure
        if (responseData['errors'] != null) {
          final errors = responseData['errors'] as Map<String, dynamic>;
          List<String> errorMessages = [];

          errors.forEach((key, value) {
            if (value is List) {
              errorMessages.addAll(value.map((e) => e.toString()));
            }
          });

          if (errorMessages.isNotEmpty) {
            throw ServerFailure(errorMessages.first);
          }
        }
        throw ServerFailure(responseData['message'] ?? 'Registration failed');
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  @override
  Future<UserModel> verifyEmail(String email, String code) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/verify-email';
    final Map<String, dynamic> body = {'email': email, 'code': code};

    try {
      AppLogger.logRequest(method, url, body: body);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 30)); // Reduced timeout

      AppLogger.logResponse(method, url, response.statusCode, response.body);
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (responseBody['success'] == true) {
        // Response: { "success": true, "data": { "accessToken": "...", "refreshToken": "..." }, ... }
        final data = responseBody['data'];
        return UserModel(
          id: '',
          email: email,
          firstName: '',
          lastName: '',
          token: data['accessToken'],
          refreshToken: data['refreshToken'],
        );
      } else {
        // Handle 400 or other errors
        throw ServerFailure(
          responseBody['message'] ?? 'Invalid or expired OTP',
        );
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  @override
  Future<void> resendEmailVerification(String email) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/resend-email-verification';
    final Map<String, dynamic> body = {'email': email};

    try {
      AppLogger.logRequest(method, url, body: body);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 30)); // Reduced timeout

      AppLogger.logResponse(method, url, response.statusCode, response.body);
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (responseBody['success'] == true) {
        return;
      } else {
        // Handle specific error structure if needed
        throw ServerFailure(
          responseBody['message'] ?? 'Failed to resend verification code',
        );
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  @override
  Future<Map<String, String>> refreshToken(String refreshToken) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/refresh';
    final Map<String, dynamic> body = {'refreshToken': refreshToken};

    try {
      AppLogger.logRequest(method, url, body: body);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 30)); // Reduced timeout

      AppLogger.logResponse(method, url, response.statusCode, response.body);
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (responseBody['success'] == true) {
        final data = responseBody['data'];
        return {
          'accessToken': data['accessToken'],
          'refreshToken': data['refreshToken'],
        };
      } else {
        throw ServerFailure(responseBody['message'] ?? 'Token refresh failed');
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  @override
  Future<void> logout(String refreshToken) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/logout';
    final Map<String, dynamic> body = {'refreshToken': refreshToken};

    try {
      AppLogger.logRequest(method, url, body: body);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 30)); // Reduced timeout

      AppLogger.logResponse(method, url, response.statusCode, response.body);
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (responseBody['success'] != true) {
        throw ServerFailure(responseBody['message'] ?? 'Logout failed');
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/forgot-password';
    final Map<String, dynamic> body = {'email': email};

    try {
      AppLogger.logRequest(method, url, body: body);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 30)); // Reduced timeout

      AppLogger.logResponse(method, url, response.statusCode, response.body);
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (responseBody['success'] != true) {
        throw ServerFailure(
          responseBody['message'] ?? 'Forgot password request failed',
        );
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  @override
  Future<void> verifyResetOtp(String email, String code) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/verify-reset-otp';
    final Map<String, dynamic> body = {'email': email, 'code': code};

    try {
      AppLogger.logRequest(method, url, body: body);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 30)); // Reduced timeout

      AppLogger.logResponse(method, url, response.statusCode, response.body);
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (responseBody['success'] != true) {
        throw ServerFailure(
          responseBody['message'] ?? 'OTP verification failed',
        );
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  @override
  Future<void> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/reset-password';
    final Map<String, dynamic> body = {
      'email': email,
      'code': code,
      'newPassword': newPassword,
    };

    try {
      AppLogger.logRequest(method, url, body: body);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 30)); // Reduced timeout

      AppLogger.logResponse(method, url, response.statusCode, response.body);
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (responseBody['success'] != true) {
        throw ServerFailure(responseBody['message'] ?? 'Password reset failed');
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }

  @override
  Future<UserModel> signInWithGoogle(String idToken) async {
    const String method = 'POST';
    final String url = '${_v1BaseUrl}auth/google';
    final Map<String, dynamic> body = {'token': idToken};

    try {
      AppLogger.logRequest(method, url, body: body);
      final response = await client
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 30));

      AppLogger.logResponse(method, url, response.statusCode, response.body);
      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (responseBody['success'] == true) {
        final data = responseBody['data'];
        final userJson = data['user'] as Map<String, dynamic>;
        return UserModel(
          id: userJson['id'].toString(),
          email: userJson['email'],
          firstName: userJson['first_name'] ?? '',
          lastName: userJson['last_name'] ?? '',
          token: data['accessToken'],
          refreshToken: data['refreshToken'],
          role: userJson['role'] == 'STUDENT' ? 0 : 1,
        );
      } else {
        throw ServerFailure(responseBody['message'] ?? 'Google Sign-In failed');
      }
    } catch (e) {
      AppLogger.logError(method, url, e.toString());
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: Please check your internet');
    }
  }
}
