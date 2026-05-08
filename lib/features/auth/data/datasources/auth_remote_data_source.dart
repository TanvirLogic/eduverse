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
}

/// Implementation of Remote Authentication Data Source using HTTP
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSourceImpl({required this.client});

  static const String _v1BaseUrl = 'http://192.168.1.102:3000/api/v1/';

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await client.post(
        Uri.parse('${_v1BaseUrl}auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        // Success response with user data and tokens
        final userJson = responseBody['user'] as Map<String, dynamic>;
        return UserModel(
          id: userJson['id'].toString(),
          email: userJson['email'],
          firstName: '', // Backend only provides email/role/id
          lastName: '',
          token: responseBody['accessToken'],
          refreshToken: responseBody['refreshToken'],
          role: userJson['role'] == 'STUDENT' ? 0 : 1, // Mapping role string to int if needed
        );
      } else if (response.statusCode == 401) {
        // Handle unverified email
        if (responseBody['message'] != null && responseBody['message'].toString().contains('Email not verified')) {
          throw ServerFailure('EMAIL_NOT_VERIFIED');
        }
        throw ServerFailure(responseBody['message'] ?? 'Unauthorized');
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

      if (response.statusCode == 201) {
        // Response: { "message": "Registration successful. Please verify your email.", "userId": 3 }
        // We create a partial UserModel since the login data is not yet available
        return UserModel(
          id: responseBody['userId'].toString(),
          email: userData['email'],
          firstName: userData['name'].toString().split(' ').first,
          lastName: userData['name'].toString().split(' ').length > 1 
              ? userData['name'].toString().split(' ').sublist(1).join(' ') 
              : '',
        );
      } else if (response.statusCode == 409) {
        throw ServerFailure('Email already exists');
      } else {
        throw ServerFailure(responseBody['message'] ?? responseBody['msg'] ?? 'Registration failed');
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

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Response: { "message": "...", "accessToken": "...", "refreshToken": "..." }
        return UserModel(
          id: '', // Backend doesn't return ID here, can be empty or parsed from JWT if needed
          email: email,
          firstName: '',
          lastName: '',
          token: responseBody['accessToken'],
          refreshToken: responseBody['refreshToken'],
        );
      } else {
        throw ServerFailure(responseBody['message'] ?? 'Verification failed');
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

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'accessToken': responseBody['accessToken'],
          'refreshToken': responseBody['refreshToken'],
        };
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

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ServerFailure(responseBody['message'] ?? 'Logout failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }
}
