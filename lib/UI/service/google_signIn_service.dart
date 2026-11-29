import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class GoogleSignInService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      // Sign out first to ensure fresh authentication
      await _googleSignIn.signOut();

      final account = await _googleSignIn.signIn();
      if (account == null) {
        debugPrint("⚠️ Google sign-in cancelled by user.");
        return null;
      }

      debugPrint("📧 Email: ${account.email}");
      debugPrint("👤 Display Name: ${account.displayName}");

      final auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null) {
        debugPrint("❌ idToken is null.");
        return null;
      }

      debugPrint("🔑 ID Token obtained successfully");

      // Send idToken to your backend API
      final response = await http.post(
        Uri.parse('https://glimmcatcher-backend.onrender.com/api/v1/auth/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'idToken': idToken,
        }),
      );

      debugPrint("🌐 Status code: ${response.statusCode}");
      debugPrint("🧾 Response body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final Map<String, dynamic> responseData = jsonDecode(response.body);

          if (responseData['success'] == true) {
            final data = responseData['data'];

            if (data != null && data.containsKey('accessToken') && data.containsKey('user')) {
              return {
                'success': true,
                'accessToken': data['accessToken'],
                'refreshToken': data['refreshToken'], // If available
                'user': data['user'],
              };
            } else {
              debugPrint("❌ Response missing required fields: $responseData");
              return null;
            }
          } else {
            debugPrint("❌ API returned success: false - ${responseData['message']}");
            return {
              'success': false,
              'message': responseData['message'] ?? 'Google sign-in failed',
            };
          }
        } catch (e) {
          debugPrint("❌ Error decoding response body: $e");
          return null;
        }
      } else {
        debugPrint("❌ Login failed: ${response.statusCode} ${response.body}");
        try {
          final errorData = jsonDecode(response.body);
          return {
            'success': false,
            'message': errorData['message'] ?? 'Google sign-in failed',
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Google sign-in failed. Please try again.',
          };
        }
      }
    } catch (e) {
      debugPrint("❌ Google Sign-In Error: $e");
      return {
        'success': false,
        'message': 'Google sign-in failed. Please check your internet connection.',
      };
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      debugPrint("✅ Google sign-out successful");
    } catch (e) {
      debugPrint("❌ Google sign-out error: $e");
    }
  }

  Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }
}