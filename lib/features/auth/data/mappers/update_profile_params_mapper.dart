import '../../../../../features/profile/student/domain/usecases/update_profile_usecase.dart';

/// Converts [UpdateProfileParams] (domain layer) into the JSON map expected
/// by the profile update API endpoint.
///
/// Only non-null fields are included in the output.
Map<String, dynamic> updateProfileParamsToJson(UpdateProfileParams params) {
  final map = <String, dynamic>{};
  if (params.name != null) map['name'] = params.name;
  if (params.username != null) map['username'] = params.username;
  if (params.profession != null) map['profession'] = params.profession;
  if (params.dob != null) map['dob'] = params.dob;
  if (params.bio != null) map['bio'] = params.bio;
  if (params.country != null) map['country'] = params.country;
  if (params.phone != null) map['phone'] = params.phone;
  if (params.gender != null) map['gender'] = params.gender;
  if (params.socialLinks != null) {
    map['socialLinks'] = params.socialLinks!
        .map((e) => {'platform': e.platform, 'url': e.url})
        .toList();
  }
  return map;
}
