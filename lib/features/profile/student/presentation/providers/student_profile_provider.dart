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

  /// Clears cached profile data. Called on logout so stale data from a previous
  /// session doesn't leak into the next login.
  void clearProfile() {
    _profile = null;
    _errorMessage = null;
    _isLoading = false;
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
        _profile = data;
        notifyListeners();
      },
    );
  }
}
