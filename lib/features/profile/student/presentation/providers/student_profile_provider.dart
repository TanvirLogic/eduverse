import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../../../../../global/core/services/toast_service.dart';

class StudentProfileProvider extends ChangeNotifier {
  final GetProfileUseCase getProfileUseCase;

  StudentProfileProvider({required this.getProfileUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  UserProfileEntity? _profile;
  UserProfileEntity? get profile => _profile;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // ── @visibleForTesting helpers to set state without mocking the use case ──

  /// Simulate a loading state. Only used in widget tests.
  @visibleForTesting
  void setLoading() {
    _isLoading = true;
    _profile = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Simulate an error state. Only used in widget tests.
  @visibleForTesting
  void setError(String message) {
    _isLoading = false;
    _profile = null;
    _errorMessage = message;
    notifyListeners();
  }

  /// Populate profile data. Only used in widget tests.
  @visibleForTesting
  void setProfile(UserProfileEntity userProfile) {
    _isLoading = false;
    _profile = userProfile;
    _errorMessage = null;
    notifyListeners();
  }

  /// Update the cached profile with fresh data after a successful edit.
  ///
  /// Called by [EditProfilePage] after the save API call completes, so that
  /// the next time the edit page is opened it pre-fills from the updated data
  /// (including removed social links).
  void refreshProfile(UserProfileEntity updatedProfile) {
    _profile = updatedProfile;
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getProfileUseCase(NoParams());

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
