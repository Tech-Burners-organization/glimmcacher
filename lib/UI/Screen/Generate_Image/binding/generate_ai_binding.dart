import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/generate_ai_controller.dart';

class GenerateAiBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GenerateAiController>(() => GenerateAiController());
  }
}
