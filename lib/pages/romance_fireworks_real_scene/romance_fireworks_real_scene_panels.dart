import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'romance_fireworks_real_scene_logic.dart';

class RealScenePanels extends GetView<RomanceFireworksRealSceneLogic> {
  const RealScenePanels({super.key});
  @override
  Widget build(BuildContext context) {
    return Obx(() => _buildContent(controller.selectedTab.value));
  }

  Widget _buildContent(RealSceneTab tab) {
    switch (tab) {
      case RealSceneTab.color:
        return _buildColorPanel();
      case RealSceneTab.sparkler:
        return _buildRocketPanel();
      case RealSceneTab.firework:
        return _buildIconGrid(
          _fireworkIcons,
          controller.selectedStyleIndex,
          controller.onStyleTap,
        );
      case RealSceneTab.filter:
        return _buildFilterPanel();
    }
  }

  static const _fireworkIcons = [
    Icons.shuffle,
    Icons.brightness_high,
    Icons.flare,
    Icons.star,
    Icons.auto_awesome,
    Icons.wb_sunny,
    Icons.blur_on,
    Icons.scatter_plot,
    Icons.grain,
    Icons.hub,
    Icons.brightness_7,
    Icons.radio_button_unchecked,
    Icons.favorite,
    Icons.diamond,
    Icons.hexagon,
    Icons.change_history,
    Icons.square,
    Icons.pentagon,
  ];
  Widget _buildIconGrid(
    List<IconData> icons,
    RxInt selected,
    void Function(int) onTap,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      child: GridView.builder(
        physics: const BouncingScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 8.h,
          childAspectRatio: 1,
        ),
        itemCount: icons.length,
        itemBuilder: (_, i) => Obx(() {
          final isSelected = selected.value == i;
          return GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.w),
                gradient: isSelected
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          primaryColor.withValues(alpha: 0.5),
                          primaryColor.withValues(alpha: 0.3),
                        ],
                      )
                    : null,
                color: isSelected ? null : Colors.white.withValues(alpha: 0.08),
                border: Border.all(
                  color: isSelected
                      ? primaryColor.withValues(alpha: 0.8)
                      : Colors.white.withValues(alpha: 0.15),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                icons[i],
                color: isSelected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.7),
                size: 24.w,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildColorPanel() {
    final colors = [
      const (
        -1,
        null,
        SweepGradient(
          colors: [
            Colors.red,
            Colors.orange,
            Colors.yellow,
            Colors.green,
            Colors.cyan,
            Colors.blue,
            Colors.purple,
            Colors.red,
          ],
        ),
      ),
      ...List.generate(
        RomanceFireworksRealSceneLogic.colorPalette.length,
        (i) => (i, RomanceFireworksRealSceneLogic.colorPalette[i], null),
      ),
    ];
    final halfCount = (colors.length / 2).ceil();
    final row1 = colors.sublist(0, halfCount);
    final row2 = colors.sublist(halfCount);
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        height: 100.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: Column(
            children: [
              SizedBox(
                height: 36.w,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: row1.length,
                  itemBuilder: (_, i) => Padding(
                    padding: EdgeInsets.only(right: 10.w),
                    child: _buildColorCircle(
                      row1[i].$1,
                      color: row1[i].$2,
                      gradient: row1[i].$3,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              SizedBox(
                height: 36.w,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: row2.length,
                  itemBuilder: (_, i) => Padding(
                    padding: EdgeInsets.only(right: 10.w),
                    child: _buildColorCircle(
                      row2[i].$1,
                      color: row2[i].$2,
                      gradient: row2[i].$3,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorCircle(int index, {Color? color, Gradient? gradient}) {
    return Obx(() {
      final isSelected = controller.selectedColorIndex.value == index;
      return GestureDetector(
        onTap: () => controller.onColorTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            gradient: gradient,
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.3),
              width: isSelected ? 2.5 : 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.4),
                      blurRadius: 8,
                      spreadRadius: 1.5,
                    ),
                  ]
                : null,
          ),
        ),
      );
    });
  }

  Widget _buildRocketPanel() {
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        height: 90.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          itemCount: RomanceFireworksRealSceneLogic.rocketImages.length,
          itemBuilder: (_, i) => Obx(() {
            final isSelected = controller.selectedRocketIndex.value == i;
            return GestureDetector(
              onTap: () => controller.onRocketTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 65.w,
                margin: EdgeInsets.only(right: 8.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.w),
                  border: Border.all(
                    color: isSelected
                        ? accentGold.withValues(alpha: 0.9)
                        : Colors.white.withValues(alpha: 0.2),
                    width: isSelected ? 2 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: accentGold.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6.w),
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.3),
                    child: Image.asset(
                      RomanceFireworksRealSceneLogic.rocketImages[i],
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildFilterPanel() {
    return Align(
      alignment: Alignment.center,
      child: SizedBox(
        height: 90.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          itemCount: RomanceFireworksRealSceneLogic.filters.length,
          itemBuilder: (_, i) => Obx(() {
            final isSelected = controller.selectedFilterIndex.value == i;
            return GestureDetector(
              onTap: () => controller.onFilterTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 65.w,
                margin: EdgeInsets.only(right: 8.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.w),
                  border: Border.all(
                    color: isSelected
                        ? primaryColor.withValues(alpha: 0.9)
                        : Colors.white.withValues(alpha: 0.2),
                    width: isSelected ? 2 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: primaryColor.withValues(alpha: 0.4),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6.w),
                  child: Stack(
                    children: [
                      ColorFiltered(
                        colorFilter: ColorFilter.matrix(
                          controller.getFilterColorMatrixByIndex(i),
                        ),
                        child: Image.asset(
                          'assets/filter.jpg',
                          fit: BoxFit.cover,
                          width: 65.w,
                          height: 90.h,
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.6),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 5.h,
                        left: 0,
                        right: 0,
                        child: Text(
                          RomanceFireworksRealSceneLogic.filters[i],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.sp,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w600,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.8),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
