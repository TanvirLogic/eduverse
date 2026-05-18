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
