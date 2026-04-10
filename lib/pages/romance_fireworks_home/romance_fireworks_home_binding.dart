import 'package:get/get.dart';
import 'romance_fireworks_home_logic.dart';
class RomanceFireworksHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RomanceFireworksHomeLogic>(() => RomanceFireworksHomeLogic());
  }
}
