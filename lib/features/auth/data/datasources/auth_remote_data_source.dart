import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../../../../global/core/error/failures.dart';

/// Interface for Remote Authentication Data Source
abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(Map<String, dynamic> userData);
  Future<UserModel> verifyEmail(String email, String code);
  Future<Map<String, String>> refreshToken(String refreshToken);
  Future<void> logout(String refreshToken);
  Future<void> forgotPassword(String email);
  Future<void> verifyResetOtp(String email, String code);
  Future<void> resetPassword(String email, String code, String newPassword);
}

/// Implementation of Remote Authentication Data Source using HTTP
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSourceImpl({required this.client});

  static const String _v1BaseUrl = 'http://108.181.195.154:3000/api/v1/';

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await client.post(
        Uri.parse('${_v1BaseUrl}auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == true) {
        // Response: { "success": true, "data": { "user": {...}, "accessToken": "...", "refreshToken": "..." }, ... }
        final data = responseBody['data'];
        final userJson = data['user'] as Map<String, dynamic>;
        return UserModel(
          id: userJson['id'].toString(),
          email: userJson['email'],
          firstName: '', // Backend only provides email/role/id
          lastName: '',
          token: data['accessToken'],
          refreshToken: data['refreshToken'],
          role: userJson['role'] == 'STUDENT' ? 0 : 1, // Mapping role string to int if needed
        );
      } else if (response.statusCode == 401 || responseBody['statusCode'] == 401) {
        // Handle unverified email or invalid credentials
        final message = responseBody['message']?.toString() ?? '';
        if (message.contains('Email not verified')) {
          throw ServerFailure('EMAIL_NOT_VERIFIED');
        }
        throw ServerFailure(message.isNotEmpty ? message : 'Invalid credentials');
      } else {
        throw ServerFailure(responseBody['message'] ?? 'Login failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> register(Map<String, dynamic> userData) async {
    try {
      final response = await client.post(
        Uri.parse('${_v1BaseUrl}auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(userData),
      ).timeout(const Duration(seconds: 10));

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode == 201 && responseBody['success'] == true) {
        // Response: { "success": true, "statusCode": 201, "message": "...", "data": { "userId": 8 }, "errors": null }
        final data = responseBody['data'];
        return UserModel(
          id: data['userId'].toString(),
          email: userData['email'],
          firstName: userData['name'].toString().split(' ').first,
          lastName: userData['name'].toString().split(' ').length > 1 
              ? userData['name'].toString().split(' ').sublist(1).join(' ') 
              : '',
        );
      } else if (response.statusCode == 409 || responseBody['statusCode'] == 409) {
        // Handle 409: { "success": false, "statusCode": 409, "message": "Email already registered", ... }
        throw ServerFailure(responseBody['message'] ?? 'Email already registered');
      } else {
        throw ServerFailure(responseBody['message'] ?? 'Registration failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> verifyEmail(String email, String code) async {
    try {
      final response = await client.post(
        Uri.parse('${_v1BaseUrl}auth/verify-email'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'code': code}),
      ).timeout(const Duration(seconds: 10));

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if ((response.statusCode == 200 || response.statusCode == 201) && responseBody['success'] == true) {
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
        throw ServerFailure(responseBody['message'] ?? 'Invalid or expired OTP');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }

  @override
  Future<Map<String, String>> refreshToken(String refreshToken) async {
    try {
      final response = await client.post(
        Uri.parse('${_v1BaseUrl}auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refreshToken': refreshToken}),
      ).timeout(const Duration(seconds: 10));

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode == 200 && responseBody['success'] == true) {
        // Response: { "success": true, "data": { "accessToken": "...", "refreshToken": "..." }, ... }
        final data = responseBody['data'];
        return {
          'accessToken': data['accessToken'],
          'refreshToken': data['refreshToken'],
        };
      } else if (response.statusCode == 401 || responseBody['statusCode'] == 401) {
        throw ServerFailure(responseBody['message'] ?? 'Invalid or expired refresh token');
      } else {
        throw ServerFailure(responseBody['message'] ?? 'Token refresh failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }

  @override
  Future<void> logout(String refreshToken) async {
    try {
      final response = await client.post(
        Uri.parse('${_v1BaseUrl}auth/logout'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refreshToken': refreshToken}),
      ).timeout(const Duration(seconds: 10));

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if ((response.statusCode != 200 && response.statusCode != 201) || responseBody['success'] != true) {
        throw ServerFailure(responseBody['message'] ?? 'Logout failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    try {
      final response = await client.post(
        Uri.parse('${_v1BaseUrl}auth/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      ).timeout(const Duration(seconds: 10));

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode != 200 || responseBody['success'] != true) {
        throw ServerFailure(responseBody['message'] ?? 'Forgot password request failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }

  @override
  Future<void> verifyResetOtp(String email, String code) async {
    try {
      final response = await client.post(
        Uri.parse('${_v1BaseUrl}auth/verify-reset-otp'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'code': code}),
      ).timeout(const Duration(seconds: 10));

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode != 200 || responseBody['success'] != true) {
        throw ServerFailure(responseBody['message'] ?? 'OTP verification failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }

  @override
  Future<void> resetPassword(String email, String code, String newPassword) async {
    try {
      final response = await client.post(
        Uri.parse('${_v1BaseUrl}auth/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'code': code,
          'newPassword': newPassword,
        }),
      ).timeout(const Duration(seconds: 10));

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode != 200 || responseBody['success'] != true) {
        throw ServerFailure(responseBody['message'] ?? 'Password reset failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }
}
