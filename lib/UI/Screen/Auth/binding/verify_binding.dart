import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/signup_controller.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/verify_controller.dart';

class VerifyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VerifyController>(() => VerifyController());
    Get.lazyPut(() => SignUpController());
  }
}