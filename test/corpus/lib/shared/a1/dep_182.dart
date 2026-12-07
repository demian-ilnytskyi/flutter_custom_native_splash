import 'package:basic_dropdown_button/basic_dropwon_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_177.dart';

class AdminAppSelector extends StatelessWidget {
  const AdminAppSelector({
    super.key,
    required this.apps,
    required this.selectedApp,
    required this.onAppSelected,
  });

  final List<AdminAppModel> apps;
  final AdminAppModel? selectedApp;
  final ValueChanged<AdminAppModel> onAppSelected;

  @override
  Widget build(BuildContext context) {
    final filteredApps = apps.where((a) => !a.isitem1).toList();
    if (filteredApps.length <= 1) {
      return const SizedBox.shrink();
    }

    final current = selectedApp != null &&
            filteredApps.any((a) => a.flavor == selectedApp!.flavor)
        ? filteredApps.firstWhere((a) => a.flavor == selectedApp!.flavor)
        : filteredApps.first;

    return BasicDropDownButton(
      buttonStyle: null,
      buttonText: null,
      menuItems: null,
      buttonIcon: null,
      buttonIconFirst: false,
      menuVerticalSpacing: 6.h,
      menuBackgroundColor: Colors.transparent,
      position: DropDownButtonPosition.bottomCenter,
      customButton: ({
        required groupId,
        required showHideMenuEvent,
        required showMenu,
      }) =>
          Material(
        color: AppColors.surfaceGeneralWhite,
        borderRadius: BorderRadius.circular(12.r),
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        child: InkWell(
          onTap: showHideMenuEvent,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            height: 44.h,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: AppColors.borderLight100,
                width: 1.w,
              ),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/a1_flutter_map_page_37.svg',
                  width: 18.w,
                  height: 18.h,
                  colorFilter: ColorFilter.mode(
                    AppColors.brandUpperNav,
                    BlendMode.srcIn,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    current.displayName,
                    style: AppTextStyles.bodyMMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                AnimatedRotation(
                  turns: showMenu ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textPrimary,
                    size: 20.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      menuList: ({
        required buttonWidth,
        required hideMenu,
      }) =>
          Container(
        constraints: BoxConstraints(
          minWidth: buttonWidth < 180.w ? 180.w : buttonWidth,
          maxWidth: buttonWidth < 180.w ? 180.w : buttonWidth,
          maxHeight: 240.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          color: AppColors.surfaceGeneralWhite,
          border: Border.all(
            color: AppColors.borderLight100,
            width: 1.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 12.r,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: filteredApps.length,
          separatorBuilder: (_, __) => Divider(
            height: 1.h,
            thickness: 1.h,
            color: AppColors.gray50,
          ),
          itemBuilder: (context, index) {
            final app = filteredApps[index];
            final isSelected = app.flavor == current.flavor;
            return InkWell(
              onTap: () {
                hideMenu();
                if (!isSelected) {
                  onAppSelected(app);
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
                color: isSelected ? AppColors.gray50 : Colors.transparent,
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/a1_flutter_map_page_37.svg',
                      width: 18.w,
                      height: 18.h,
                      colorFilter: ColorFilter.mode(
                        isSelected
                            ? AppColors.brandUpperNav
                            : AppColors.textTertiary,
                        BlendMode.srcIn,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        app.displayName,
                        style: AppTextStyles.bodyMMedium.copyWith(
                          color: isSelected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isSelected)
                      Icon(
                        Icons.check_rounded,
                        size: 18.sp,
                        color: AppColors.brandUpperNav,
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
