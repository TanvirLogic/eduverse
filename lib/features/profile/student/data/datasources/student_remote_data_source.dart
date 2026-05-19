import 'package:http/http.dart' as http;
import '../../../../../global/core/config/app_config.dart';
import '../../../../../global/core/services/logger_service.dart';
import '../../../../../global/core/services/secure_storage.dart';
import '../models/user_profile_model.dart';
import 'dart:convert';

class StudentRemoteDataSource {
  final http.Client client;

  StudentRemoteDataSource({required this.client});

  /// Fetches the authenticated student profile.
  ///
  /// Uses `profile/me` (not `student/profile`) and passes the access token
  /// as a Bearer token in the Authorization header.
  Future<UserProfileModel> getProfile() async {
    final response = await _get('profile/me');
    final data = _extractData(response);
    return UserProfileModel.fromJson(data);
  }

  Future<Map<String, dynamic>> _get(String endpoint) async {
    // ── Read access token from secure storage ──
    final token = await SecureStorage.getAccessToken();

    final url = '${AppConfig.baseUrl}$endpoint';
    AppLogger.logRequest('GET', url);

    try {
      final response = await client
          .get(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          )
          .timeout(AppConfig.requestTimeout);

      AppLogger.logResponse('GET', url, response.statusCode, response.body);
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      AppLogger.logError('GET', url, e.toString());
      if (e is Exception) rethrow;
      throw Exception('Connection Error: Please check your internet');
    }
  }

  Map<String, dynamic> _extractData(Map<String, dynamic> response) {
    if (response['success'] == true && response['data'] != null) {
      return response['data'] as Map<String, dynamic>;
    }
    throw Exception(response['message']?.toString() ?? 'Unknown error');
  }
}
