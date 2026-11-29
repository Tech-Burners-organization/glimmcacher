import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/reset_password_controller.dart';
import 'package:glimmcatcher/UI/Widgets/auth_screen_background.dart';
import 'package:glimmcatcher/UI/Widgets/gradiant_linear_button.dart';


class ResetPasswordScreen extends GetView<ResetPasswordController> {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        body: AuthScreenBackground(
          header: 'Reset Password',
          title: 'Reset your password',
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(height / 58),
              child: _resetPasswordFormBuild(height),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resetPasswordFormBuild(double height) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: height / 80),
          Text(
            'Set Password',
            style: TextStyle(
              color: const Color.fromARGB(255, 137, 136, 136),
              fontSize: height / 50,
            ),
          ),
          SizedBox(height: height / 200),
          Obx(() => TextFormField(
            controller: controller.passwordCtrl,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            obscureText: controller.obscureText.value,
            keyboardType: TextInputType.text,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Enter password';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: '***********',
              hintStyle: const TextStyle(color: Colors.grey),
              suffixIcon: IconButton(
                icon: Icon(
                  controller.obscureText.value
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: controller.toggleObscure,
              ),
            ),
          )),
          SizedBox(height: height / 30),
          Text(
            'Confirm Password',
            style: TextStyle(
              color: const Color.fromARGB(255, 137, 136, 136),
              fontSize: height / 50,
            ),
          ),
          SizedBox(height: height / 200),
          Obx(() => TextFormField(
            controller: controller.confirmPasswordCtrl,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            obscureText: controller.confirmObscureText.value,
            keyboardType: TextInputType.text,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Enter confirm password';
              }
              if (value != controller.passwordCtrl.text) {
                return 'Passwords do not match';
              }
              return null;
            },
            decoration: InputDecoration(
              hintText: '***********',
              hintStyle: const TextStyle(color: Colors.grey),
              suffixIcon: IconButton(
                icon: Icon(
                  controller.confirmObscureText.value
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: controller.toggleConfirmObscure,
              ),
            ),
          )),
          SizedBox(height: height / 48),
          Obx(() => GradientElevatedButton(
            text: controller.isLoading.value ? 'Resetting...' : 'Confirm',
            isRowButton: false,
            onPressed: controller.isLoading.value
                ? null
                : () => controller.resetPassword(),
          )),
          const SizedBox(height: 50),
        ],
      ),
    );
  }
}