import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:glimmcatcher/UI/service/api_service.dart';

class FacebookSignInService {
  // Sign in with Facebook
  Future<Map<String, dynamic>?> signInWithFacebook() async {
    try {
      // Trigger Facebook login with updated API
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
        loginBehavior: LoginBehavior.nativeWithFallback,
      );

      if (result.status == LoginStatus.success) {
        // Get access token
        final AccessToken accessToken = result.accessToken!;

        // Get user data from Facebook with updated API
        final userData = await FacebookAuth.instance.getUserData(
          fields: "id,name,email,picture.width(200).height(200)",
        );

        print('Facebook User Data: $userData');
        print('Facebook Access Token: ${accessToken.tokenString}');

        // Send token to your backend
        final backendResponse = await _sendTokenToBackend(accessToken.tokenString);

        if (backendResponse['success']) {
          return {
            'success': true,
            'accessToken': backendResponse['data']['accessToken'],
            'refreshToken': backendResponse['data']['refreshToken'],
            'user': backendResponse['data']['user'],
            'facebookData': userData,
          };
        } else {
          return {
            'success': false,
            'message': backendResponse['message'] ?? 'Backend authentication failed',
          };
        }
      } else if (result.status == LoginStatus.cancelled) {
        return null; // User cancelled
      } else {
        return {
          'success': false,
          'message': 'Facebook login failed: ${result.message}',
        };
      }
    } catch (e) {
      print('Facebook Sign-In Error: $e');
      return {
        'success': false,
        'message': 'Facebook sign-in error: $e',
      };
    }
  }

  // Send Facebook token to your backend
  Future<Map<String, dynamic>> _sendTokenToBackend(String facebookToken) async {
    try {
      final response = await ApiService.post(
        'https://glimmcatcher-backend.onrender.com/api/v1/auth/facebook',
        data: {
          'accessToken': facebookToken,
        },
      );

      return response;
    } catch (e) {
      print('Backend Facebook auth error: $e');
      return {
        'success': false,
        'message': 'Failed to authenticate with backend: $e',
      };
    }
  }

  // Sign out from Facebook
  Future<void> signOut() async {
    try {
      await FacebookAuth.instance.logOut();
      print('Facebook sign out successful');
    } catch (e) {
      print('Facebook sign out error: $e');
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    try {
      final AccessToken? accessToken = await FacebookAuth.instance.accessToken;
      if (accessToken == null) return false;

      // Since we can't check expiration directly, try to get user data
      // If this fails, the token is likely expired
      try {
        await FacebookAuth.instance.getUserData(fields: "id");
        return true; // Token is valid if we can get user data
      } catch (e) {
        print('Token validation failed: $e');
        return false; // Token is expired or invalid
      }
    } catch (e) {
      print('Facebook login check error: $e');
      return false;
    }
  }

  // Get current user info
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final bool loggedIn = await isLoggedIn();
      if (loggedIn) {
        return await FacebookAuth.instance.getUserData(
          fields: "id,name,email,picture.width(200).height(200)",
        );
      }
      return null;
    } catch (e) {
      print('Get Facebook user error: $e');
      return null;
    }
  }

  // Get user permissions - Alternative approach using granted permissions
  Future<List<String>> getUserPermissions() async {
    try {
      // First check if user is logged in
      final bool loggedIn = await isLoggedIn();
      if (!loggedIn) return [];

      // Try to get permissions by making a request to Facebook Graph API
      // This is a workaround since direct permissions getter is not available
      try {
        final userData = await FacebookAuth.instance.getUserData(
          fields: "permissions",
        );

        if (userData['permissions'] != null && userData['permissions']['data'] != null) {
          final List<dynamic> permissionsData = userData['permissions']['data'];
          return permissionsData
              .where((perm) => perm['status'] == 'granted')
              .map((perm) => perm['permission'].toString())
              .toList();
        }
      } catch (e) {
        print('Error getting permissions from Graph API: $e');
      }

      // Fallback: return commonly granted permissions
      return ['public_profile', 'email'];
    } catch (e) {
      print('Get permissions error: $e');
      return [];
    }
  }

  // Check specific permission
  Future<bool> hasPermission(String permission) async {
    try {
      final permissions = await getUserPermissions();
      return permissions.contains(permission);
    } catch (e) {
      print('Permission check error: $e');
      return false;
    }
  }

  // Helper method to check token validity
  Future<bool> isTokenValid() async {
    try {
      final AccessToken? accessToken = await FacebookAuth.instance.accessToken;
      if (accessToken == null) return false;

      // Test token validity by making a simple API call
      try {
        await FacebookAuth.instance.getUserData(fields: "id");
        return true;
      } catch (e) {
        print('Token validation failed: $e');
        return false;
      }
    } catch (e) {
      print('Token validation error: $e');
      return false;
    }
  }

  // Get token information
  Future<Map<String, dynamic>?> getTokenInfo() async {
    try {
      final AccessToken? accessToken = await FacebookAuth.instance.accessToken;
      if (accessToken == null) return null;

      return {
        'tokenString': accessToken.tokenString,
        'type': accessToken.type.toString(),
        'isValid': await isTokenValid(),
      };
    } catch (e) {
      print('Get token info error: $e');
      return null;
    }
  }

  // Refresh token if needed (Facebook handles this automatically)
  Future<bool> refreshTokenIfNeeded() async {
    try {
      final bool isValid = await isTokenValid();
      if (!isValid) {
        // Facebook SDK handles token refresh automatically
        // Try to get fresh user data which may trigger a refresh
        try {
          final userData = await FacebookAuth.instance.getUserData(fields: "id");
          return userData != null;
        } catch (e) {
          print('Token refresh failed: $e');
          return false;
        }
      }
      return true;
    } catch (e) {
      print('Token refresh error: $e');
      return false;
    }
  }
}