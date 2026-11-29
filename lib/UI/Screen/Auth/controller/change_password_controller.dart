import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/auth_screen.dart';
import 'package:glimmcatcher/UI/Widgets/onBoarding.dart';
import 'package:glimmcatcher/UI/service/api_service.dart';
import 'package:glimmcatcher/core/routes.dart';

class ChangePasswordController extends GetxController {
  // Text Controllers
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Form Key
  final formKey = GlobalKey<FormState>();

  // Observables
  var isLoading = false.obs;
  var oldPasswordObscure = true.obs;
  var newPasswordObscure = true.obs;
  var confirmPasswordObscure = true.obs;

  // Toggle password visibility methods
  void toggleOldPasswordVisibility() {
    oldPasswordObscure.value = !oldPasswordObscure.value;
  }

  void toggleNewPasswordVisibility() {
    newPasswordObscure.value = !newPasswordObscure.value;
  }

  void toggleConfirmPasswordVisibility() {
    confirmPasswordObscure.value = !confirmPasswordObscure.value;
  }

  // Validation methods
  String? validateOldPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your old password';
    }
    return null;
  }

  String? validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter new password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != newPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Change password method
  Future<void> changePassword() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    // Additional validation to ensure new passwords match
    if (newPasswordController.text != confirmPasswordController.text) {
      Get.snackbar(
        'Error',
        'New password and confirm password do not match',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    // Check if old password is same as new password
    if (oldPasswordController.text == newPasswordController.text) {
      Get.snackbar(
        'Error',
        'New password must be different from old password',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    try {
      isLoading.value = true;

      final result = await ApiService.changePassword(
        oldPassword: oldPasswordController.text,
        newPassword: newPasswordController.text,
        confirmPassword: confirmPasswordController.text,
      );

      if (result['success']) {
        // Show success message
        Get.snackbar(
          'Success',
          result['message'] ?? 'Password changed successfully',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        // Clear form
        clearForm();

        // Navigate back or to appropriate screen
        //Get.back();
        // Optional: Navigate to login screen if token was invalidated
        Get.offAll(() => const OnboardingView());
        //Get.offAllNamed(AppRoutes.AUTHPAGE);

      } else {
        // Handle different error scenarios
        if (result['requiresLogin'] == true) {
          Get.snackbar(
            'Session Expired',
            'Please login again to continue',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.orange.withOpacity(0.8),
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );

          // Navigate to login screen
          Get.offAllNamed('/login');
        } else {
          Get.snackbar(
            'Error',
            result['message'] ?? 'Failed to change password',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red.withOpacity(0.8),
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An unexpected error occurred. Please try again.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      print('Change password error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Clear form method
  void clearForm() {
    oldPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
  }

  // Reset password visibility
  void resetPasswordVisibility() {
    oldPasswordObscure.value = true;
    newPasswordObscure.value = true;
    confirmPasswordObscure.value = true;
  }

  @override
  void onClose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}