import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:glimmcatcher/UI/service/api_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:glimmcatcher/UI/service/user_service.dart';
import 'package:glimmcatcher/UI/service/google_signin_service.dart';
import 'package:glimmcatcher/UI/service/facebook_signin_service.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  var obscureText = true.obs;
  var isChecked = false.obs;
  var isLoading = false.obs;
  var isGoogleLoading = false.obs;
  var isFacebookLoading = false.obs; // Add Facebook loading state

  // Storage keys
  static const String _rememberMeKey = 'remember_me';
  static const String _savedEmailKey = 'saved_email';
  static const String _savedPasswordKey = 'saved_password';

  final _storage = GetStorage();
  final GoogleSignInService _googleSignInService = GoogleSignInService();
  final FacebookSignInService _facebookSignInService = FacebookSignInService(); // Add Facebook service

  @override
  void onInit() {
    super.onInit();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final rememberMe = _storage.read(_rememberMeKey) ?? false;

    if (rememberMe) {
      final savedEmail = _storage.read(_savedEmailKey) ?? '';
      final savedPassword = _storage.read(_savedPasswordKey) ?? '';

      emailController.text = savedEmail;
      passwordController.text = savedPassword;
      isChecked.value = true;
    }
  }

  Future<void> _saveCredentials() async {
    if (isChecked.value) {
      _storage.write(_rememberMeKey, true);
      _storage.write(_savedEmailKey, emailController.text.trim());
      _storage.write(_savedPasswordKey, passwordController.text);
    } else {
      _clearSavedCredentials();
    }
  }

  void _clearSavedCredentials() {
    _storage.remove(_rememberMeKey);
    _storage.remove(_savedEmailKey);
    _storage.remove(_savedPasswordKey);
  }

  void togglePasswordVisibility() {
    obscureText.value = !obscureText.value;
  }

  void toggleCheckbox(bool? value) {
    isChecked.value = value ?? false;
    if (!isChecked.value) {
      _clearSavedCredentials();
    }
  }

  bool validateForm() => formKey.currentState?.validate() ?? false;

  void clearAllFields() {
    emailController.clear();
    passwordController.clear();
    obscureText.value = true;
    isChecked.value = false;
    isLoading.value = false;
    isFacebookLoading.value = false; // Clear Facebook loading state
    _clearSavedCredentials();
  }

  // Regular email/password login
  Future<bool> login() async {
    if (!validateForm()) return false;

    isLoading.value = true;
    try {
      final result = await ApiService.loginUser({
        'email': emailController.text.trim(),
        'password': passwordController.text,
      });

      if (result['success']) {
        final data = result['data'];
        final accessToken = data['data']?['accessToken'];
        final refreshToken = data['data']?['refreshToken'];
        final userData = data['data']?['user'];

        if (accessToken != null && refreshToken != null && userData != null) {
          await TokenService.saveTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
          );

          await UserService.saveUserData(userData);
          await _saveCredentials();
          TokenService.clearSignupToken();

          final userName = UserService.getUserDisplayName();
          Get.snackbar('Success', 'Welcome back, $userName!',
              backgroundColor: Colors.green,
              colorText: Colors.white,
              duration: const Duration(seconds: 2));

          print('Login successful for user: ${UserService.getUserEmail()}');
          print('User ID: ${UserService.getUserId()}');
          print('User Name: ${UserService.getUserName()}');

          return true;
        } else {
          Get.snackbar('Error', 'Invalid response - missing data',
              backgroundColor: Colors.red,
              colorText: Colors.white,
              duration: const Duration(seconds: 3));
          return false;
        }
      } else {
        String errorMessage = result['message'] ?? 'Login failed';
        if (errorMessage.toLowerCase().contains('not found') ||
            errorMessage.toLowerCase().contains('invalid email')) {
          errorMessage = 'Email not found. Please check or sign up.';
        } else if (errorMessage.toLowerCase().contains('password') ||
            errorMessage.toLowerCase().contains('incorrect')) {
          errorMessage = 'Incorrect password. Please try again.';
        } else if (errorMessage.toLowerCase().contains('not verified')) {
          errorMessage = 'Please verify your email first.';
        }

        Get.snackbar('Login Failed', errorMessage,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3));
        return false;
      }
    } catch (e) {
      print('Login error: $e');
      Get.snackbar('Network Error', 'Check internet connection.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Google Sign-In method
  Future<bool> signInWithGoogle() async {
    isGoogleLoading.value = true;
    try {
      final result = await _googleSignInService.signInWithGoogle();

      if (result == null) {
        Get.snackbar('Cancelled', 'Google sign-in was cancelled',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 2));
        return false;
      }

      if (result['success'] == false) {
        Get.snackbar('Error', result['message'] ?? 'Google sign-in failed',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3));
        return false;
      }

      // Success case
      final accessToken = result['accessToken'];
      final refreshToken = result['refreshToken'];
      final userData = result['user'];

      if (accessToken != null && userData != null) {
        // Save tokens
        await TokenService.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken ?? '',
        );

        // Save user data
        await UserService.saveUserData(userData);

        // Clear signup token if exists
        TokenService.clearSignupToken();

        // Show success message
        final userName = UserService.getUserDisplayName();
        Get.snackbar('Success', 'Welcome, $userName!',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 2));

        print('Google login successful for user: ${UserService.getUserEmail()}');
        print('User ID: ${UserService.getUserId()}');
        print('User Name: ${UserService.getUserName()}');

        return true;
      } else {
        Get.snackbar('Error', 'Invalid response from Google sign-in',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3));
        return false;
      }
    } catch (e) {
      print('Google Sign-In error: $e');
      Get.snackbar('Network Error', 'Failed to sign in with Google',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3));
      return false;
    } finally {
      isGoogleLoading.value = false;
    }
  }

  // Facebook Sign-In method
  Future<bool> signInWithFacebook() async {
    isFacebookLoading.value = true;
    try {
      final result = await _facebookSignInService.signInWithFacebook();

      if (result == null) {
        Get.snackbar('Cancelled', 'Facebook sign-in was cancelled',
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: const Duration(seconds: 2));
        return false;
      }

      if (result['success'] == false) {
        Get.snackbar('Error', result['message'] ?? 'Facebook sign-in failed',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3));
        return false;
      }

      // Success case
      final accessToken = result['accessToken'];
      final refreshToken = result['refreshToken'];
      final userData = result['user'];

      if (accessToken != null && userData != null) {
        // Save tokens
        await TokenService.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken ?? '',
        );

        // Save user data
        await UserService.saveUserData(userData);

        // Clear signup token if exists
        TokenService.clearSignupToken();

        // Show success message
        final userName = UserService.getUserDisplayName();
        Get.snackbar('Success', 'Welcome, $userName!',
            backgroundColor: Colors.green,
            colorText: Colors.white,
            duration: const Duration(seconds: 2));

        print('Facebook login successful for user: ${UserService.getUserEmail()}');
        print('User ID: ${UserService.getUserId()}');
        print('User Name: ${UserService.getUserName()}');

        return true;
      } else {
        Get.snackbar('Error', 'Invalid response from Facebook sign-in',
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 3));
        return false;
      }
    } catch (e) {
      print('Facebook Sign-In error: $e');
      Get.snackbar('Network Error', 'Failed to sign in with Facebook',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          duration: const Duration(seconds: 3));
      return false;
    } finally {
      isFacebookLoading.value = false;
    }
  }

  // Handle Facebook sign-in with navigation
  Future<void> handleFacebookLogin() async {
    final success = await signInWithFacebook();
    if (success) {
      // Navigate to main screen or handle success
      print('Facebook login successful');
    }
  }

  // Handle Google sign-in with navigation
  Future<void> handleGoogleLogin() async {
    final success = await signInWithGoogle();
    if (success) {
      // Navigate to main screen or handle success
      print('Google login successful');
    }
  }

  void handleLogin() {
    login().then((success) {
      if (success) {
        print('User logged in successfully');
        print('Saved user data: ${UserService.getUserData()}');
      }
    });
  }

  static Future<bool> shouldAutoLogin() async {
    final storage = GetStorage();
    return storage.read(_rememberMeKey) ?? false;
  }

  static Future<String> getSavedEmail() async {
    final storage = GetStorage();
    return storage.read(_savedEmailKey) ?? '';
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}