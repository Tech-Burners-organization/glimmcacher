import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/text_screen_controller.dart';

class TextScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TextScreenController>(() => TextScreenController());
  }
}
