import 'package:flutter/foundation.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../../../../global/core/services/toast_service.dart';

/// Handles profile editing: update name, username, profession, bio, social links, etc.
class EditProfileProvider extends ChangeNotifier {
  final UpdateProfileUseCase updateProfileUseCase;

  EditProfileProvider({required this.updateProfileUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isSuccess = false;
  bool get isSuccess => _isSuccess;

  UserProfileEntity? _updatedProfile;
  UserProfileEntity? get updatedProfile => _updatedProfile;

  Future<void> updateProfile(UpdateProfileParams params) async {
    _isLoading = true;
    _isSuccess = false;
    _errorMessage = null;
    notifyListeners();

    final result = await updateProfileUseCase(params);

    result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
        notifyListeners();
      },
      (data) {
        _isLoading = false;
        _isSuccess = true;
        _updatedProfile = data;
        ToastService.showSuccess('Profile updated successfully!');
        notifyListeners();
      },
    );
  }

  /// Reset success flag after navigation has been handled.
  @visibleForTesting
  void resetSuccess() {
    _isSuccess = false;
    notifyListeners();
  }
}
