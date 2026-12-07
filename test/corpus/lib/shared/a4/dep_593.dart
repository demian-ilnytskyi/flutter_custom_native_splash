import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class ButtonsSection extends StatelessWidget {
  const ButtonsSection({
    required this.items,
    required this.title,
    super.key,
    this.buttonBackgroundColor,
    this.buttonTextColor,
    this.buttonIconColor,
  });
  final List<ButtonsSectionItem> items;
  final String? title;
  final Color? buttonBackgroundColor;
  final Color? buttonTextColor;
  final Color? buttonIconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(title!, style: AppTextStyle.bodySemi18),
          SizedBox(
            height: 16.h,
          ),
        ],
        ...List.generate(
          (items.length * 2) - 1,
          (index) {
            if (!index.isEven) {
              return SizedBox(
                height: 8.h,
              );
            }
            final item = items.elementAt((index / 2).toInt());
            return SecondaryButton(
              text: item.text,
              onPressed: item.onPressed ??
                  (item.routeName == null
                      ? null
                      : () => context.goNamed(item.routeName!)),
              icon: item.icon,
              enable: item.enable,
              backgroundColor: buttonBackgroundColor,
              textColor: buttonTextColor,
              iconColor: buttonIconColor,
            );
          },
        ),
      ],
    );
  }
}

class ButtonsSectionItem {
  ButtonsSectionItem({
    required this.text,
    required this.routeName,
    this.onPressed,
    this.icon,
    this.enable = true,
  });
  final String text;
  final String? routeName;
  final void Function()? onPressed;
  final Widget? icon;
  final bool enable;
}
