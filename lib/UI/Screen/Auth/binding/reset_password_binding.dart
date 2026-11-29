import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/reset_password_controller.dart';


class ResetPasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ResetPasswordController>(() => ResetPasswordController());
  }
}
