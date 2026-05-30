import 'package:flutter/material.dart';
import '../../../../global/core/services/toast_service.dart';
import '../../domain/usecases/change_password_usecase.dart';

class ChangePasswordProvider extends ChangeNotifier {
  final ChangePasswordUseCase changePasswordUseCase;

  ChangePasswordProvider({required this.changePasswordUseCase});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> changePassword(String currentPassword, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await changePasswordUseCase(
      ChangePasswordParams(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
        _isLoading = false;
        notifyListeners();
      },
      (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }
}
