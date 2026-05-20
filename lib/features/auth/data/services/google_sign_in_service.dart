import 'package:edtech/global/core/config/app_config.dart';
import 'package:edtech/global/core/services/logger_service.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Service that encapsulates the Google Sign-In SDK interactions.
///
/// Lives in the **data** layer so that presentation providers never import
/// platform-specific packages such as `google_sign_in`.
class GoogleSignInService {
  /// Attempts a Google Sign-In and returns the idToken on success, or `null`
  /// if the user cancels.
  Future<String?> signIn() async {
    final googleSignIn = GoogleSignIn(
      clientId: AppConfig.googleClientId,
      scopes: ['email', 'profile'],
    );

    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      AppLogger.i('Google Sign-In cancelled by user');
      return null;
    }

    final googleAuth = await googleUser.authentication;
    if (googleAuth.idToken == null) {
      AppLogger.w('Google Sign-In: no idToken received');
      return null;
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

    return googleAuth.idToken;
  }
}
