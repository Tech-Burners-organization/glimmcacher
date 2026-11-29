import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/service/api_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:glimmcatcher/UI/Screen/Auth/auth_screen.dart';

class ResetPasswordController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  var obscureText = true.obs;
  var confirmObscureText = true.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (!TokenService.hasResetPasswordToken()) {
      _showError('Reset session expired. Please request forgot password again.');
      _navigateToAuth();
    }
  }

  void toggleObscure() {
    obscureText.value = !obscureText.value;
  }

  void toggleConfirmObscure() {
    confirmObscureText.value = !confirmObscureText.value;
  }

  bool validateForm() {
    return formKey.currentState?.validate() ?? false;
  }

  Future<void> resetPassword() async {
    if (!validateForm()) {
      return;
    }

    if (!TokenService.hasResetPasswordToken()) {
      _showError('Reset session expired. Please request forgot password again.');
      _navigateToAuth();
      return;
    }

    isLoading.value = true;

    try {
      final result = await ApiService.resetPassword(
        newPassword: passwordCtrl.text.trim(),
        confirmPassword: confirmPasswordCtrl.text.trim(),
      );

      if (result['success'] == true) {
        _showSuccess('Password reset successfully! Please login with your new password.');

        TokenService.clearAllTokens();

        await Future.delayed(Duration(seconds: 2));
        _navigateToAuth();
      } else {
        _showError(result['message'] ?? 'Password reset failed');
      }
    } catch (e) {
      print('Error resetting password: $e');
      _showError('Something went wrong. Please try again.');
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
      duration: Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
    );
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: Duration(seconds: 3),
      snackPosition: SnackPosition.TOP,
    );
  }

  void _navigateToAuth() {
    TokenService.clearAllTokens();
    Get.offAll(() => const AuthScreen());
  }

  @override
  void onClose() {
    passwordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.onClose();
  }
}