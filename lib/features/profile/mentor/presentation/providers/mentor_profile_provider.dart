import 'package:flutter/foundation.dart';

import '../../../../../global/core/services/toast_service.dart';
import '../../../../../global/core/usecase/usecase.dart';
import '../../../student/domain/entities/user_profile_entity.dart';
import '../../../student/domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/get_mentor_profile_usecase.dart';
import '../../domain/usecases/update_mentor_profile_usecase.dart';

class MentorProfileProvider extends ChangeNotifier {
  final GetMentorProfileUseCase getMentorProfileUseCase;
  final UpdateMentorProfileUseCase updateMentorProfileUseCase;

  MentorProfileProvider({
    required this.getMentorProfileUseCase,
    required this.updateMentorProfileUseCase,
  });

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

  /// Clears cached profile data. Called on logout so stale data from a previous
  /// session doesn't leak into the next login.
  void clearProfile() {
    _profile = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchProfile() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getMentorProfileUseCase(NoParams());

    if (!hasListeners) return;

    result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        notifyListeners();
      },
      (data) {
        _isLoading = false;
        _profile = data;
        notifyListeners();
      },
    );
  }

  /// Update the cached profile with fresh data after a successful edit.
  ///
  /// Uses [copyWith] to preserve fields the edit/upload APIs may not return
  /// (e.g. [videos], [courses], [socialPlatforms], [id], [email], [role]).
  void refreshProfile(UserProfileEntity updatedProfile) {
    _profile = (_profile ?? updatedProfile).copyWith(
      name: updatedProfile.name,
      username: updatedProfile.username,
      phone: updatedProfile.phone,
      dob: updatedProfile.dob,
      profession: updatedProfile.profession,
      bio: updatedProfile.bio,
      country: updatedProfile.country,
      gender: updatedProfile.gender,
      socialLinks: updatedProfile.socialLinks,
      avatarUrl: updatedProfile.avatarUrl,
      coverUrl: updatedProfile.coverUrl,
    );
    notifyListeners();
  }

  /// Updates the mentor profile via the API, then refreshes the local cache.
  Future<void> updateProfile(UpdateProfileParams params) async {
    final result = await updateMentorProfileUseCase(params);

    result.fold(
      (failure) {
        ToastService.showError(failure.message);
      },
      (data) {
        refreshProfile(data);
        ToastService.showSuccess('Profile updated successfully!');
      },
    );
  }
}
