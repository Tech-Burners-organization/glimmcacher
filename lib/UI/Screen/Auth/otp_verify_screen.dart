import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/otp_verify_controller.dart';
import 'package:glimmcatcher/UI/Widgets/auth_screen_background.dart';
import 'package:glimmcatcher/UI/Widgets/gradiant_linear_button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class OTPVerifyScreen extends StatelessWidget {
  const OTPVerifyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Simply get or create the controller without deleting existing one
    final controller = Get.put(OtpVerifyController(), permanent: false);

    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        body: GetBuilder<OtpVerifyController>(
          builder: (controller) {
            return AuthScreenBackground(
              header: 'OTP Verify',
              title: 'Code has been send to ${controller.email}',
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: height / 80),
                    Padding(
                      padding: EdgeInsets.all(height / 58),
                      child: Form(
                        key: controller.formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // OTP Input Field
                            _buildOTPField(height, width, controller),

                            SizedBox(height: height / 60),

                            // Error message display
                            Obx(() => controller.errorMessage.value.isNotEmpty
                                ? Container(
                              margin: EdgeInsets.only(bottom: height / 60),
                              padding: EdgeInsets.symmetric(
                                horizontal: width / 25,
                                vertical: height / 120,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.red.shade200,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: Colors.red.shade600,
                                    size: height / 50,
                                  ),
                                  SizedBox(width: width / 40),
                                  Expanded(
                                    child: Text(
                                      controller.errorMessage.value,
                                      style: TextStyle(
                                        color: Colors.red.shade700,
                                        fontSize: height / 65,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                                : const SizedBox()),

                            SizedBox(height: height / 48),

                            Obx(() => GradientElevatedButton(
                              onPressed: controller.isLoading.value || controller.otpTextController.text.length < 4
                                  ? null
                                  : () {
                                controller.verifyOTP();
                              },
                              text: controller.isLoading.value ? 'Verifying...' : 'Verify OTP',
                              isRowButton: false,
                              enabled: !controller.isLoading.value && controller.otpTextController.text.length == 4,
                            )),

                            SizedBox(height: height / 40),

                            // Resend OTP Section
                            Obx(() => _buildResendSection(height, width, controller)),

                            SizedBox(height: height / 60),

                            // Back to login option
                            TextButton.icon(
                              onPressed: controller.isLoading.value
                                  ? null
                                  : () {
                                Get.back();
                              },
                              icon: Icon(
                                Icons.arrow_back_ios,
                                size: height / 60,
                                color: Colors.grey.shade600,
                              ),
                              label: Text(
                                'Back to Login',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: height / 65,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOTPField(double height, double width, OtpVerifyController controller) {
    return PinCodeTextField(
      controller: controller.otpTextController,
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

  Widget _buildResendSection(double height, double width, OtpVerifyController controller) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: width / 25,
        vertical: height / 80,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            'Didn\'t receive the code?',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: height / 65,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: height / 120),

          // Resend timer or button
          controller.canResend.value
              ? TextButton.icon(
            onPressed: controller.isLoading.value
                ? null
                : () {
              controller.resendOTP();
            },
            icon: Icon(
              Icons.refresh,
              size: height / 55,
              color: Colors.blue.shade600,
            ),
            label: Text(
              'Resend OTP',
              style: TextStyle(
                color: Colors.blue.shade600,
                fontSize: height / 60,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.timer_outlined,
                size: height / 60,
                color: Colors.grey.shade500,
              ),
              SizedBox(width: width / 80),
              Text(
                'Resend in ${controller.resendTimer.value}s',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: height / 65,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}