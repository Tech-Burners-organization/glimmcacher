import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:glimmcatcher/UI/Screen/Auth/auth_screen.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/auth_controller.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/login_controller.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/signup_controller.dart';
import 'package:glimmcatcher/UI/service/api_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'dart:async';
import 'dart:math' as math;

class OtpVerifyController extends GetxController {
  // Make these non-nullable and initialize immediately
  late final TextEditingController _otpTextController;
  late final GlobalKey<FormState> _formKey;

  String email = '';
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var canResend = true.obs;
  var resendTimer = 0.obs;
  var otpLength = 0.obs;

  Timer? _resendTimer;
  static const int _resendDelay = 60; // 60 seconds

  // Public getters
  TextEditingController get otpTextController => _otpTextController;
  GlobalKey<FormState> get formKey => _formKey;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  void _initializeController() {
    // Initialize controllers once and keep them
    _otpTextController = TextEditingController();
    _formKey = GlobalKey<FormState>();

    // Setup text controller listener
    _setupTextControllerListener();

    // Reset all observable values
    isLoading.value = false;
    errorMessage.value = '';
    canResend.value = true;
    resendTimer.value = 0;
    otpLength.value = 0;

    // Get email from arguments
    email = Get.arguments as String? ?? '';

    _logControllerState();
  }

  void _setupTextControllerListener() {
    _otpTextController.addListener(() {
      otpLength.value = _otpTextController.text.length;
      // Clear error when user starts typing
      if (errorMessage.value.isNotEmpty && _otpTextController.text.isNotEmpty) {
        errorMessage.value = '';
      }
    });
  }

  void _logControllerState() {
    print('OTP Controller Initialized');
    print('Received email: $email');
    print('Storage keys: ${GetStorage().getKeys()}');
    print('Signup token exists: ${TokenService.hasSignupToken()}');

    String? token = TokenService.getSignupToken();
    if (token != null && token.isNotEmpty) {
      print('Token (first 30 chars): ${token.substring(0, math.min(30, token.length))}...');
    }
  }

  Future<void> verifyOTP() async {
    if (isLoading.value) return;

    // Clear previous error
    errorMessage.value = '';

    // Validate form
    if (!formKey.currentState!.validate()) {
      errorMessage.value = 'Please enter a valid OTP';
      return;
    }

    // Check OTP length
    final otpCode = _otpTextController.text.trim();
    if (otpCode.length < 4) {
      errorMessage.value = 'Please enter complete OTP';
      return;
    }

    try {
      isLoading.value = true;
      final signupToken = TokenService.getSignupToken();

      if (signupToken == null || signupToken.isEmpty) {
        errorMessage.value = 'Session expired. Please register again.';
        await Future.delayed(const Duration(seconds: 2));
        _navigateToAuth();
        return;
      }

      print('Verifying OTP: $otpCode');
      print('Using token (first 50 chars): ${signupToken.substring(0, math.min(50, signupToken.length))}...');

      final response = await ApiService.verifyOtp(otpCode, signupToken);
      print('Full API Response: $response');

      if (response['success'] == true) {
        await _handleSuccessfulVerification(response);
      } else {
        await _handleVerificationError(response);
      }
    } catch (e) {
      print('Error during OTP verification: $e');
      errorMessage.value = 'Verification failed. Please try again.';
      _safeClearOtp();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resendOTP() async {
    if (isLoading.value || !canResend.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      if (email.isEmpty) {
        errorMessage.value = 'Email not found. Please try again.';
        return;
      }

      final response = await ApiService.resendOtp(email);

      if (response['success'] == true) {
        _showSuccess('New OTP sent to $email');
        _safeClearOtp();
        _startResendTimer();
      } else {
        errorMessage.value = response['message'] ?? 'Failed to resend OTP. Please try again.';
      }
    } catch (e) {
      print('Error resending OTP: $e');
      errorMessage.value = 'Failed to resend OTP. Please check your connection.';
    } finally {
      isLoading.value = false;
    }
  }

  void _startResendTimer() {
    canResend.value = false;
    resendTimer.value = _resendDelay;

    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendTimer.value > 0) {
        resendTimer.value--;
      } else {
        canResend.value = true;
        timer.cancel();
      }
    });
  }

  void _safeClearOtp() {
    try {
      _otpTextController.clear();
      otpLength.value = 0;
    } catch (e) {
      print('Error clearing OTP controller: $e');
    }
  }

  void _navigateToAuth() {
    TokenService.clearSignupToken();
    _clearAllControllers();
    _cancelTimer();

    Get.delete<OtpVerifyController>();

    Get.until((route) => route.isFirst);
    Get.off(() => const AuthScreen(), arguments: {'showLogin': true});
  }

  void _clearAllControllers() {
    try {
      // Clear SignUp controller if it exists
      if (Get.isRegistered<SignUpController>()) {
        final signUpController = Get.find<SignUpController>();
        signUpController.clearAllFields();
      }

      // Clear Login controller if it exists
      if (Get.isRegistered<LoginController>()) {
        final loginController = Get.find<LoginController>();
        loginController.clearAllFields();
      }

      // Clear Auth controller and set to login tab
      if (Get.isRegistered<AuthController>()) {
        final authController = Get.find<AuthController>();
        authController.setLoginTab();
      }
    } catch (e) {
      print('Error clearing controllers: $e');
    }
  }

  Future<void> _handleSuccessfulVerification(Map<String, dynamic> response) async {
    final data = response['data'];
    String? loginToken;

    if (data != null) {
      if (data['data'] != null && data['data']['token'] != null) {
        loginToken = data['data']['token'];
      } else if (data['token'] != null) {
        loginToken = data['token'];
      }
    }

    if (loginToken != null && loginToken.isNotEmpty) {
      await TokenService.saveLoginToken(loginToken);
      TokenService.clearSignupToken();
      _showSuccess('Registration successful! Redirecting to login...');
      await Future.delayed(const Duration(seconds: 2));
      _navigateToAuth();
    } else {
      errorMessage.value = 'Registration completed but login token not received. Please login manually.';
      await Future.delayed(const Duration(seconds: 3));
      _navigateToAuth();
    }
  }

  Future<void> _handleVerificationError(Map<String, dynamic> response) async {
    final message = response['message'] ?? 'Invalid OTP. Please try again.';

    if (response['tokenExpired'] == true || response['authError'] == true) {
      errorMessage.value = 'Your session has expired. Please register again.';
      await Future.delayed(const Duration(seconds: 2));
      _navigateToAuth();
    } else {
      errorMessage.value = message;
      _safeClearOtp();

      // If OTP is wrong, start resend timer
      if (message.toLowerCase().contains('invalid') || message.toLowerCase().contains('wrong')) {
        _startResendTimer();
      }
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  void _cancelTimer() {
    _resendTimer?.cancel();
    _resendTimer = null;
  }

  void resetController() {
    _safeClearOtp();
    errorMessage.value = '';
    isLoading.value = false;
    canResend.value = true;
    resendTimer.value = 0;
    _cancelTimer();
  }

  // Method to check if OTP is complete
  bool get isOtpComplete => otpLength.value >= 4;

  // Method to get formatted timer text
  String get timerText {
    int minutes = resendTimer.value ~/ 60;
    int seconds = resendTimer.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _cancelTimer();
    // Only dispose the controller once during cleanup
    _otpTextController.dispose();
    super.onClose();
  }
}