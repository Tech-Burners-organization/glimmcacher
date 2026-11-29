import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Subscription/controller/subscription_controller.dart';

class SubscriptionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SubscriptionController>(() => SubscriptionController(),);
  }
}