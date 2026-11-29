import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/auth_controller.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/login_controller.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/signup_controller.dart';


class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<LoginController>(() => LoginController(), fenix: true);
    Get.lazyPut<SignUpController>(() => SignUpController(), fenix: true);
  }
}
