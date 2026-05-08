import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../../global/core/services/secure_storage.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/verify_reset_otp_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/verify_email_usecase.dart';

class AuthProvider extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final VerifyEmailUseCase verifyEmailUseCase;
  final LogoutUseCase logoutUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final VerifyResetOtpUseCase verifyResetOtpUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;

  AuthProvider({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.verifyEmailUseCase,
    required this.logoutUseCase,
    required this.forgotPasswordUseCase,
    required this.verifyResetOtpUseCase,
    required this.resetPasswordUseCase,
  });

  UserEntity? _user;
  bool _isLoading = false;
  String? _errorMessage;
  
  /// State for password visibility
  bool _isPasswordObscure = true;

  /// Timer for Resend Code
  int _resendTimerSeconds = 0;
  Timer? _resendTimer;

  UserEntity? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isPasswordObscure => _isPasswordObscure;
  int get resendTimerSeconds => _resendTimerSeconds;
  bool get canResendCode => _resendTimerSeconds == 0;

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await loginUseCase(LoginParams(email: email, password: password));

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        // If the error is EMAIL_NOT_VERIFIED, we still want to keep the email context for verification
        if (failure.message == 'EMAIL_NOT_VERIFIED') {
          _user = UserEntity(
            id: '',
            email: email,
            firstName: '',
            lastName: '',
          );
        }
      },
      (user) {
        _user = user;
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

  Future<bool> tryRefreshToken() async {
    try {
      final oldRefreshToken = await SecureStorage.getRefreshToken();
      if (oldRefreshToken == null) return false;

      // We need to access the remote data source directly or through a new UseCase
      // For simplicity in this step, I'll assume we want to call the remote data source
      // In a strict Clean Architecture, you'd create a RefreshTokenUseCase
      final authRemoteDataSource = AuthRemoteDataSourceImpl(client: http.Client()); 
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
    required String phone,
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
        phone: phone,
        gender: gender,
        role: role,
      ),
    );

    result.fold(
      (failure) => _errorMessage = failure.message,
      (user) => _user = user,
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
      (failure) => _errorMessage = failure.message,
      (user) {
        _user = user;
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

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final refreshToken = await SecureStorage.getRefreshToken();
    
    if (refreshToken != null) {
      final result = await logoutUseCase(refreshToken);
      result.fold(
        (failure) => _errorMessage = failure.message,
        (_) async {
          await SecureStorage.clearTokens();
          _user = null;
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
      (failure) => _errorMessage = failure.message,
      (_) {
        // Store email for reset flow
        _user = UserEntity(
          id: '',
          email: email,
          firstName: '',
          lastName: '',
        );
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
      (failure) => _errorMessage = failure.message,
      (_) {
        isSuccess = true;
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

  Future<bool> resetPassword(String email, String code, String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await resetPasswordUseCase(
      ResetPasswordParams(email: email, code: code, newPassword: newPassword),
    );

    bool isSuccess = false;
    result.fold(
      (failure) => _errorMessage = failure.message,
      (_) {
        isSuccess = true;
        _user = null;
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
