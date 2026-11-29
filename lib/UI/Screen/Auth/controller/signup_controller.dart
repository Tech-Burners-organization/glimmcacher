import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/otp_verify_controller.dart';
import 'package:glimmcatcher/UI/service/api_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:glimmcatcher/core/routes.dart';

class SignUpController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  var obscurePassword = true.obs;
  var obscureConfirmPassword = true.obs;
  var selectedGender = ''.obs;
  var phoneNumber = ''.obs;
  var countryCode = ''.obs;
  var isLoading = false.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  void setGender(String? gender) {
    selectedGender.value = gender ?? '';
  }

  void setPhoneNumber(String phone, String code) {
    phoneNumber.value = phone;
    countryCode.value = code;
  }

  bool validateForm() {
    return formKey.currentState?.validate() ?? false;
  }

  // Method to clear all form fields
  void clearAllFields() {
    fullNameController.clear();
    emailController.clear();
    phoneController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    selectedGender.value = '';
    phoneNumber.value = '';
    countryCode.value = '';
    obscurePassword.value = true;
    obscureConfirmPassword.value = true;
    isLoading.value = false;
  }

  // Helper method to check if error is about existing email/phone
  bool _isExistingUserError(Map<String, dynamic> response) {
    final message = response['message']?.toString().toLowerCase() ?? '';

    // Check if it's a duplicate key error or contains "already exists"
    if (message.contains('already exists') ||
        message.contains('duplicate') ||
        message.contains('invalid id')) {
      return true;
    }

    // Check errorSources for specific duplicate errors
    if (response['errorSources'] != null) {
      final errorSources = response['errorSources'] as List;
      for (var error in errorSources) {
        final errorMessage = error['message']?.toString().toLowerCase() ?? '';
        if (errorMessage.contains('already exists')) {
          return true;
        }
      }
    }

    return false;
  }

  // Helper method to extract user-friendly error message
  String _getErrorMessage(Map<String, dynamic> response) {
    // First check if it's an existing user error
    if (_isExistingUserError(response)) {
      if (response['errorSources'] != null) {
        final errorSources = response['errorSources'] as List;
        if (errorSources.isNotEmpty) {
          final errorMsg = errorSources[0]['message']?.toString() ?? '';
          if (errorMsg.contains('already exists')) {
            return errorMsg;
          }
        }
      }
      return 'User with this email or phone number already exists';
    }

    // Return the general message
    return response['message']?.toString() ?? 'Registration failed';
  }

  Future<bool> registerUser() async {
    if (!validateForm()) return false;

    try {
      isLoading.value = true;

      final response = await ApiService.registerUser({
        'fullName': fullNameController.text.trim(),
        'email': emailController.text.trim(),
        'password': passwordController.text,
        'confirmPassword': confirmPasswordController.text,
        'phoneNumber': phoneNumber.value.isNotEmpty
            ? phoneNumber.value
            : phoneController.text.trim(),
        'gender': selectedGender.value,
        'countryCode': countryCode.value,
        'role': 'user',
      });

      print('Full API response: ${response.toString()}');

      if (response['success'] == true) {

        String? token;
        if (response['data'] is Map &&
            response['data']['data'] is Map &&
            response['data']['data']['token'] != null) {
          token = response['data']['data']['token'].toString();
          print('Extracted token: $token');
        }

        if (token != null && token.isNotEmpty) {
          await TokenService.saveSignupToken(token);
          print('Token saved to storage. Verification: ${TokenService.getSignupToken() == token}');
        } else {
          print('Token extraction failed. Available paths:');
          print('data.token: ${response['data']?['token']}');
          print('data.data.token: ${response['data']?['data']?['token']}');
        }

        Get.snackbar(
          'Success',
          'Registration successful! Please verify your OTP.',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: Duration(seconds: 3),
        );
        return true;
      } else {
        // Handle different types of errors
        String errorMessage = _getErrorMessage(response);

        // Show specific snackbar for existing user
        if (_isExistingUserError(response)) {
          Get.snackbar(
            'Account Already Exists',
            errorMessage,
            backgroundColor: Colors.orange,
            colorText: Colors.white,
            duration: Duration(seconds: 4),
          );
        } else {
          // Show general error
          Get.snackbar(
            'Registration Failed',
            errorMessage,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: Duration(seconds: 3),
          );
        }
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Network Error',
        'Something went wrong: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 3),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void handleRegistration() {
    registerUser().then((success) {
      if (success) {
        if (Get.isRegistered<OtpVerifyController>()) {
          Get.delete<OtpVerifyController>();
        }
        Get.toNamed(
            AppRoutes.OTPVERIFY,
            arguments: emailController.text.trim()
        );
      }
    });
  }

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}