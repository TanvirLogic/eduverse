import 'secure_storage.dart';

/// Service that manages access / refresh token persistence.
///
/// Wraps [SecureStorage] so that presentation-layer providers and data
/// sources never depend on the storage implementation directly.
class TokenService {
  /// Persists a pair of access and refresh tokens.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) => SecureStorage.saveTokens(
    accessToken: accessToken,
    refreshToken: refreshToken,
  );

  /// Reads the stored refresh token (for token-refresh flows).
  Future<String?> getRefreshToken() => SecureStorage.getRefreshToken();

  /// Reads the stored access token (for authenticated API calls).
  Future<String?> getAccessToken() => SecureStorage.getAccessToken();

  /// Removes all stored tokens (e.g. on logout).
  Future<void> clearTokens() => SecureStorage.clearTokens();

  // ── Role persistence ────────────────────────────────────────────────

  /// Persists the user's role ("STUDENT" or "MENTOR") so that the correct
  /// profile page can be shown after app restarts without fetching the profile.
  Future<void> saveUserRole(String role) => SecureStorage.saveUserRole(role);

  /// Retrieves the persisted user role, or null if none was saved.
  Future<String?> getUserRole() => SecureStorage.getUserRole();

  /// Removes the persisted user role (called on logout).
  Future<void> clearUserRole() => SecureStorage.clearUserRole();
}
