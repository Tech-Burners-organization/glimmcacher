import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Generate_Image/controller/voice_controller.dart';

class VoiceBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VoiceController>(() => VoiceController());
  }
}
