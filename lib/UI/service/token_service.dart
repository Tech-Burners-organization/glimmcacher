import 'package:get_storage/get_storage.dart';

class TokenService {
  static final _storage = GetStorage();
  static const _signupTokenKey = 'signup_token';
  static const _loginTokenKey = 'login_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _resetPasswordTokenKey = 'reset_password_token';

  // Save signup token (used during registration/OTP)
  static Future<void> saveSignupToken(String token) async {
    try {
      print('Attempting to save signup token: $token');
      await _storage.write(_signupTokenKey, token);

      // Verify write operation
      final savedToken = _storage.read(_signupTokenKey);
      if (savedToken == token) {
        print('Signup token saved successfully');
      } else {
        print('Signup token storage verification failed');
      }
    } catch (e) {
      print('Signup token storage error: $e');
      rethrow;
    }
  }

  // Get signup token
  static String? getSignupToken() {
    return _storage.read(_signupTokenKey);
  }

  // Save login token (access token)
  static Future<void> saveLoginToken(String token) async {
    try {
      print('Saving login token: ${token.substring(0, 30)}...');
      await _storage.write(_loginTokenKey, token);

      // Verify write operation
      final savedToken = _storage.read(_loginTokenKey);
      if (savedToken == token) {
        print('Login token saved successfully');
      } else {
        print('Login token storage verification failed');
      }
    } catch (e) {
      print('Login token storage error: $e');
      rethrow;
    }
  }

  // Get login token (access token)
  static String? getLoginToken() {
    return _storage.read(_loginTokenKey);
  }

  // Save refresh token
  static Future<void> saveRefreshToken(String token) async {
    try {
      print('Saving refresh token: ${token.substring(0, 30)}...');
      await _storage.write(_refreshTokenKey, token);

      // Verify write operation
      final savedToken = _storage.read(_refreshTokenKey);
      if (savedToken == token) {
        print('Refresh token saved successfully');
      } else {
        print('Refresh token storage verification failed');
      }
    } catch (e) {
      print('Refresh token storage error: $e');
      rethrow;
    }
  }

  // Get refresh token
  static String? getRefreshToken() {
    return _storage.read(_refreshTokenKey);
  }

  // Save both access and refresh tokens together
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      await saveLoginToken(accessToken);
      await saveRefreshToken(refreshToken);
      print('Both tokens saved successfully');
    } catch (e) {
      print('Error saving tokens: $e');
      rethrow;
    }
  }

  // Save reset password token
  static Future<void> saveResetPasswordToken(String token) async {
    try {
      print('Saving reset password token: ${token.substring(0, 30)}...');
      await _storage.write(_resetPasswordTokenKey, token);

      // Verify write operation
      final savedToken = _storage.read(_resetPasswordTokenKey);
      if (savedToken == token) {
        print('Reset password token saved successfully');
      } else {
        print('Reset password token storage verification failed');
      }
    } catch (e) {
      print('Reset password token storage error: $e');
      rethrow;
    }
  }

  // Get reset password token
  static String? getResetPasswordToken() {
    return _storage.read(_resetPasswordTokenKey);
  }

  // Check if reset password token exists
  static bool hasResetPasswordToken() {
    return _storage.hasData(_resetPasswordTokenKey);
  }

  // Clear reset password token
  static void clearResetPasswordToken() {
    _storage.remove(_resetPasswordTokenKey);
    print('Reset password token cleared');
  }

  // Check if refresh token exists
  static bool hasRefreshToken() {
    return _storage.hasData(_refreshTokenKey);
  }

  // Clear refresh token
  static void clearRefreshToken() {
    _storage.remove(_refreshTokenKey);
    print('Refresh token cleared');
  }

  // Save token (backward compatibility - now saves as signup token)
  static void saveToken(String token) {
    saveSignupToken(token);
  }

  // Get token (backward compatibility - returns signup token)
  static String? getToken() {
    return getSignupToken();
  }

  // Clear all tokens
  static void clearAllTokens() {
    _storage.remove(_signupTokenKey);
    _storage.remove(_loginTokenKey);
    _storage.remove(_refreshTokenKey);
    _storage.remove(_resetPasswordTokenKey);
    print('All tokens cleared');
  }

  // Clear only signup token
  static void clearSignupToken() {
    _storage.remove(_signupTokenKey);
    print('Signup token cleared');
  }

  // Clear only login token
  static void clearLoginToken() {
    _storage.remove(_loginTokenKey);
    print('Login token cleared');
  }

  // Check if user is logged in (has login token)
  static bool isLoggedIn() {
    return _storage.hasData(_loginTokenKey);
  }

  // Check if signup token exists
  static bool hasSignupToken() {
    return _storage.hasData(_signupTokenKey);
  }

  // Check if login token exists
  static bool hasLoginToken() {
    return _storage.hasData(_loginTokenKey);
  }

  // Backward compatibility
  static void clearToken() {
    clearSignupToken();
  }

  // Check if token exists (backward compatibility)
  static bool hasToken() {
    return hasSignupToken();
  }

  // For logout functionality - clears both access and refresh tokens
  static void logout() {
    clearLoginToken();
    clearRefreshToken();
    print('User logged out successfully');
  }
}