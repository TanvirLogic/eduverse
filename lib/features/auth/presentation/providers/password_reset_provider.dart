import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../global/core/services/toast_service.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/verify_reset_otp_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';

/// Handles password reset flow: forgot password, verify OTP, set new password.
class PasswordResetProvider extends ChangeNotifier {
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final VerifyResetOtpUseCase verifyResetOtpUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;

  PasswordResetProvider({
    required this.forgotPasswordUseCase,
    required this.verifyResetOtpUseCase,
    required this.resetPasswordUseCase,
  });

  bool _isLoading = false;
  String? _errorMessage;

  // Transient state for the reset flow (not a UserEntity)
  String? _resetEmail;
  String? _resetCode;

  // Resend timer for OTP
  int _resendTimerSeconds = 0;
  Timer? _resendTimer;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get resetEmail => _resetEmail;
  String? get resetCode => _resetCode;
  int get resendTimerSeconds => _resendTimerSeconds;
  bool get canResendCode => _resendTimerSeconds == 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  // ── Forgot Password ───────────────────────────────────────────────────

  Future<void> forgotPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await forgotPasswordUseCase(email);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
      },
      (_) {
        _resetEmail = email;
        ToastService.showSuccess("OTP sent to your email!");
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  // ── Verify Reset OTP ──────────────────────────────────────────────────

  Future<bool> verifyResetOtp(String email, String code) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await verifyResetOtpUseCase(
      VerifyResetOtpParams(email: email, code: code),
    );

    bool isSuccess = false;
    result.fold(
      (failure) {
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
      },
      (_) {
        isSuccess = true;
        _resetEmail = email;
        _resetCode = code; // Keep code for the next step
        ToastService.showSuccess("OTP verified successfully!");
      },
    );

    _isLoading = false;
    notifyListeners();
    return isSuccess;
  }

  // ── Reset Password ────────────────────────────────────────────────────

  Future<bool> resetPassword(
    String email,
    String code,
    String newPassword,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await resetPasswordUseCase(
      ResetPasswordParams(email: email, code: code, newPassword: newPassword),
    );

    bool isSuccess = false;
    result.fold(
      (failure) {
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
      },
      (_) {
        isSuccess = true;
        _resetEmail = null;
        _resetCode = null;
        ToastService.showSuccess("Password reset successfully!");
      },
    );

    _isLoading = false;
    notifyListeners();
    return isSuccess;
  }

  // ── Resend Timer ──────────────────────────────────────────────────────

  /// Starts a 30-second countdown timer for resend OTP cooldown.
  void startResendTimer() {
    _resendTimerSeconds = 30;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimerSeconds > 0) {
        _resendTimerSeconds--;
        notifyListeners();
      } else {
        _resendTimer?.cancel();
      }
    });
    notifyListeners();
  }
}
