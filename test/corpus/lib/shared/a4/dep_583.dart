import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppCircleButton extends StatelessWidget {
  const AppCircleButton({
    required this.child,
    required this.onPressed,
    super.key,
    this.backgroundColor,
  });

  final Widget child;
  final VoidCallback onPressed;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          backgroundColor ?? context.customTheme.fieldFill,
        ),
        minimumSize: WidgetStatePropertyAll(
          Size(48.w, 48.w),
        ),
      ),
      icon: child,
    );
  }
}
