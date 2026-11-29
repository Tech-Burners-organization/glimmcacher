import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/service/api_service.dart';
import 'package:glimmcatcher/UI/service/token_service.dart';
import 'package:glimmcatcher/core/routes.dart';

class VerifyController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  bool validateForm() {
    return formKey.currentState?.validate() ?? false;
  }

  Future<void> sendForgotPasswordRequest(BuildContext context) async {
    final email = emailController.text.trim();
    if (!validateForm()) return;

    final result = await ApiService.forgotPassword(email);

    if (result['success']) {
      if (result['data']?['token'] != null) {
        await TokenService.saveResetPasswordToken(result['data']['token']);
        print('Reset password token saved: ${result['data']['token']}');
      }
      Get.snackbar('Success', result['message'], snackPosition: SnackPosition.TOP);

      Get.toNamed(AppRoutes.FORGOTOTPVERIFY);
    } else {
      Get.snackbar('Error', result['message'], snackPosition: SnackPosition.TOP);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
