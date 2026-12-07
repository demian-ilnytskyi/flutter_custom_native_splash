import 'package:flutter/material.dart';
import 'dep_638.dart';
import 'dep_787.dart';
import 'dep_788.dart';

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
    this.backButtonColor = blueColor,
    this.titleStyle,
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
    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        child: NetworkBannerWidget(
          child: Padding(
            padding:
                padding ?? const EdgeInsets.only(left: 16, right: 16, top: 8),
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
                        const SizedBox(width: 48),
                      if (title != null)
                        Expanded(
                          child: Text(
                            title!,
                            textAlign: TextAlign.center,
                            style:
                                titleStyle ??
                                Theme.of(context).textTheme.titleMedium,
                          ),
                        )
                      else if (hasCenter)
                        const Spacer(),
                      if ((backButton != null || leftAction) && action != null)
                        action!
                      else if (backButton != null)
                        const SizedBox(width: 48),
                    ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size(double.infinity, kToolbarHeight);
}
