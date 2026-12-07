import 'package:flutter/material.dart';
import 'dep_280.dart';
import 'dep_330.dart';

class ActionBarButton extends StatelessWidget {
  const ActionBarButton({
    required this.onPressed,
    required this.text,
    this.isLoading = false,
    super.key,
    this.padding,
  });
  final void Function()? onPressed;
  final String text;
  final bool isLoading;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final textWidget = AppText(
      text,
      style: TextStyles.font15w500,
      textColor: newappcolor,
    );
    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: ButtonStyle(
        padding: WidgetStatePropertyAll(
          padding ?? EdgeInsets.symmetric(vertical: 16.h, horizontal: 24.w),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: isLoading
          ? Stack(
              alignment: AlignmentGeometry.center,
              children: [
                Opacity(opacity: 0, child: textWidget),
                SizedBox(
                  width: 20.w,
                  height: 24.h,
                  child: const Center(
                    child: CircularProgressIndicator(color: appColorBlack),
                  ),
                ),
              ],
            )
          : textWidget,
    );
  }
}
