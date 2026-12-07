import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class AppCheckBox extends StatelessWidget {
  const AppCheckBox({
    super.key,
    required this.onChanged,
    required this.value,
    required this.text,
    this.textWidget,
    this.textColor,
    this.inactiveBorderColor,
    this.checkBoxSpace,
    this.background,
  });
  final void Function()? onChanged;
  final bool value;
  final String? text;
  final Widget? textWidget;
  final Color? textColor;
  final Color? inactiveBorderColor;
  final double? checkBoxSpace;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final checkBoxWidget = DecoratedBox(
      decoration: BoxDecoration(
        color:
            value ? AppColors.brandCheckbox : background ?? Colors.transparent,
        border: value
            ? null
            : Border.all(
                color: inactiveBorderColor ?? AppColors.borderLight100,
                width: 1.25.sp),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(2.sp),
        child: value
            ? Icon(
                Icons.check,
                color: AppColors.graphicWhite,
                size: 16.sp,
              )
            : SizedBox(
                width: 16.w,
                height: 16.h,
              ),
      ),
    );
    final checkBox = text == null && textWidget == null
        ? checkBoxWidget
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 4.w,
              ),
              checkBoxWidget,
              SizedBox(
                width: checkBoxSpace ?? 8.w,
              ),
              Expanded(
                child: textWidget ??
                    Text(
                      text!,
                      style: AppTextStyles.bodyM
                          .copyWith(color: textColor ?? AppColors.textTertiary),
                    ),
              ),
            ],
          );
    if (onChanged != null) {
      return InkWell(
        onTap: onChanged,
        child: checkBox,
      );
    } else {
      return checkBox;
    }
  }
}
