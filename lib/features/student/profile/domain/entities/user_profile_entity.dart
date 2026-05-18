class UserProfileEntity {
  final String id;
  final String name;
  final String username;
  final String role;
  final String bio;
  final String imageUrl;
  final int videoCount;
  final int courseCount;

  const UserProfileEntity({
    required this.id,
    required this.name,
    required this.username,
    required this.role,
    required this.bio,
    required this.imageUrl,
    required this.videoCount,
    required this.courseCount,
  });
}
