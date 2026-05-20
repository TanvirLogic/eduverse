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
}
