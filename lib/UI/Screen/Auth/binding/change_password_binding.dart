import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/change_password_controller.dart';


class ChangePasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChangePasswordController>(() => ChangePasswordController(), fenix: true,);
  }
}