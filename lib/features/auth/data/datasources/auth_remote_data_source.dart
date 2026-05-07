import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../../../../global/core/error/failures.dart';

/// Interface for Remote Authentication Data Source
abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(Map<String, dynamic> userData);
}

/// Implementation of Remote Authentication Data Source using HTTP
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSourceImpl({required this.client});

  static const String _baseUrl = 'https://ecom-rs8e.onrender.com/api';

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await client.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Based on provided JSON: { "data": { "token": "...", "user": { ... } } }
        final data = responseBody['data'];
        final userJson = data['user'] as Map<String, dynamic>;
        final token = data['token'] as String;

        return UserModel.fromJson(userJson, token: token);
      } else {
        // Based on provided JSON: { "msg": "...", "status": "..." }
        throw ServerFailure(responseBody['msg'] ?? 'Login failed');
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
        Uri.parse('$_baseUrl/auth/signup'), // Adjusted from login to signup based on convention
        headers: {'Content-Type': 'application/json'},
        body: json.encode(userData),
      );

      final Map<String, dynamic> responseBody = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = responseBody['data'];
        final userJson = data['user'] as Map<String, dynamic>;
        final token = data['token'] as String;

        return UserModel.fromJson(userJson, token: token);
      } else {
        throw ServerFailure(responseBody['msg'] ?? 'Registration failed');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Connection Error: ${e.toString()}');
    }
  }
}
