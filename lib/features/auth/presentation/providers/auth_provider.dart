import 'dart:async';
import 'package:edtech/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:edtech/global/core/services/toast_service.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../global/core/services/secure_storage.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/verify_reset_otp_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/resend_email_verification_usecase.dart';
import '../../domain/usecases/verify_email_usecase.dart';

class AuthProvider extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final VerifyEmailUseCase verifyEmailUseCase;
  final ResendEmailVerificationUseCase resendEmailVerificationUseCase;
  final LogoutUseCase logoutUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final VerifyResetOtpUseCase verifyResetOtpUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final SignInWithGoogleUseCase signInWithGoogleUseCase;

  AuthProvider({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.verifyEmailUseCase,
    required this.resendEmailVerificationUseCase,
    required this.logoutUseCase,
    required this.forgotPasswordUseCase,
    required this.verifyResetOtpUseCase,
    required this.resetPasswordUseCase,
    required this.signInWithGoogleUseCase,
  });

  UserEntity? _user;
  bool _isLoading = false;
  bool _isLoginLoading = false;
  bool _isGoogleLoading = false;
  String? _errorMessage;

  /// State for password visibility
  bool _isPasswordObscure = true;

  /// Timer for Resend Code
  int _resendTimerSeconds = 0;
  Timer? _resendTimer;

  static const String _kRegisteredEmailKey = 'registered_email';

  UserEntity? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoginLoading => _isLoginLoading;
  bool get isGoogleLoading => _isGoogleLoading;
  String? get errorMessage => _errorMessage;
  bool get isPasswordObscure => _isPasswordObscure;
  int get resendTimerSeconds => _resendTimerSeconds;
  bool get canResendCode => _resendTimerSeconds == 0;

  Future<void> login(String email, String password) async {
    _isLoginLoading = true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await loginUseCase(
      LoginParams(email: email, password: password),
    );

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        // Centralized Toast handling - Only show if not redundant
        ToastService.showError(failure.message);

        if (failure.message == 'EMAIL_NOT_VERIFIED') {
          _user = UserEntity(id: '', email: email, firstName: '', lastName: '');
        }
      },
      (user) {
        _user = user;
        ToastService.showSuccess("Welcome back!");
        if (user.token != null && user.refreshToken != null) {
          SecureStorage.saveTokens(
            accessToken: user.token!,
            refreshToken: user.refreshToken!,
          );
        }
      },
    );

    _isLoginLoading = false;
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> tryRefreshToken() async {
    try {
      final oldRefreshToken = await SecureStorage.getRefreshToken();
      if (oldRefreshToken == null) return false;

      // We need to access the remote data source directly or through a new UseCase
      // For simplicity in this step, I'll assume we want to call the remote data source
      // In a strict Clean Architecture, you'd create a RefreshTokenUseCase
      final authRemoteDataSource = AuthRemoteDataSourceImpl(
        client: http.Client(),
      );
      final tokens = await authRemoteDataSource.refreshToken(oldRefreshToken);

      await SecureStorage.saveTokens(
        accessToken: tokens['accessToken']!,
        refreshToken: tokens['refreshToken']!,
      );

      // Update the user entity with new token if it exists
      if (_user != null) {
        _user = UserEntity(
          id: _user!.id,
          email: _user!.email,
          firstName: _user!.firstName,
          lastName: _user!.lastName,
          token: tokens['accessToken'],
          refreshToken: tokens['refreshToken'],
          phone: _user!.phone,
          avatarUrl: _user!.avatarUrl,
          city: _user!.city,
          role: _user!.role,
          emailVerified: _user!.emailVerified,
          phoneVerified: _user!.phoneVerified,
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      debugPrint('Refresh token error: $e');
      await SecureStorage.clearTokens();
      return false;
    }
  }

  Future<void> register({
    required String name,
    required String username,
    required String email,
    required String dob,
    required String password,
    String? phone,
    required int gender,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await registerUseCase(
      RegisterParams(
        name: name,
        username: username,
        email: email,
        dob: dob,
        password: password,
        phone: phone, // Pass phone as-is (null or value)
        gender: gender,
        role: role,
      ),
    );

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
      },
      (user) async {
        _user = user;
        // PERSISTENCE: Save email for auto-fill on login page
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kRegisteredEmailKey, email);

        ToastService.showSuccess(
          "Registration successful. Please verify your email.",
        );
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> resendEmailVerification(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Optimistic UI: Start timer immediately
    startResendTimer();
    ToastService.showSuccess("Verification code request sent!");

    final result = await resendEmailVerificationUseCase(email);

    result.fold(
      (failure) {
        _errorMessage = failure.message;

        // Map common technical errors to user-friendly messages
        String userFriendlyMessage = failure.message;
        if (failure.message.contains("Connection Error") ||
            failure.message.contains("Timeout") ||
            failure.message.contains("check your internet")) {
          userFriendlyMessage =
              "Network is slow, but we're still trying to send your code.";
        } else if (failure.message.contains("User not found")) {
          userFriendlyMessage = "No account found with this email.";
          // Revert Optimistic UI if critical failure
          _resendTimerSeconds = 0;
          _resendTimer?.cancel();
        }

        ToastService.showError(userFriendlyMessage);
      },
      (_) {
        // Code already sent successfully (Optimistic UI handled it)
        debugPrint("Resend verification code confirmed by server.");
      },
    );

    _isLoading = false;
    notifyListeners();
  }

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
      (user) {
        _user = user;
        ToastService.showSuccess("Email verified successfully!");
        if (user.token != null && user.refreshToken != null) {
          SecureStorage.saveTokens(
            accessToken: user.token!,
            refreshToken: user.refreshToken!,
          );
        }
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    _isGoogleLoading = true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId:
            '914828544219-91pktjhp0knkjp8miffenc85i7kbu7o2.apps.googleusercontent.com',
        scopes: ['email', 'profile'],
      );

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        _isGoogleLoading = false;
        _isLoading = false;
        notifyListeners();
        return; // User cancelled
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        _errorMessage = "Could not retrieve Google ID Token";
        ToastService.showError(_errorMessage!);
        _isGoogleLoading = false;
        _isLoading = false;
        notifyListeners();
        return;
      }

      final result = await signInWithGoogleUseCase(idToken);

      result.fold(
        (failure) {
          _errorMessage = failure.message;
          ToastService.showError(failure.message);
        },
        (user) {
          _user = user;
          ToastService.showSuccess("Welcome ${user.firstName}!");
          if (user.token != null && user.refreshToken != null) {
            SecureStorage.saveTokens(
              accessToken: user.token!,
              refreshToken: user.refreshToken!,
            );
          }
        },
      );
    } catch (e) {
      _errorMessage = "Google Sign-In Error: ${e.toString()}";
      ToastService.showError("Failed to sign in with Google");
    }

    _isGoogleLoading = false;
    _isLoading = false;
    notifyListeners();
  }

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

  /// Retrieves the persisted email for auto-fill and then clears it
  Future<String?> getAndClearPersistedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_kRegisteredEmailKey);
    if (email != null) {
      await prefs.remove(_kRegisteredEmailKey);
    }
    return email;
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final refreshToken = await SecureStorage.getRefreshToken();

    if (refreshToken != null) {
      final result = await logoutUseCase(refreshToken);
      result.fold(
        (failure) {
          _errorMessage = failure.message;
          ToastService.showError(failure.message);
        },
        (_) async {
          await SecureStorage.clearTokens();
          _user = null;
          ToastService.showSuccess("Logged out successfully");
        },
      );
    } else {
      await SecureStorage.clearTokens();
      _user = null;
    }

    _isLoading = false;
    notifyListeners();
  }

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
        ToastService.showSuccess("OTP sent to your email!");
        // Store email for reset flow
        _user = UserEntity(id: '', email: email, firstName: '', lastName: '');
      },
    );

    _isLoading = false;
    notifyListeners();
  }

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
        ToastService.showSuccess("OTP verified successfully!");
        // Keep the code in the user object temporarily for reset password
        _user = UserEntity(
          id: code, // Reusing id field to store code temporarily
          email: email,
          firstName: '',
          lastName: '',
        );
      },
    );

    _isLoading = false;
    notifyListeners();
    return isSuccess;
  }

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
        _user = null;
        ToastService.showSuccess("Password reset successfully!");
      },
    );

    _isLoading = false;
    notifyListeners();
    return isSuccess;
  }

  /// Toggles the visibility of the password
  void togglePasswordVisibility() {
    _isPasswordObscure = !_isPasswordObscure;
    notifyListeners();
  }
}
