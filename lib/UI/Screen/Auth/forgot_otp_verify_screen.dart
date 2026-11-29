import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/forgot_otp_verify_controller.dart';
import 'package:glimmcatcher/UI/Widgets/auth_screen_background.dart';
import 'package:glimmcatcher/UI/Widgets/gradiant_linear_button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class OTPForgotVerifyScreen extends GetView<OTPForgotVerifyController> {
  const OTPForgotVerifyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        body: AuthScreenBackground(
          header: 'OTP Verify',
          title: 'Code has been sent to email',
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
                        _buildOTPField(height, width, controller),
                        SizedBox(height: height / 48),
                        Obx(() => GradientElevatedButton(
                          onPressed: controller.isLoading.value
                              ? () {}
                              : () {
                            controller.verifyOTP();
                          },
                          text: controller.isLoading.value ? 'Verifying...' : 'Confirm',
                          isRowButton: false,
                          enabled: !controller.isLoading.value,
                        )),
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

  Widget _buildOTPField(double height, double width, OTPForgotVerifyController controller) {
    return PinCodeTextField(
      controller: controller.otpCtrl,
      length: 4,
      animationType: AnimationType.fade,
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty || value.length < 4) {
          return 'Enter valid OTP';
        }
        return null;
      },
      pinTheme: PinTheme(
        borderWidth: 0.1,
        shape: PinCodeFieldShape.box,
        borderRadius: BorderRadius.circular(8),
        inactiveColor: const Color(0xFFE4E4E4),
        fieldHeight: height * 0.07,
        fieldWidth: width * 0.19,
        activeFillColor: Colors.white,
        inactiveFillColor: Colors.white,
        selectedFillColor: Colors.white,
      ),
      animationDuration: const Duration(milliseconds: 300),
      backgroundColor: Colors.transparent,
      enableActiveFill: true,
      appContext: Get.context!,
      onChanged: (value) {
        // Auto verify when 4 digits are entered
        if (value.length == 4) {
          controller.verifyOTP();
        }
      },
    );
  }
}