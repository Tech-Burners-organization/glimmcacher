import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/change_password_controller.dart';
import 'package:glimmcatcher/UI/Widgets/auth_screen_background.dart';
import 'package:glimmcatcher/UI/Widgets/gradiant_linear_button.dart';



class ChangePasswordScreen extends GetView<ChangePasswordController> {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ChangePasswordController());

    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        body: AuthScreenBackground(
          header: 'Change password',
          title: 'Change your password',
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: height / 80,
                ),
                Padding(
                  padding: EdgeInsets.all(height / 58),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _changePasswordFormBuild(controller, height, width),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _changePasswordFormBuild(ChangePasswordController controller, double height, double width) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Old Password Field
          Text(
            'Old Password',
            style: TextStyle(
                color: const Color.fromARGB(255, 137, 136, 136),
                fontSize: height / 50),
          ),
          SizedBox(
            height: height / 200,
          ),
          Obx(() => TextFormField(
            controller: controller.oldPasswordController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: TextInputType.text,
            validator: controller.validateOldPassword,
            obscureText: controller.oldPasswordObscure.value,
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: Icon(
                  controller.oldPasswordObscure.value
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: controller.toggleOldPasswordVisibility,
              ),
              hintText: '***********',
              hintStyle: TextStyle(color: Colors.grey),
            ),
          )),
          SizedBox(
            height: height / 48,
          ),

          // New Password Field
          Text(
            'New Password',
            style: TextStyle(
                color: const Color.fromARGB(255, 137, 136, 136),
                fontSize: height / 50),
          ),
          SizedBox(
            height: height / 200,
          ),
          Obx(() => TextFormField(
            controller: controller.newPasswordController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: TextInputType.text,
            validator: controller.validateNewPassword,
            obscureText: controller.newPasswordObscure.value,
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: Icon(
                  controller.newPasswordObscure.value
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: controller.toggleNewPasswordVisibility,
              ),
              hintText: '***********',
              hintStyle: TextStyle(color: Colors.grey),
            ),
          )),
          SizedBox(
            height: height / 48,
          ),

          // Confirm Password Field
          Text(
            'Confirm Password',
            style: TextStyle(
                color: const Color.fromARGB(255, 137, 136, 136),
                fontSize: height / 50),
          ),
          SizedBox(
            height: height / 200,
          ),
          Obx(() => TextFormField(
            controller: controller.confirmPasswordController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: TextInputType.text,
            validator: controller.validateConfirmPassword,
            obscureText: controller.confirmPasswordObscure.value,
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: Icon(
                  controller.confirmPasswordObscure.value
                      ? Icons.visibility_off
                      : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: controller.toggleConfirmPasswordVisibility,
              ),
              hintText: '***********',
              hintStyle: TextStyle(color: Colors.grey),
            ),
          )),
          SizedBox(
            height: height / 48,
          ),

          // Submit Button with Loading State
          Obx(() => GradientElevatedButton(
            onPressed: controller.isLoading.value
                ? null
                : () async {
              await controller.changePassword();
              // Note: Navigation is handled in the controller
              // Remove the OnboardingView navigation since it's handled by the API response
            },
            text: controller.isLoading.value ? 'Changing...' : 'Confirm',
            isRowButton: false,
          )),
        ],
      ),
    );
  }
}