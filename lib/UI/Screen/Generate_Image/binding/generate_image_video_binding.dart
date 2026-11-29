import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/generate_image_video_controller.dart';

class GenerateImageVideoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GenerateImageVideoController>(() => GenerateImageVideoController());
  }
}
