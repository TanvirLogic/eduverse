import '../../domain/entities/user_profile_entity.dart';

class UserProfileModel extends UserProfileEntity {
  const UserProfileModel({
    required super.id,
    required super.name,
    required super.username,
    required super.role,
    required super.bio,
    required super.imageUrl,
    required super.videoCount,
    required super.courseCount,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      username: json['username'] as String,
      role: json['role'] as String,
      bio: json['bio'] as String,
      imageUrl: json['imageUrl'] as String,
      videoCount: json['videoCount'] as int,
      courseCount: json['courseCount'] as int,
    );
  }
}
