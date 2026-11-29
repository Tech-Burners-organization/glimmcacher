import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/login_controller.dart';
import 'package:glimmcatcher/UI/Screen/Home/main_bottom_navbar_screen.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:glimmcatcher/UI/Widgets/gradiant_linear_button.dart';
import 'package:glimmcatcher/core/routes.dart';

class TabBarWithLogin extends GetView<LoginController> {
  const TabBarWithLogin({
    super.key,
    required this.checkBox,
    required this.width,
  });

  final bool checkBox;
  final double width;

  @override
  Widget build(BuildContext context) {
    final LoginController controller = Get.find<LoginController>();

    double height = MediaQuery.of(context).size.height;

    return Padding(
      padding: EdgeInsets.all(height / 58),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _loginForm(context, height, width, controller),
          SizedBox(height: height / 68),
          _liner(height, width),
          SizedBox(height: height / 68),
          _footerSection(height, width, controller),
        ],
      ),
    );
  }

  Widget _liner(double height, double width) {
    return Padding(
      padding: EdgeInsets.all(height / 300),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(width: width / 2.5, height: 1.5, color: Colors.grey),
          Text('Or', style: TextStyle(fontSize: height / 46, color: Colors.grey)),
          Container(width: width / 2.5, height: 1.5, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _loginForm(BuildContext context, double height, double width, LoginController controller) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Email', style: TextStyle(color: Colors.grey, fontSize: height / 50)),
          SizedBox(height: height / 200),
          TextFormField(
            controller: controller.emailController,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) return 'Enter email';
              if (!EmailValidator.validate(value)) return 'Enter a valid email address';
              return null;
            },
            decoration: const InputDecoration(
                hintText: 'example@gmail.com',
                hintStyle: TextStyle(color: Colors.grey)
            ),
          ),
          SizedBox(height: height / 200),
          Text('Password', style: TextStyle(color: Colors.grey, fontSize: height / 50)),
          SizedBox(height: height / 200),
          Obx(() => TextFormField(
            controller: controller.passwordController,
            validator: (value) => (value == null || value.isEmpty) ? 'Enter password' : null,
            obscureText: controller.obscureText.value,
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: Icon(
                  controller.obscureText.value ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: controller.togglePasswordVisibility,
              ),
              hintText: '***********',
              hintStyle: const TextStyle(color: Colors.grey),
            ),
          )),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Obx(() => Row(
                children: [
                  Checkbox(
                    value: controller.isChecked.value,
                    onChanged: controller.toggleCheckbox,
                  ),
                  const Text('Remember me'),
                ],
              )),
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.VERIFY),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          SizedBox(height: height / 48),
          Obx(() => GradientElevatedButton(
            onPressed: () async {
              if (controller.isLoading.value) {
                return;
              }
              final success = await controller.login();
              if (success) {
                Get.to(() => const MainButtonNavbarScreen());
              }
            },
            text: controller.isLoading.value ? 'Logging in...' : 'Log in',
            isRowButton: false,
          )),
        ],
      ),
    );
  }

  Widget _footerSection(double height, double width, LoginController controller) {
    return Column(
      children: [
        // Google Sign-In Button
        Obx(() => GestureDetector(
          onTap: controller.isGoogleLoading.value ? null : () async {
            final success = await controller.signInWithGoogle();
            if (success) {
              Get.to(() => const MainButtonNavbarScreen());
            }
          },
          child: Container(
            height: height / 17,
            width: width,
            decoration: BoxDecoration(
              border: Border.all(
                  width: 1,
                  color: controller.isGoogleLoading.value ? Colors.grey.shade400 : Colors.grey
              ),
              borderRadius: BorderRadius.circular(10),
              color: controller.isGoogleLoading.value ? Colors.grey.shade100 : Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (controller.isGoogleLoading.value) ...[
                  SizedBox(
                    width: height / 72,
                    height: height / 72,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade600),
                    ),
                  ),
                ] else ...[
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: height / 72,
                    child: Image.asset(AssetPath.googleLogoUp, fit: BoxFit.fill),
                  ),
                ],
                SizedBox(width: width / 80),
                Text(
                  controller.isGoogleLoading.value ? 'Signing in...' : 'Continue with Google',
                  style: TextStyle(
                    fontSize: height / 50,
                    fontWeight: FontWeight.w600,
                    color: controller.isGoogleLoading.value ? Colors.grey.shade600 : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        )),
        SizedBox(height: height / 48),
        // Facebook Sign-In Button with loading state
        Obx(() => GestureDetector(
          onTap: controller.isFacebookLoading.value ? null : () async {
            final success = await controller.signInWithFacebook();
            if (success) {
              Get.to(() => const MainButtonNavbarScreen());
            }
          },
          child: Container(
            height: height / 17,
            width: width,
            decoration: BoxDecoration(
              border: Border.all(
                  width: 1,
                  color: controller.isFacebookLoading.value ? Colors.grey.shade400 : Colors.grey
              ),
              borderRadius: BorderRadius.circular(10),
              color: controller.isFacebookLoading.value ? Colors.grey.shade100 : Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (controller.isFacebookLoading.value) ...[
                  SizedBox(
                    width: height / 72,
                    height: height / 72,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade600),
                    ),
                  ),
                ] else ...[
                  CircleAvatar(
                    radius: height / 72,
                    child: Image.asset(AssetPath.fbLogo, fit: BoxFit.fill),
                  ),
                ],
                SizedBox(width: width / 80),
                Text(
                  controller.isFacebookLoading.value ? 'Signing in...' : 'Continue with Facebook',
                  style: TextStyle(
                    fontSize: height / 50,
                    fontWeight: FontWeight.w600,
                    color: controller.isFacebookLoading.value ? Colors.grey.shade600 : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        )),
      ],
    );
  }
}