import 'package:get/get.dart';
import 'romance_fireworks_launch_logic.dart';
class RomanceFireworksLaunchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RomanceFireworksLaunchLogic>(
        () => RomanceFireworksLaunchLogic());
  }
}
