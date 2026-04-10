import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/firework_auto_display.dart';
import '../../main.dart';
import 'romance_fireworks_home_logic.dart';
class RomanceFireworksHomeView extends GetView<RomanceFireworksHomeLogic> {
  const RomanceFireworksHomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(child: _buildFireworkDisplay()),
                _buildButtons(),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildIconButton(Icons.menu_rounded, controller.onMenuTap),
          Text(
            'Romance Fireworks',
            style: TextStyle(
              color: softPink,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
              shadows: [
                Shadow(
                  color: primaryColor.withValues(alpha: 0.5),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          _buildIconButton(Icons.info_outline_rounded, controller.onInfoTap),
        ],
      ),
    );
  }
  Widget _buildIconButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.1),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: IconButton(
        icon: Icon(icon, color: softPink, size: 22.sp),
        onPressed: onTap,
      ),
    );
  }
  Widget _buildBackground() {
    return Positioned.fill(
      child: Stack(
        children: [
          Image.asset(
            'assets/bg.jpg',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Container(color: bgColor.withValues(alpha: 0.7)),
        ],
      ),
    );
  }
  Widget _buildFireworkDisplay() {
    return const FireworkAutoDisplay();
  }
  Widget _buildButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          _buildButton(
            'Real-scene Fireworks',
            controller.onRealSceneTap,
            icon: Icons.camera_alt_outlined,
          ),
          SizedBox(height: 16.h),
          _buildButton(
            'Launch Fireworks',
            controller.onLaunchTap,
            icon: Icons.rocket_launch_rounded,
            isPrimary: true,
          ),
        ],
      ),
    );
  }
  Widget _buildButton(
    String label,
    VoidCallback onTap, {
    IconData? icon,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.w),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: double.infinity,
            height: 56.h,
            decoration: BoxDecoration(
              color: isPrimary
                  ? primaryColor.withValues(alpha: 0.8)
                  : Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16.w),
              border: Border.all(
                color: isPrimary
                    ? primaryColor
                    : Colors.white.withValues(alpha: 0.2),
                width: 1,
              ),
              boxShadow: isPrimary
                  ? [
                      BoxShadow(
                        color: primaryColor.withValues(alpha: 0.3),
                        blurRadius: 15,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    color: isPrimary ? Colors.white : softPink,
                    size: 22.sp,
                  ),
                  SizedBox(width: 10.w),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: isPrimary ? Colors.white : softPink,
                    fontSize: 16.sp,
                    fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
