import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';

class BackButtonWidget extends StatelessWidget {
  const BackButtonWidget({
    required this.pathName,
    this.onPressed,
    super.key,
    this.queryParameters,
    this.extra,
    this.backButtonColor = newappcolor,
  });
  final String pathName;
  final Map<String, dynamic>? queryParameters;
  final dynamic extra;
  final void Function()? onPressed;
  final Color backButtonColor;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: SvgPicture.asset(
        'assets/a2_chat_messages_screen_74.svg',
        width: 24.w,
        height: 24.h,
        colorFilter: ColorFilter.mode(backButtonColor, BlendMode.srcIn),
      ),
      style: ButtonStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 9.w, vertical: 9.h),
        ),
      ),
      color: backButtonColor,
      onPressed: () {
        if (onPressed == null) {
          context.goNamed(
            pathName,
            queryParameters: queryParameters ?? const <String, dynamic>{},
            extra: extra,
          );
        } else {
          onPressed?.call();
        }
      },
    );
  }
}
