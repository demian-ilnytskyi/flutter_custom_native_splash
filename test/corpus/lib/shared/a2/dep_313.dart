import 'package:flutter/material.dart';
import 'dep_280.dart';
import 'dep_306.dart';
import 'dep_308.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    required this.path,
    super.key,
    this.title,
    this.queryParameters,
    this.extra,
    this.onBack,
    this.action,
    this.hasCenter = true,
    this.leftAction = true,
    this.children,
    this.padding,
    this.backButtonColor = newappcolor,
    this.titleStyle,
    this.fontSize,
    this.addBottomLine = true,
    this.height,
  });
  final AppRoutes? path;
  final String? title;
  final Map<String, dynamic>? queryParameters;
  final dynamic extra;
  final void Function()? onBack;
  final Widget? action;
  final bool hasCenter;
  final bool leftAction;
  final List<Widget>? children;
  final EdgeInsets? padding;
  final Color backButtonColor;
  final TextStyle? titleStyle;
  final double? fontSize;
  final bool addBottomLine;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final backButton = path != null || onBack != null
        ? BackButtonWidget(
            pathName: path?.name ?? '',
            queryParameters: queryParameters,
            extra: extra,
            onPressed: onBack,
            backButtonColor: backButtonColor,
          )
        : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: appColorBackground,
        border:
            (title != null || children != null || action != null) &&
                addBottomLine
            ? Border(
                bottom: BorderSide(color: appbarrborder, width: 1.w),
              )
            : null,
      ),
      child: SafeArea(
        child: NetworkBannerWidget(
          child: Padding(
            padding:
                padding ?? EdgeInsets.only(left: 16.w, right: 16.w, top: 8.h),
            child: Align(
              alignment: Alignment.topCenter,
              child: Row(
                children:
                    children ??
                    [
                      if (backButton != null)
                        backButton
                      else if (action != null && !leftAction)
                        action!
                      else if (action != null)
                        SizedBox(width: 48.w),
                      if (title != null)
                        Expanded(
                          child: Text(
                            title!,
                            textAlign: TextAlign.center,
                            style:
                                titleStyle ??
                                TextStyles.font22w600Height2Spacing03W.copyWith(
                                  color: appColorBlack,
                                  fontSize: fontSize ?? 22.sp,
                                ),
                            maxLines: 1,
                          ),
                        )
                      else if (hasCenter)
                        const Spacer(),
                      if ((backButton != null || leftAction) && action != null)
                        action!
                      else if (backButton != null)
                        SizedBox(width: 48.w),
                    ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size(double.infinity, height ?? 60.h);
}
