import 'package:http/http.dart' as http;

import '../../../../../global/core/data/base_remote_data_source.dart';
import '../../../student/data/models/user_profile_model.dart';

/// Data source for mentor profile operations.
///
/// Authentication (Bearer token) is handled transparently by
/// [AuthHttpClient] — no manual token logic is needed here.
class MentorRemoteDataSource extends BaseRemoteDataSource {
  MentorRemoteDataSource({required http.Client client}) : super(client: client);

  /// Fetches the authenticated mentor profile.
  Future<UserProfileModel> getProfile() async {
    final response = await get('profile/me');
    final data = extractData(response);
    return UserProfileModel.fromJson(data);
  }
}
