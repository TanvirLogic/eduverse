import 'package:http/http.dart' as http;

import '../../../../../global/core/data/base_remote_data_source.dart';
import '../../../../../global/core/services/token_service.dart';
import '../models/user_profile_model.dart';

class StudentRemoteDataSource extends BaseRemoteDataSource {
  final TokenService _tokenService;

  StudentRemoteDataSource({
    required http.Client client,
    required TokenService tokenService,
  }) : _tokenService = tokenService,
       super(client: client);

  /// Fetches the authenticated student profile.
  Future<UserProfileModel> getProfile() async {
    final token = await _tokenService.getAccessToken();
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final response = await get('profile/me', extraHeaders: headers);
    final data = extractData(response);
    return UserProfileModel.fromJson(data);
  }

  /// Updates the authenticated student's profile.
  Future<UserProfileModel> updateProfile(
    Map<String, dynamic> profileData,
  ) async {
    final token = await _tokenService.getAccessToken();
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final response = await put(
      'profile/update',
      body: profileData,
      extraHeaders: headers,
    );
    final data = extractData(response);
    return UserProfileModel.fromJson(data);
  }
}
