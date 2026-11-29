import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/otp_verify_controller.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/signup_controller.dart';

class OtpVerifyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OtpVerifyController>(() => OtpVerifyController(), fenix: true);
    Get.lazyPut(() => SignUpController());
  }
}
