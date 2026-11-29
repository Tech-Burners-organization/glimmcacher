import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/verify_controller.dart';
import 'package:glimmcatcher/UI/Widgets/auth_screen_background.dart';
import 'package:glimmcatcher/UI/Widgets/gradiant_linear_button.dart';


class VerifyScreen extends GetView<VerifyController> {
  const VerifyScreen({super.key});

  @override
  Widget build(BuildContext context) {

    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        body: AuthScreenBackground(
          header: 'Verify',
          title: 'Verify with your email account',
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: height / 80),
                Padding(
                  padding: EdgeInsets.all(height / 58),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Email',
                          style: TextStyle(
                            color: const Color.fromARGB(255, 137, 136, 136),
                            fontSize: height / 50,
                          ),
                        ),
                        SizedBox(height: height / 200),
                        TextFormField(
                          controller: controller.emailController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter email';
                            }
                            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!emailRegex.hasMatch(value)) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            suffixIcon: const Icon(Icons.email, color: Colors.grey),
                            hintText: 'example@gmail.com',
                            hintStyle: const TextStyle(color: Colors.grey),
                          ),
                        ),
                        SizedBox(height: height / 48),
                        GradientElevatedButton(
                          onPressed: () {
                            if (controller.validateForm()) {
                              controller.sendForgotPasswordRequest(context);
                            }
                          },
                          text: 'Verify',
                          isRowButton: false,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
