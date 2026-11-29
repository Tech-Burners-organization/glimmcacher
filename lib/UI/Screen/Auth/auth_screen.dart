import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/auth_controller.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/login_controller.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/signup_controller.dart';
import 'package:glimmcatcher/UI/Widgets/auth_screen_background.dart';
import 'package:glimmcatcher/UI/Screen/Auth/tab_bar_login.dart';
import 'package:glimmcatcher/UI/Screen/Auth/tab_bar_signup.dart';

class AuthScreen extends GetView<AuthController> {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.put(AuthController());
    final LoginController loginController = Get.put(LoginController());
    final SignUpController signUpController = Get.put(SignUpController());
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        body: Obx(
              () => AuthScreenBackground(
            header: controller.isLoginTab.value ? 'Get Started now' : 'Sign up',
            title: controller.isLoginTab.value
                ? 'Create an account or log in to explore about our app'
                : 'Already have an account?',
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: height / 80),
                  _loginSignupSection(height, width, controller),
                  controller.isLoginTab.value
                      ? TabBarWithLogin(
                      checkBox: controller.checkBox.value, width: width)
                      : const SignUpTabBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginSignupSection(
      double height, double width, AuthController controller) {
    return Padding(
      padding: EdgeInsets.all(height / 50),
      child: Container(
        height: height / 18,
        width: width,
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 230, 232, 237),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _tabItem(
              label: 'Log In',
              selected: controller.isLoginTab.value,
              onTap: () {
                controller.toggleTab(true);
                // Clear signup form when switching to login
                _clearSignupForm();
              },
              height: height,
              width: width,
            ),
            _tabItem(
              label: 'Sign up',
              selected: !controller.isLoginTab.value,
              onTap: () {
                controller.toggleTab(false);
                // Clear login form when switching to signup
                _clearLoginForm();
              },
              height: height,
              width: width,
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabItem({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required double height,
    required double width,
  }) {
    return Padding(
      padding: EdgeInsets.all(height / 300),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: height / 16,
          width: width / 2.3,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: height / 46,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper method to clear signup form
  void _clearSignupForm() {
    try {
      if (Get.isRegistered<SignUpController>()) {
        final signUpController = Get.find<SignUpController>();
        signUpController.clearAllFields();
      }
    } catch (e) {
      print('Error clearing signup form: $e');
    }
  }

  // Helper method to clear login form
  void _clearLoginForm() {
    try {
      if (Get.isRegistered<LoginController>()) {
        final loginController = Get.find<LoginController>();
        loginController.clearAllFields();
      }
    } catch (e) {
      print('Error clearing login form: $e');
    }
  }
}