import 'package:flutter/material.dart';
import '../../../../global/core/services/logger_service.dart';
import '../../../../global/core/services/token_service.dart';
import '../../../../global/core/services/toast_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/sign_in_with_google_usecase.dart';
import '../../domain/usecases/refresh_token_usecase.dart';
import '../../data/services/google_sign_in_service.dart';
import 'package:edtech/global/core/services/app_preferences.dart';

/// Handles authentication: login, register, logout, Google sign-in, token refresh.
class AuthProvider extends ChangeNotifier {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final SignInWithGoogleUseCase signInWithGoogleUseCase;
  final RefreshTokenUseCase refreshTokenUseCase;
  final GoogleSignInService googleSignInService;
  final TokenService tokenService;
  final AppPreferences appPreferences;

  // --- State ---
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoginLoading = false;
  bool get isLoginLoading => _isLoginLoading;
  bool _isGoogleLoading = false;
  bool get isGoogleLoading => _isGoogleLoading;

  bool _isPasswordObscure = true;
  bool get isPasswordObscure => _isPasswordObscure;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  UserEntity? _user;
  UserEntity? get user => _user;

  AuthProvider({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.signInWithGoogleUseCase,
    required this.refreshTokenUseCase,
    required this.googleSignInService,
    required this.tokenService,
    required this.appPreferences,
  });

  // ── Login ─────────────────────────────────────────────────────────────

  Future<void> login(String email, String password) async {
    _isLoginLoading = true;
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
        appPreferences.saveLastEmail(email);
      },
    );

    _isLoginLoading = false;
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
        appPreferences.saveLastEmail(email);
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
    _errorMessage = null;
    notifyListeners();

    try {
      final idToken = await googleSignInService.signIn();
      if (idToken == null) {
        _isGoogleLoading = false;
        notifyListeners();
        return;
      }

      // ============================================================
      // GOOGLE SIGN-IN: search terminal for "GOOGLE idToken" or
      // "Google Sign-In" to jump to the idToken value
      // ============================================================
      AppLogger.i(
        'Google Sign-In: idToken received (length=${idToken.length})',
      );
      AppLogger.d('idToken: $idToken');
      debugPrint('═══════════════════════════════════════════════════════');
      debugPrint('  🔑 GOOGLE idToken: $idToken');
      debugPrint('═══════════════════════════════════════════════════════');

      final result = await signInWithGoogleUseCase(
        SignInWithGoogleParams(idToken: idToken, role: role),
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
      ToastService.showError(_errorMessage!);
    }

    _isGoogleLoading = false;
    notifyListeners();
  }

  // ── Token Refresh ─────────────────────────────────────────────────────

  Future<bool> tryRefreshToken() async {
    final oldRefreshToken = await tokenService.getRefreshToken();
    if (oldRefreshToken == null) return false;

    final result = await refreshTokenUseCase(
      RefreshTokenParams(refreshToken: oldRefreshToken),
    );

    return result.fold(
      (failure) {
        tokenService.clearTokens();
        return false;
      },
      (tokens) async {
        await tokenService.saveTokens(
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
    _isLoginLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Attempt to invalidate the token on the server side.
    // Regardless of success or failure, always clear local tokens.
    final refreshToken = await tokenService.getRefreshToken();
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
    await tokenService.clearTokens();
    _user = null;

    _isLoginLoading = false;
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  void _saveTokens(UserEntity user) {
    if (user.token != null && user.refreshToken != null) {
      tokenService.saveTokens(
        accessToken: user.token!,
        refreshToken: user.refreshToken!,
      );
    }
  }

  void togglePasswordVisibility() {
    _isPasswordObscure = !_isPasswordObscure;
    notifyListeners();
  }

  String? getPersistedEmail() {
    return appPreferences.getLastEmail();
  }
}
