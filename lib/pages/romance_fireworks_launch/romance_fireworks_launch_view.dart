import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/firework_canvas.dart';
import 'romance_fireworks_launch_logic.dart';
class RomanceFireworksLaunchView extends GetView<RomanceFireworksLaunchLogic> {
  const RomanceFireworksLaunchView({super.key});
  static const _rocketImages = [
    'assets/firework/firework_1.png',
    'assets/firework/firework_2.png',
    'assets/firework/firework_3.png',
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          Positioned.fill(child: _buildCanvas()),
          SafeArea(child: _buildTopControls()),
        ],
      ),
    );
  }
  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A0E27), Color(0xFF000000)],
          stops: [0.0, 0.7],
        ),
      ),
    );
  }
  Widget _buildCanvas() {
    return Obx(
      () => FireworkCanvas(
        showRocket: controller.showRocket.value,
        resetSignal: controller.resetSignal,
        rocketImagePaths: [_rocketImages[controller.selectedRocketType.value]],
        onExplosion: controller.onExplosion,
      ),
    );
  }
  Widget _buildTopControls() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildGlassButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Get.back(),
          ),
          Row(
            children: [
              Obx(
                () => _buildGlassButton(
                  icon: controller.isSoundOn.value
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  onTap: controller.onSoundTap,
                  isActive: controller.isSoundOn.value,
                ),
              ),
              SizedBox(width: 12.w),
              Obx(
                () => _buildGlassButton(
                  icon: controller.showRocket.value
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  onTap: controller.onEyeTap,
                  isActive: controller.showRocket.value,
                ),
              ),
              SizedBox(width: 12.w),
              _buildGlassButton(
                icon: Icons.music_note_rounded,
                onTap: _showMusicDialog,
              ),
              SizedBox(width: 12.w),
              _buildGlassButton(
                icon: Icons.rocket_launch_rounded,
                onTap: _showRocketDialog,
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildGlassButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: isActive ? 0.25 : 0.15),
                  Colors.white.withValues(alpha: isActive ? 0.15 : 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: isActive ? 0.3 : 0.15),
                width: 1,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: Colors.blue.withValues(alpha: 0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              color: Colors.white.withValues(alpha: isActive ? 1.0 : 0.8),
              size: 24.w,
            ),
          ),
        ),
      ),
    );
  }
  void _showMusicDialog() {
    Get.dialog(
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1a1a2e).withValues(alpha: 0.95),
                  const Color(0xFF0f0f1e).withValues(alpha: 0.95),
                ],
              ),
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Choose Background Music',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.white.withValues(alpha: 0.7),
                        size: 24.w,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                Obx(
                  () => Column(
                    children: List.generate(
                      3,
                      (i) => _buildMusicDialogOption(i),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
    );
  }
  Widget _buildMusicDialogOption(int index) {
    final isSelected = controller.selectedBgMusic.value == index;
    return GestureDetector(
      onTap: () {
        controller.onSelectBgMusic(index);
        Get.back();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.purple.withValues(alpha: 0.3),
                    Colors.purple.withValues(alpha: 0.1),
                  ],
                )
              : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? Colors.purple.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.purple.withValues(alpha: 0.3),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.purple.withValues(alpha: isSelected ? 0.4 : 0.2),
                    Colors.purple.withValues(alpha: isSelected ? 0.2 : 0.1),
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.purple.withValues(
                    alpha: isSelected ? 0.6 : 0.3,
                  ),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.music_note_rounded,
                color: Colors.white.withValues(alpha: isSelected ? 1.0 : 0.7),
                size: 24.w,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Music ${index + 1}',
                    style: TextStyle(
                      color: Colors.white.withValues(
                        alpha: isSelected ? 1.0 : 0.9,
                      ),
                      fontSize: 16.sp,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Background ambient sound',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: Colors.purple.withValues(alpha: 0.8),
                size: 24.w,
              ),
          ],
        ),
      ),
    );
  }
  void _showRocketDialog() {
    Get.dialog(
      BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1a1a2e).withValues(alpha: 0.95),
                  const Color(0xFF0f0f1e).withValues(alpha: 0.95),
                ],
              ),
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Choose Rocket Style',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Icon(
                        Icons.close_rounded,
                        color: Colors.white.withValues(alpha: 0.7),
                        size: 24.w,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),
                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      _rocketImages.length,
                      (i) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: _buildRocketDialogOption(i),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
    );
  }
  Widget _buildRocketDialogOption(int index) {
    final isSelected = controller.selectedRocketType.value == index;
    return GestureDetector(
      onTap: () {
        controller.onSelectRocketType(index);
        Get.back();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        height: 120.h,
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.blue.withValues(alpha: 0.3),
                    Colors.blue.withValues(alpha: 0.1),
                  ],
                )
              : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isSelected
                ? Colors.blue.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.1),
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.4),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 54.w,
              height: 54.w,
              padding: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: isSelected ? 0.1 : 0.05),
                shape: BoxShape.circle,
              ),
              child: Image.asset(_rocketImages[index], fit: BoxFit.contain),
            ),
            SizedBox(height: 8.h),
            Text(
              'Style ${index + 1}',
              style: TextStyle(
                color: Colors.white.withValues(alpha: isSelected ? 1.0 : 0.6),
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            if (isSelected) ...[
              SizedBox(height: 4.h),
              Icon(
                Icons.check_circle_rounded,
                color: Colors.blue.withValues(alpha: 0.8),
                size: 16.w,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
