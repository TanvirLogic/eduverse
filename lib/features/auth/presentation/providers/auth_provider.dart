import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../global/core/services/logger_service.dart';
import '../../../../global/core/services/secure_storage.dart';
import '../../../../global/core/services/toast_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/sign_in_with_google_usecase.dart';
import '../../domain/usecases/refresh_token_usecase.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:edtech/global/core/config/app_config.dart';

/// Handles authentication: login, register, logout, Google sign-in, token refresh.
class AuthProvider extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final SignInWithGoogleUseCase signInWithGoogleUseCase;
  final RefreshTokenUseCase refreshTokenUseCase;

  AuthProvider({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.signInWithGoogleUseCase,
    required this.refreshTokenUseCase,
  });

  UserEntity? _user;
  bool _isLoading = false;
  bool _isLoginLoading = false;
  bool _isGoogleLoading = false;
  String? _errorMessage;
  bool _isPasswordObscure = true;

  static const String _kRegisteredEmailKey = 'registered_email';

  UserEntity? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoginLoading => _isLoginLoading;
  bool get isGoogleLoading => _isGoogleLoading;
  String? get errorMessage => _errorMessage;
  bool get isPasswordObscure => _isPasswordObscure;

  // ── Login ─────────────────────────────────────────────────────────────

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
        ToastService.showError(failure.message);
        if (failure.message == 'EMAIL_NOT_VERIFIED') {
          _user = UserEntity(id: '', email: email, firstName: '', lastName: '');
        }
      },
      (user) async {
        _user = user;
        ToastService.showSuccess("Welcome back!");
        _saveTokens(user);
        // Clear persisted email so login page starts empty next time
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_kRegisteredEmailKey);
      },
    );

    _isLoginLoading = false;
    _isLoading = false;
    notifyListeners();
  }

  // ── Register ──────────────────────────────────────────────────────────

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
        phone: phone,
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

  // ── Google Sign-In ────────────────────────────────────────────────────

  Future<void> signInWithGoogle({String role = 'STUDENT'}) async {
    _isGoogleLoading = true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final googleSignIn = GoogleSignIn(
        clientId: AppConfig.googleClientId,
        scopes: ['email', 'profile'],
      );

      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        _isGoogleLoading = false;
        _isLoading = false;
        notifyListeners();
        return;
      }

      final googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null) {
        _errorMessage = "Could not retrieve Google ID Token";
        ToastService.showError(_errorMessage!);
        _isGoogleLoading = false;
        _isLoading = false;
        notifyListeners();
        return;
      }
      // ============================================================
      // GOOGLE SIGN-IN: search terminal for "GOOGLE idToken" or
      // "Google Sign-In" to jump to the idToken value
      // ============================================================
      AppLogger.i(
        'Google Sign-In: idToken received (length=${googleAuth.idToken!.length})',
      );
      AppLogger.d('idToken: ${googleAuth.idToken}');
      debugPrint('═══════════════════════════════════════════════════════');
      debugPrint('  🔑 GOOGLE idToken: ${googleAuth.idToken}');
      debugPrint('═══════════════════════════════════════════════════════');

      final result = await signInWithGoogleUseCase(
        SignInWithGoogleParams(idToken: googleAuth.idToken!, role: role),
      );

      result.fold(
        (failure) {
          _errorMessage = failure.message;
          debugPrint('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓');
          debugPrint(
            '▓▓ GOOGLE SIGN-IN API FAILURE (search this): ${failure.message}',
          );
          debugPrint('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓');
          ToastService.showError(failure.message);
        },
        (user) {
          _user = user;
          ToastService.showSuccess("Welcome ${user.firstName}!");
          _saveTokens(user);
        },
      );
    } catch (e) {
      _errorMessage = "Google Sign-In Error: ${e.toString()}";
      debugPrint('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓');
      debugPrint('▓▓ GOOGLE SIGN-IN ERROR (search this): ${e.toString()}');
      debugPrint('▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓');
      // Show the actual error so you can debug (e.g. missing default_web_client_id,
      // SHA-1 mismatch, network issue, etc.)
      ToastService.showError(_errorMessage!);
    }

    _isGoogleLoading = false;
    _isLoading = false;
    notifyListeners();
  }

  // ── Token Refresh ─────────────────────────────────────────────────────

  Future<bool> tryRefreshToken() async {
    final oldRefreshToken = await SecureStorage.getRefreshToken();
    if (oldRefreshToken == null) return false;

    final result = await refreshTokenUseCase(
      RefreshTokenParams(refreshToken: oldRefreshToken),
    );

    return result.fold(
      (failure) {
        SecureStorage.clearTokens();
        return false;
      },
      (tokens) async {
        await SecureStorage.saveTokens(
          accessToken: tokens.accessToken,
          refreshToken: tokens.newRefreshToken,
        );
        if (_user != null) {
          _user = UserEntity(
            id: _user!.id,
            email: _user!.email,
            firstName: _user!.firstName,
            lastName: _user!.lastName,
            token: tokens.accessToken,
            refreshToken: tokens.newRefreshToken,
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
      },
    );
  }

  // ── Logout ────────────────────────────────────────────────────────────

  Future<void> logout() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Attempt to invalidate the token on the server side.
    // Regardless of success or failure, always clear local tokens.
    final refreshToken = await SecureStorage.getRefreshToken();
    if (refreshToken != null) {
      final result = await logoutUseCase(refreshToken);
      result.fold(
        (failure) {
          _errorMessage = failure.message;
          ToastService.showError(failure.message);
        },
        (_) {
          ToastService.showSuccess("Logged out successfully");
        },
      );
    }

    // Always clear local tokens and user state, even if the API call fails
    await SecureStorage.clearTokens();
    _user = null;

    _isLoading = false;
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  void _saveTokens(UserEntity user) {
    if (user.token != null && user.refreshToken != null) {
      SecureStorage.saveTokens(
        accessToken: user.token!,
        refreshToken: user.refreshToken!,
      );
    }
  }

  void togglePasswordVisibility() {
    _isPasswordObscure = !_isPasswordObscure;
    notifyListeners();
  }

  Future<String?> getPersistedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kRegisteredEmailKey);
  }
}
