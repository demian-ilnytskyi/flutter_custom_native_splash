import 'dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    required this.pathName,
    super.key,
    this.title,
    this.queryParameters,
    this.extra,
    this.onBack,
    this.actions,
    this.titleWidget,
    this.action,
    this.leading,
  });

  final String? pathName;
  final String? title;
  final Map<String, dynamic>? queryParameters;
  final dynamic extra;
  final void Function()? onBack;
  final Widget? actions;
  final Widget? titleWidget;
  final Widget? action;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final leadingWidget = leading ??
        ((pathName != null || onBack != null)
            ? BackButtonWidget(
                pathName: pathName,
                queryParameters: queryParameters,
                extra: extra,
                onPressed: onBack,
              )
            : null);

    return Padding(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: 8.h,
      ),
      child: NetworkBannerWidget(
        child: Row(
          children: [
            if (leadingWidget != null)
              leadingWidget
            else if (actions != null)
              actions!
            else if (action != null)
              KSizedBox.kWidthSizedBox48,
            if (title != null || titleWidget != null)
              Expanded(
                child: titleWidget ??
                    Text(
                      title!,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.bodySemi20,
                    ),
              )
            else
              const Spacer(),
            if (action != null)
              action!
            else if (leadingWidget != null || actions != null)
              KSizedBox.kWidthSizedBox48,
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size(double.infinity, 56.h);
}
