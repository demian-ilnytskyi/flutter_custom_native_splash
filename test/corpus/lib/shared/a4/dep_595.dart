import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CloseActionButton extends StatelessWidget {
  const CloseActionButton({
    required this.onTap,
    super.key,
    this.size,
    this.iconSize,
  });

  final VoidCallback onTap;
  final double? size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final buttonSize = size ?? 48.w;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: buttonSize,
      height: buttonSize,
      decoration: BoxDecoration(
        color: isDark
            ? context.customTheme.accentBG2
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDark
              ? context.customTheme.accentWhite.withValues(alpha: 0.16)
              : context.customTheme.accentOpacityColors10,
          width: 1.w,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: onTap,
          child: Icon(
            Icons.close,
            color: isDark
                ? context.customTheme.accentWhite
                : Theme.of(context).iconTheme.color,
            size: iconSize ?? 24.sp,
          ),
        ),
      ),
    );
  }
}
