import 'package:flutter/foundation.dart';

import '../../../../../global/core/services/toast_service.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../../../student/domain/entities/user_profile_entity.dart';
import '../../domain/usecases/get_mentor_profile_usecase.dart';

class MentorProfileProvider extends ChangeNotifier {
  final GetMentorProfileUseCase getMentorProfileUseCase;

  MentorProfileProvider({required this.getMentorProfileUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserProfileEntity? _profile;
  UserProfileEntity? get profile => _profile;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // ── @visibleForTesting helpers ──

  @visibleForTesting
  void setLoading() {
    _isLoading = true;
    _profile = null;
    _errorMessage = null;
    notifyListeners();
  }

  @visibleForTesting
  void setError(String message) {
    _isLoading = false;
    _profile = null;
    _errorMessage = message;
    notifyListeners();
  }

  @visibleForTesting
  void setProfile(UserProfileEntity userProfile) {
    _isLoading = false;
    _profile = userProfile;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getMentorProfileUseCase(NoParams());

    result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
        notifyListeners();
      },
      (data) {
        _isLoading = false;
        // API returns placeholder image URLs (picsum.photos), not real video files.
        // Always inject dummy videos so the player can actually play video.
        _profile = _withDummyVideos(data);
        notifyListeners();
      },
    );
  }

  /// Update the cached profile with fresh data after a successful edit.
  void refreshProfile(UserProfileEntity updatedProfile) {
    _profile = updatedProfile;
    notifyListeners();
  }

  /// Returns a copy of [profile] with dummy video entries for testing.
  UserProfileEntity _withDummyVideos(UserProfileEntity profile) {
    const dummyVideos = [
      ProfileVideo(
        image:
            'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
        title: 'Butterfly — Flutter Sample Video',
      ),
      ProfileVideo(
        image:
            'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
        title: 'Flutter UI Design Basics',
      ),
      ProfileVideo(
        image:
            'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
        title: 'Advanced Widget Techniques',
      ),
      ProfileVideo(
        image:
            'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
        title: 'Animation & Motion Design Tips',
      ),
    ];
    return UserProfileEntity(
      id: profile.id,
      name: profile.name,
      username: profile.username,
      email: profile.email,
      phone: profile.phone,
      dob: profile.dob,
      gender: profile.gender,
      role: profile.role,
      avatarUrl: profile.avatarUrl,
      coverUrl: profile.coverUrl,
      bio: profile.bio,
      profession: profile.profession,
      country: profile.country,
      socialLinks: profile.socialLinks,
      socialPlatforms: profile.socialPlatforms,
      videos: dummyVideos,
      courses: profile.courses,
    );
  }
}
