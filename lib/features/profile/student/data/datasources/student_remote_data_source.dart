import 'package:http/http.dart' as http;
import '../../../../../global/core/config/app_config.dart';
import '../../../../../global/core/services/logger_service.dart';
import '../models/user_profile_model.dart';
import 'dart:convert';

class StudentRemoteDataSource {
  final http.Client client;

  StudentRemoteDataSource({required this.client});

  Future<UserProfileModel> getProfile() async {
    final response = await _get('/student/profile');
    final data = _extractData(response);
    return UserProfileModel.fromJson(data);
  }

  Future<Map<String, dynamic>> _get(String endpoint) async {
    AppLogger.i('📤 GET $endpoint');
    try {
      final response = await client
          .get(Uri.parse('${AppConfig.baseUrl}$endpoint'))
          .timeout(AppConfig.requestTimeout);
      AppLogger.i('📥 Response $endpoint'); // Simplified log
      return jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      AppLogger.e('❌ Network Error $endpoint', e);
      rethrow;
    }
  }

  Map<String, dynamic> _extractData(Map<String, dynamic> response) {
    if (response['success'] == true && response['data'] != null) {
      return response['data'] as Map<String, dynamic>;
    }
    throw Exception(response['message'] ?? 'Unknown error');
  }
}
