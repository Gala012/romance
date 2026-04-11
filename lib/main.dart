import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:romance_fireworks/pages/romance_fireworks_launch/romance_fireworks_launch_init.dart';
import 'package:romance_fireworks/pages/romance_fireworks_sort/romance_fireworks_sort_binding.dart';
import 'package:romance_fireworks/pages/romance_fireworks_sort/romance_fireworks_sort_view.dart';
import 'db_romance_fireworks/data.dart';
import '../pages/romance_fireworks_home/romance_fireworks_home_binding.dart';
import '../pages/romance_fireworks_home/romance_fireworks_home_view.dart';
import '../pages/romance_fireworks_real_scene/romance_fireworks_real_scene_binding.dart';
import '../pages/romance_fireworks_real_scene/romance_fireworks_real_scene_view.dart';
import '../pages/romance_fireworks_launch/romance_fireworks_launch_binding.dart';
import '../pages/romance_fireworks_launch/romance_fireworks_launch_view.dart';
const Color primaryColor = Color(0xFFFF4D94);
const Color bgColor = Color(0xFF0A0F2E);
const Color accentGold = Color(0xFFFFD700);
const Color accentPurple = Color(0xFFC026D3);
const Color accentCyan = Color(0xFF00F0FF);
const Color softPink = Color(0xFFFFF0F8);
const Color panelBg = Color(0xFF1A1F3E);
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Get.putAsync(() => RomanceFireworksDB().init());
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          getPages: Fireworks,
          initialRoute: '/',
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: bgColor,
            colorScheme: ColorScheme.dark(
              primary: primaryColor,
              surface: bgColor,
            ),
            appBarTheme: AppBarTheme(
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              backgroundColor: Colors.transparent,
              titleTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18.sp,
                color: softPink,
                letterSpacing: 2,
              ),
              iconTheme: const IconThemeData(size: 24, color: softPink),
            ),
          ),
        );
      },
    );
  }
}
List<GetPage<dynamic>> Fireworks = [
  GetPage(
    name: '/',
    page: () => const RomanceFireworksSortView(),
    binding: RomanceFireworksSortBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/home',
    page: () => const RomanceFireworksHomeView(),
    binding: RomanceFireworksHomeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/real-scene',
    page: () => const RomanceFireworksRealSceneView(),
    binding: RomanceFireworksRealSceneBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/launch',
    page: () => const RomanceFireworksLaunchView(),
    binding: RomanceFireworksLaunchBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/launch-init',
    page: () => const RomanceFireworksLaunchInit(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];