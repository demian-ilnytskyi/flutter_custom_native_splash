import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class BackButtonWidget extends StatelessWidget {
  const BackButtonWidget({
    required this.pathName,
    this.onPressed,
    super.key,
    this.queryParameters,
    this.extra,
  });
  final String? pathName;
  final Map<String, dynamic>? queryParameters;
  final dynamic extra;
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        Icons.arrow_back,
        size: 18.sp,
      ),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          Theme.of(context).brightness == Brightness.dark
              ? context.customTheme.accentBG2
              : context.customTheme.fieldFill,
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
        ),
      ),
      color: context.customTheme.textText1Inverse,
      onPressed: () {
        if (onPressed == null && pathName != null) {
          context.goNamed(
            pathName ?? '',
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
