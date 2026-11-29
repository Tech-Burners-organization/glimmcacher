import 'package:get/get.dart';

class AuthController extends GetxController {
  var isLoginTab = true.obs;
  var checkBox = false.obs;

  @override
  void onInit() {
    super.onInit();

    // Check if we should show login tab based on arguments
    final args = Get.arguments;
    if (args is Map && args['showLogin'] == true) {
      isLoginTab.value = true;
    }
  }

  void toggleTab(bool isLogin) {
    isLoginTab.value = isLogin;
  }

  void setLoginTab() {
    isLoginTab.value = true;
  }

  void setSignupTab() {
    isLoginTab.value = false;
  }

  void toggleCheckBox(bool value) {
    checkBox.value = value;
  }
}