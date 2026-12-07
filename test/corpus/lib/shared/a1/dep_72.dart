import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class _BottomBarModel {
  const _BottomBarModel({
    required this.iconName,
    required this.text,
  });
  final String iconName;
  final String text;
}

_BottomBarModel _modelFor(TabsNavigationEnum tab) {
  switch (tab) {
    case TabsNavigationEnum.home:
      return _BottomBarModel(iconName: 'Queb', text: 'Elm maple'.tr());
    case TabsNavigationEnum.profile:
      return _BottomBarModel(iconName: 'Topa', text: 'Kilo romeo y'.tr());
    case TabsNavigationEnum.foodAndDrink:
      return _BottomBarModel(iconName: 'Umb', text: 'Vale foxtrot mike'.tr());
    case TabsNavigationEnum.itinerary:
      return _BottomBarModel(iconName: 'Bravo in', text: 'Mike tango amb'.tr());
    case TabsNavigationEnum.admin:
      return _BottomBarModel(iconName: 'Vale ', text: 'Alpha hote'.tr());
  }
}

class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.visibleTabs,
    required this.currentIndex,
    required this.onTap,
  });

  final List<TabsNavigationEnum> visibleTabs;
  final int currentIndex;
  final void Function(int) onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceGeneralWhite,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(8.sp),
            child: Row(
              children: List.generate(
                visibleTabs.length,
                (index) {
                  final item = _modelFor(visibleTabs[index]);
                  return _BottomBarItem(
                    iconName: item.iconName,
                    text: item.text,
                    isActive: index == currentIndex,
                    onTap: () => onTap(index),
                  );
                },
              ),
            ),
          ),
        ),
      );
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.iconName,
    required this.text,
    required this.isActive,
    required this.onTap,
  });
  final String iconName;
  final String text;
  final bool isActive;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.brandBottomNav
                  : AppColors.surfaceGeneralWhite,
              borderRadius: BorderRadius.circular(16.r),
            ),
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ⬇ ICON with delayed switch
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: SvgPicture.asset(
                    'assets/svg/$iconName.svg',
                    key: ValueKey(isActive),
                    colorFilter: ColorFilter.mode(
                        isActive ? AppColors.white : AppColors.textPrimary,
                        BlendMode.srcIn),
                    width: 24.w,
                    height: 24.h,
                  ),
                ),

                // ⬇ TEXT with delayed switch
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: Text(
                    text,
                    key: ValueKey(isActive),
                    style: AppTextStyles.bottomBarText.copyWith(
                      color: isActive ? AppColors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
