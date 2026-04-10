import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/firework_canvas.dart';
import '../../main.dart';
import 'romance_fireworks_real_scene_logic.dart';
import 'romance_fireworks_real_scene_panels.dart';
class RomanceFireworksRealSceneView
    extends GetView<RomanceFireworksRealSceneLogic> {
  const RomanceFireworksRealSceneView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          RepaintBoundary(
            key: controller.captureKey,
            child: Stack(
              children: [
                Positioned.fill(child: _buildBackground(context)),
                Positioned.fill(child: _buildFireworkOverlay()),
              ],
            ),
          ),
          Obx(() {
            if (controller.hideUIForRecording.value) {
              return _buildRecordingStopButton();
            }
            return SafeArea(
              bottom: false,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                child: Column(
                  children: [_buildTopNav(), const Spacer(), _buildBottomPanel()],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
  Widget _buildBackground(BuildContext context) {
    return Obx(() {
      final imgPath = controller.backgroundImagePath.value;
      if (imgPath.isNotEmpty) {
        return Image.file(File(imgPath), fit: BoxFit.cover);
      }
      return Obx(() {
        if (controller.isCameraReady.value &&
            controller.cameraController != null) {
          final ctrl = controller.cameraController!;
          final size = ctrl.value.previewSize;
          if (size == null) {
            return Container(color: Colors.black);
          }
          return ColorFiltered(
            colorFilter: ColorFilter.matrix(controller.getFilterColorMatrix()),
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: size.height,
                height: size.width,
                child: CameraPreview(ctrl),
              ),
            ),
          );
        }
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF4A0A0A), Color(0xFF2A0505)],
            ),
          ),
        );
      });
    });
  }
  Widget _buildFireworkOverlay() {
    return Obx(
      () {
        return FireworkCanvas(
          showRocket: true,
          resetSignal: controller.resetSignal,
          fireworkColor: controller.fireworkColor.value,
          explosionStyle: controller.selectedStyleIndex.value,
          explosionCharacter: null,
          rocketImagePaths: [
            RomanceFireworksRealSceneLogic.rocketImages[controller
                .selectedRocketIndex
                .value],
          ],
          behavior: HitTestBehavior.translucent,
        );
      },
    );
  }
  Widget _buildTopNav() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildNavButton(Icons.arrow_back_ios_new, () => Get.back()),
          Row(
            children: [
              Obx(
                () => _buildNavButton(
                  controller.isFlashOn.value ? Icons.flash_on : Icons.flash_off,
                  controller.onFlashToggle,
                  isActive: controller.isFlashOn.value,
                ),
              ),
              SizedBox(width: 12.w),
              _buildNavButton(
                Icons.flip_camera_ios_outlined,
                controller.onCameraSwitch,
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildNavButton(
    IconData icon,
    VoidCallback onTap, {
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isActive
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFC107), Color(0xFFFF8F00)],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.2),
                    Colors.white.withValues(alpha: 0.1),
                  ],
                ),
          border: Border.all(
            color: isActive
                ? Colors.amber.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
            if (isActive)
              BoxShadow(
                color: Colors.amber.withValues(alpha: 0.3),
                blurRadius: 12,
                spreadRadius: 2,
              ),
          ],
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.9),
          size: 24.w,
        ),
      ),
    );
  }
  Widget _buildBottomPanel() {
    return Column(
      children: [
        _buildControlRow(),
        SizedBox(height: 8.h),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.42),
                Colors.black.withOpacity(0.52),
              ],
            ),
            borderRadius: BorderRadius.all(Radius.circular(20.w)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 10.h),
              _buildTabBar(),
              SizedBox(height: 4.h),
              SizedBox(height: 120.h, child: const RealScenePanels()),
              SizedBox(height: 6.h),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildControlRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Row(
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildRecordButton(),
                SizedBox(width: 12.w),
                _buildActionButton(Icons.camera_alt, controller.onPhotoTap),
                SizedBox(width: 12.w),
                _buildActionButton(Icons.image, controller.onBackgroundTap),
              ],
            ),
          ),
          _buildShuffleButton(),
        ],
      ),
    );
  }
  Widget _buildActionButton(IconData icon, VoidCallback onTap) {
    return _AnimatedButton(
      onTap: onTap,
      child: Container(
        width: 56.w,
        height: 56.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.6),
            width: 2,
          ),
          color: Colors.black.withValues(alpha: 0.2),
        ),
        child: Icon(icon, color: Colors.white, size: 26.w),
      ),
    );
  }
  Widget _buildShuffleButton() {
    return _AnimatedButton(
      onTap: controller.onRandomTap,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.42),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.shuffle, color: Colors.white, size: 20.w),
      ),
    );
  }
  Widget _buildRecordButton() {
    return Obx(() {
      final isRec = controller.isRecording.value;
      final duration = controller.recordingDuration.value;
      const maxDuration = 180;
      final progress = (duration / maxDuration).clamp(0.0, 1.0);
      return _AnimatedButton(
        onTap: controller.onRecordTap,
        child: SizedBox(
          width: 56.w,
          height: 56.w,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isRec)
                SizedBox(
                  width: 56.w,
                  height: 56.w,
                  child: CustomPaint(
                    painter: _CircularProgressPainter(progress),
                  ),
                ),
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.6),
                    width: isRec ? 0 : 2,
                  ),
                  color: Colors.black.withValues(alpha: 0.15),
                ),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: isRec ? 22.w : 28.w,
                    height: isRec ? 22.w : 28.w,
                    decoration: BoxDecoration(
                      color: isRec
                          ? const Color(0xFFD32F2F)
                          : const Color(0xFFE53935),
                      borderRadius: BorderRadius.circular(isRec ? 5.w : 17.w),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE53935).withValues(alpha: 0.9),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12.w),
      ),
      child: Obx(
        () => Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: RealSceneTab.values.map((tab) {
            final isSelected = controller.selectedTab.value == tab;
            return GestureDetector(
              onTap: () => controller.onTabTap(tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.w),
                  gradient: isSelected
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.25),
                            Colors.white.withValues(alpha: 0.15),
                          ],
                        )
                      : null,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.2),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: _buildTabIcon(tab, isSelected),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
  Widget _buildTabIcon(RealSceneTab tab, bool isSelected) {
    final iconColor = isSelected
        ? Colors.white
        : Colors.white.withValues(alpha: 0.6);
    switch (tab) {
      case RealSceneTab.color:
        return SizedBox(
          width: 26.w,
          height: 26.w,
          child: CustomPaint(painter: _ColorWheelPainter(isSelected)),
        );
      case RealSceneTab.sparkler:
        return Icon(
          Icons.rocket_launch,
          color: isSelected ? accentGold : iconColor,
          size: 26.w,
        );
      case RealSceneTab.firework:
        return Icon(
          Icons.stars,
          color: isSelected ? primaryColor : iconColor,
          size: 26.w,
        );
      case RealSceneTab.filter:
        return Icon(
          Icons.filter,
          color: isSelected ? accentGold : iconColor,
          size: 26.w,
        );
    }
  }
  Widget _buildRecordingStopButton() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Obx(() {
                  final duration = controller.recordingDuration.value;
                  final minutes = duration ~/ 60;
                  final seconds = duration % 60;
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20.w),
                      border: Border.all(
                        color: const Color(0xFFE53935).withValues(alpha: 0.8),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE53935),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                GestureDetector(
                  onTap: controller.onRecordTap,
                  child: Container(
                    width: 56.w,
                    height: 56.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.6),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.8),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 22.w,
                        height: 22.w,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE53935),
                          borderRadius: BorderRadius.circular(5.w),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
class _ColorWheelPainter extends CustomPainter {
  final bool isSelected;
  const _ColorWheelPainter(this.isSelected);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const sweepColors = [
      Colors.red,
      Colors.orange,
      Colors.yellow,
      Colors.green,
      Colors.cyan,
      Colors.blue,
      Colors.purple,
      Colors.red,
    ];
    const segments = 7;
    const sweep = 3.14159 * 2 / segments;
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < segments; i++) {
      paint.color = sweepColors[i].withValues(alpha: isSelected ? 1.0 : 0.5);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep - 3.14159 / 2,
        sweep,
        true,
        paint,
      );
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
class _AnimatedButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _AnimatedButton({required this.child, required this.onTap});
  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}
class _AnimatedButtonState extends State<_AnimatedButton> {
  bool _isPressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
class _CircularProgressPainter extends CustomPainter {
  final double progress;
  const _CircularProgressPainter(this.progress);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = 4.0;
    final backgroundPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final progressPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE53935), Color(0xFFFF6B6B)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius - strokeWidth / 2, backgroundPaint);
    const startAngle = -3.14159 / 2;
    final sweepAngle = 2 * 3.14159 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }
  @override
  bool shouldRepaint(_CircularProgressPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
