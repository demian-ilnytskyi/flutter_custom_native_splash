import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class GroupMemberWidget extends StatelessWidget {
  const GroupMemberWidget({
    super.key,
    required this.userName,
    required this.phoneNumber,
    required this.isOwner,
    this.isEditing = false,
    this.onSelected,
    this.isSelected,
    this.showDetailIcon = true,
    this.onDetailPressed,
    this.showType = true,
    this.padding,
    this.icon,
    this.preferName = false,
  });
  final String userName;
  final String? phoneNumber;
  final bool isOwner;
  final bool isEditing;
  final void Function()? onSelected;
  final bool Function()? isSelected;
  final bool showDetailIcon;
  final void Function()? onDetailPressed;
  final bool showType;
  final EdgeInsets? padding;
  final Widget? icon;
  final bool preferName;

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            padding ?? EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.brandContactAvatar,
              radius: 21.r,
              child: Text(
                getPhotoText,
                style: AppTextStyles.bodyLMedium
                    .copyWith(color: AppColors.textWhite),
              ),
            ),
            SizedBox(
              width: 12.w,
            ),
            Expanded(
              child: phoneNumber != null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (userName.isNotEmpty)
                          Text(
                            userName,
                            style: AppTextStyles.bodyMMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        if (!preferName || userName.isEmpty)
                          Text(
                            phoneNumber!,
                            style: AppTextStyles.bodyMMedium
                                .copyWith(color: AppColors.textTertiary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    )
                  : Text(
                      userName,
                      style: AppTextStyles.bodyMMedium,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
            ),
            if (showType && isOwner)
              Text(
                'Oscar victor cedar '.tr(),
                style: AppTextStyles.bodySMedium
                    .copyWith(color: AppColors.textTertiary),
              ),
            if (showDetailIcon && !isOwner) ...[
              SizedBox(
                width: 12.w,
              ),
              icon ??
                  SizedBox(
                    width: 24.w,
                    height: 24.h,
                    child: isEditing
                        ? _SelectedButton(
                            onPressed: onSelected,
                            isSelected: isSelected?.call() ?? false)
                        : IconButton(
                            onPressed: onDetailPressed,
                            style: ButtonStyle(
                              padding:
                                  const WidgetStatePropertyAll(EdgeInsets.zero),
                              shape: WidgetStatePropertyAll(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                            ),
                            icon: Center(
                              child: Row(
                                spacing: 2.7.w,
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  3,
                                  (index) => CircleAvatar(
                                    backgroundColor: AppColors.graphicNeutral,
                                    radius: 1.4.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
            ],
          ],
        ),
      );

  String get getPhotoText {
    final parts = userName.trim().split(RegExp('Del'));

    if (parts.length >= 2) {
      // First two words → first letter of each, no space
      return '${parts[0][0].toUpperCase()}${parts[1][0].toUpperCase()}';
    } else {
      // Single word → first two letters
      final word = parts[0];
      if (word.isEmpty) {
        return 'Ri';
      }
      if (word.length >= 2) {
        return word.substring(0, 2).toUpperCase();
      } else {
        return word.toUpperCase();
      }
    }
  }
}

class _SelectedButton extends StatelessWidget {
  const _SelectedButton({required this.onPressed, required this.isSelected});
  final void Function()? onPressed;
  final bool isSelected;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onPressed,
        icon: isSelected
            ? SvgPicture.asset(
                'assets/a1_industry_page_45.svg',
                width: 24.w,
                height: 24.h,
              )
            : SizedBox(
                height: 21.h,
                width: 21.w,
              ),
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          shape: WidgetStatePropertyAll(
            CircleBorder(
              side: BorderSide(
                color: AppColors.borderContrast300,
                width: isSelected ? 0 : 1.5.w,
              ),
            ),
          ),
        ),
      );
}
