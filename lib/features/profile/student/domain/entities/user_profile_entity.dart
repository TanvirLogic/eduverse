/// A single social link entry with platform and URL.
class SocialLink {
  final String platform;
  final String url;

  const SocialLink({required this.platform, required this.url});

  factory SocialLink.fromJson(Map<String, dynamic> json) {
    return SocialLink(
      platform: json['platform']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'platform': platform, 'url': url};
}

/// A single video item from the profile API response.
class ProfileVideo {
  final String image;
  final String title;

  const ProfileVideo({required this.image, required this.title});
}

/// A single course item from the profile API response.
class ProfileCourse {
  final String image;
  final String title;
  final String by;
  final String progress;

  const ProfileCourse({
    required this.image,
    required this.title,
    required this.by,
    required this.progress,
  });
}

/// Full student profile returned by the `profile/me` endpoint.
class UserProfileEntity {
  final int id;
  final String name;
  final String username;
  final String email;
  final String? phone;
  final DateTime? dob;
  final int? gender;
  final String role;
  final String? avatarUrl;
  final String? coverUrl;
  final String? bio;
  final String? profession;
  final String? country;
  final List<SocialLink> socialLinks;
  final List<String> socialPlatforms;
  final List<ProfileVideo> videos;
  final List<ProfileCourse> courses;

  const UserProfileEntity({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.phone,
    this.dob,
    this.gender,
    required this.role,
    this.avatarUrl,
    this.coverUrl,
    this.bio,
    this.profession,
    this.country,
    required this.socialLinks,
    required this.socialPlatforms,
    required this.videos,
    required this.courses,
  });

  /// Convenience: number of videos in the profile.
  int get videoCount => videos.length;

  /// Convenience: number of courses in the profile.
  int get courseCount => courses.length;
}
