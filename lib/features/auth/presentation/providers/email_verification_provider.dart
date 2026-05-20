import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../global/core/services/token_service.dart';
import '../../../../global/core/services/toast_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/verify_email_usecase.dart';
import '../../domain/usecases/resend_email_verification_usecase.dart';

/// Handles email verification flow: verify email, resend code, countdown timer.
class EmailVerificationProvider extends ChangeNotifier {
  final VerifyEmailUseCase verifyEmailUseCase;
  final ResendEmailVerificationUseCase resendEmailVerificationUseCase;
  final TokenService tokenService;

  EmailVerificationProvider({
    required this.verifyEmailUseCase,
    required this.resendEmailVerificationUseCase,
    required this.tokenService,
  });

  bool _isLoading = false;
  String? _errorMessage;
  UserEntity? _verifiedUser;

  // Resend timer
  int _resendTimerSeconds = 0;
  Timer? _resendTimer;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserEntity? get verifiedUser => _verifiedUser;
  int get resendTimerSeconds => _resendTimerSeconds;
  bool get canResendCode => _resendTimerSeconds == 0;

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  // ── Verify Email ──────────────────────────────────────────────────────

  Future<void> verifyEmail(String email, String code) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await verifyEmailUseCase(
      VerifyEmailParams(email: email, code: code),
    );

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
      },
      (user) async {
        _verifiedUser = user;
        // Save tokens so user is automatically logged in after verification
        if (user.token != null && user.refreshToken != null) {
          await tokenService.saveTokens(
            accessToken: user.token!,
            refreshToken: user.refreshToken!,
          );
        }
        ToastService.showSuccess("Email verified successfully!");
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  // ── Resend Verification Code ──────────────────────────────────────────

  Future<void> resendEmailVerification(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await resendEmailVerificationUseCase(email);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        String userFriendlyMessage = failure.message;
        if (failure.message.contains("Connection Error") ||
            failure.message.contains("Timeout") ||
            failure.message.contains("check your internet")) {
          userFriendlyMessage =
              "Network is slow, but we're still trying to send your code.";
        } else if (failure.message.contains("User not found")) {
          userFriendlyMessage = "No account found with this email.";
        }
        ToastService.showError(userFriendlyMessage);
      },
      (message) {
        // Only start timer on success
        startResendTimer();
        // Show the actual API message (e.g. "A New OTP sent" or "Email is already verified")
        ToastService.showSuccess(message);
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  // ── Resend Timer ──────────────────────────────────────────────────────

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
