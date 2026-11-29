import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:math' as math;
import 'package:glimmcatcher/UI/Screen/Auth/auth_screen.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:glimmcatcher/UI/service/api_service.dart';
import 'package:glimmcatcher/core/routes.dart';

class OTPForgotVerifyController extends GetxController {
  final otpCtrl = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String email = '';
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> verifyOTP() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      await _verifyForgotPasswordOTP();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _verifyForgotPasswordOTP() async {
    String otpCode = otpCtrl.text.trim();
    print('Forgot Password OTP Code: $otpCode');

    if (!TokenService.hasResetPasswordToken()) {
      _showError('Reset session expired. Please request forgot password again.');
      _navigateToAuth();
      return;
    }

    try {
      final result = await ApiService.verifyForgotPasswordOTP(otpCode);
      print('Verify Forgot Password OTP Response: $result');

      if (result['success'] == true) {
        if (result['data']?['token'] != null) {
          await TokenService.saveResetPasswordToken(result['data']['token']);
          print('Saving reset password token: ${result['data']['token']}');
        }
        _showSuccess('OTP verified successfully. Please set your new password.');

        await Future.delayed(const Duration(milliseconds: 100));

        Get.offNamed(AppRoutes.RESETPASSWORD);
      } else {
        _showError(result['message'] ?? 'OTP verification failed');
        otpCtrl.clear();
      }
    } catch (e) {
      print('Error verifying forgot password OTP: $e');
      _showError('Something went wrong. Please try again.');
      otpCtrl.clear();
    }
  }

  Future<void> resendOTP() async {
    if (email.isEmpty) {
      _showError('Email not found. Please request forgot password again.');
      _navigateToAuth();
      return;
    }

    isLoading.value = true;

    try {
      final result = await ApiService.forgotPassword(email);

      if (result['success'] == true) {
        if (result['data']?['token'] != null) {
          await TokenService.saveResetPasswordToken(result['data']['token']);
          print('New reset password token saved after resend: ${result['data']['token']}');
        }

        _showSuccess('OTP sent successfully to your email.');
      } else {
        _showError(result['message'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      print('Error resending forgot password OTP: $e');
      _showError('Failed to resend OTP. Please try again.');
    } finally {
      isLoading.value = false;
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
    );
  }

  void _navigateToAuth() {
    TokenService.clearAllTokens();
    Get.offAll(() => const AuthScreen());
  }

  void goBackToRegistration() {
    TokenService.clearSignupToken();
    Get.back();
  }

  @override
  void dispose() {
    otpCtrl.dispose();
    super.dispose();
  }
}
