import 'package:get/get.dart';

import 'romance_fireworks_sort_logic.dart';

class RomanceFireworksSortBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      RomanceFireworksSortLogic(),
      permanent: true,
    );
  }
}
