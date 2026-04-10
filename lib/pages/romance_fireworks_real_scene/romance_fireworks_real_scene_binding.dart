import 'package:get/get.dart';
import 'romance_fireworks_real_scene_logic.dart';
class RomanceFireworksRealSceneBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RomanceFireworksRealSceneLogic>(
        () => RomanceFireworksRealSceneLogic());
  }
}
