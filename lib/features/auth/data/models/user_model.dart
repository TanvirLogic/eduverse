import '../../domain/entities/user_entity.dart';

/// User Model extending User Entity to handle JSON serialization based on API response.
class UserModel extends UserEntity {
  const UserModel({
    required String id,
    required String email,
    required String firstName,
    required String lastName,
    String? token,
    String? refreshToken,
    String? phone,
    String? avatarUrl,
    String? city,
    int? role,
    bool? emailVerified,
    bool? phoneVerified,
  }) : super(
         id: id,
         email: email,
         firstName: firstName,
         lastName: lastName,
         token: token,
         refreshToken: refreshToken,
         phone: phone,
         avatarUrl: avatarUrl,
         city: city,
         role: role,
         emailVerified: emailVerified,
         phoneVerified: phoneVerified,
       );

  /// Creates a [UserModel] from JSON.
  ///
  /// Handles two API response formats:
  /// - **Register/Profile**: `_id`, `first_name`, `last_name`, `role` (int)
  /// - **Login**: `id` (int), `role` (String like `"STUDENT"`)
  factory UserModel.fromJson(
    Map<String, dynamic> json, {
    String? token,
    String? refreshToken,
  }) {
    // id: login uses `id` (int), register uses `_id` (string)
    final rawId = json['_id'] ?? json['id']?.toString() ?? '';
    return UserModel(
      id: rawId.toString(),
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      token: token ?? json['token'],
      refreshToken: refreshToken ?? json['refreshToken'],
      phone: json['phone'],
      avatarUrl: json['avatar_url'],
      city: json['city'],
      // role: login returns String ("STUDENT"/"MENTOR"), register/profile may return int
      role: json['role'] is int
          ? json['role'] as int
          : json['role'] is String
          ? (json['role'] == 'MENTOR' ? 1 : 0)
          : null,
      emailVerified: json['email_verified'],
      phoneVerified: json['phone_verified'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'token': token,
      'refreshToken': refreshToken,
      'phone': phone,
      'avatar_url': avatarUrl,
      'city': city,
      'role': role,
      'email_verified': emailVerified,
      'phone_verified': phoneVerified,
    };
  }
}
