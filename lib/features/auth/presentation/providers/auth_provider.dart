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
import '../../../../global/core/services/app_preferences.dart';

/// Orchestrates all auth operations. Messages (success/error) use ToastService
/// (SnackBars via global key). Async persistence (token/role writes) must happen
/// outside result.fold() — dartz fold() does not await async callbacks.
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

    // Extract the result synchronously from fold() — fold() does NOT await
    // async callbacks, so we isolate the sync portion first.
    result.fold(
      (failure) {
        _errorMessage = failure.message;
        ToastService.showError(failure.message);
        if (failure.message == 'EMAIL_NOT_VERIFIED') {
          _user = UserEntity(id: '', email: email, firstName: '', lastName: '');
        }
      },
      (user) {
        _user = user;
      },
    );

    // ── Token persistence (awaited) ────────────────────────────────────
    //
    // Persisting tokens to SecureStorage is async.  We must await it here
    // (outside fold()) so that by the time login() returns, the tokens are
    // durably stored.  Otherwise, the caller (login_page.dart) navigates to
    // MentorProfilePage/ProfilePage which immediately calls profile/me, and
    // AuthHttpClient reads SecureStorage — if the write hasn't completed,
    // no Bearer token is attached and the server returns "OperationError".
    if (_user != null && _errorMessage == null) {
      ToastService.showSuccess("Welcome back!");
      await _saveTokens(_user!);
      await _saveUserRole(_user!);
      appPreferences.saveLastEmail(email);
    }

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
      (user) {
        _user = user;
      },
    );

    // ── Role persistence (awaited) — same race-condition fix as login() ──
    if (_user != null && _errorMessage == null) {
      await _saveUserRole(_user!);
      appPreferences.saveLastEmail(email);
      ToastService.showSuccess(
        "Registration successful. Please verify your email.",
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  // ── Google Sign-In ────────────────────────────────────────────────────

  /// Step 1: Get idToken from Google SDK (opens the native account picker).
  /// Returns the idToken on success, or null if the user cancels.
  Future<String?> getGoogleIdToken() async {
    _isGoogleLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final idToken = await googleSignInService.signIn();
      if (idToken == null) {
        _isGoogleLoading = false;
        notifyListeners();
        return null;
      }
      return idToken;
    } catch (e) {
      _errorMessage = "Google Sign-In Error: ${e.toString()}";

      final message = e.toString();
      if (message.contains('ApiException: 10')) {
        ToastService.showError(
          'Google Sign-In failed. Please ensure the app is properly '
          'configured (SHA-1 / Google Cloud Console).',
        );
      } else {
        ToastService.showError(_errorMessage!);
      }

      _isGoogleLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Step 2: Complete sign-in with the idToken from [getGoogleIdToken]
  /// and the user-chosen [role] (e.g. 'STUDENT' or 'MENTOR').
  Future<void> completeGoogleSignIn(String idToken, String role) async {
    _isGoogleLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      AppLogger.i(
        'AuthProvider: Completing Google sign-in with role=$role',
      );

      final result = await signInWithGoogleUseCase(
        SignInWithGoogleParams(idToken: idToken, role: role),
      );

      result.fold(
        (failure) {
          _errorMessage = failure.message;
          ToastService.showError(failure.message);
        },
        (user) {
          _user = user;
        },
      );

      // ── Token persistence (awaited) ──────────────────────────────────
      if (_user != null && _errorMessage == null) {
        ToastService.showSuccess("Welcome ${_user!.firstName}!");
        await _saveTokens(_user!);
        await _saveUserRole(_user!);
      }
    } catch (e) {
      _errorMessage = "Google Sign-In Error: ${e.toString()}";

      final message = e.toString();
      if (message.contains('ApiException: 10')) {
        ToastService.showError(
          'Google Sign-In failed. Please ensure the app is properly '
          'configured (SHA-1 / Google Cloud Console).',
        );
      } else {
        ToastService.showError(_errorMessage!);
      }
    }

    _isGoogleLoading = false;
    notifyListeners();
  }

  @Deprecated('Use getGoogleIdToken() + completeGoogleSignIn() instead')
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

      AppLogger.i(
        'AuthProvider: Google idToken received (length=${idToken.length})',
      );

      final result = await signInWithGoogleUseCase(
        SignInWithGoogleParams(idToken: idToken, role: role),
      );

      result.fold(
        (failure) {
          _errorMessage = failure.message;
          ToastService.showError(failure.message);
        },
        (user) {
          _user = user;
        },
      );

      // ── Token persistence (awaited) — same race-condition fix as login() ──
      if (_user != null && _errorMessage == null) {
        ToastService.showSuccess("Welcome ${_user!.firstName}!");
        await _saveTokens(_user!);
        await _saveUserRole(_user!);
      }
    } catch (e) {
      _errorMessage = "Google Sign-In Error: ${e.toString()}";

      final message = e.toString();
      if (message.contains('ApiException: 10')) {
        ToastService.showError(
          'Google Sign-In failed. Please ensure the app is properly '
          'configured (SHA-1 / Google Cloud Console).',
        );
      } else {
        ToastService.showError(_errorMessage!);
      }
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
    await tokenService.clearUserRole();
    _user = null;

    _isLoginLoading = false;
    notifyListeners();
  }

  // ── Role helpers ──────────────────────────────────────────────────────

  /// Returns the current user's role string ("STUDENT" or "MENTOR").
  ///
  /// Prefers the in-memory [_user] object. Falls back to persisted storage
  /// so that the splash page can determine routing after app restarts.
  Future<String> getUserRole() async {
    if (_user != null) {
      return _user!.isMentor ? 'MENTOR' : 'STUDENT';
    }
    final storedRole = await tokenService.getUserRole();
    return storedRole ?? 'STUDENT';
  }

  /// Persists the user's role so that the correct profile page can be shown
  /// after app restarts.
  Future<void> _saveUserRole(UserEntity user) async {
    if (user.role != null) {
      await tokenService.saveUserRole(user.isMentor ? 'MENTOR' : 'STUDENT');
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────

  Future<void> _saveTokens(UserEntity user) async {
    if (user.token != null && user.refreshToken != null) {
      await tokenService.saveTokens(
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
