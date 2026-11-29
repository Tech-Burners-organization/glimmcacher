import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Home/controller/profile_update_controller.dart';


class ProfileUpdateBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileUpdateController>(() => ProfileUpdateController(), fenix: true,);
  }
}