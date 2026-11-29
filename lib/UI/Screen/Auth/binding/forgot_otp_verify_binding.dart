import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/forgot_otp_verify_controller.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/signup_controller.dart';

class ForgotOtpVerifyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OTPForgotVerifyController>(() => OTPForgotVerifyController());
    Get.lazyPut(() => SignUpController());
  }
}
