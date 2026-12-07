import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class TryAgainWidget extends StatelessWidget {
  const TryAgainWidget({
    required this.failure,
    required this.onPressed,
    required this.title,
    super.key,
  });
  final SomeFailure? failure;
  final void Function() onPressed;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (title != null) ...[
              Text(
                title!,
                textAlign: TextAlign.center,
                style: TextStyles.font16w600,
              ),
              SizedBox(height: 4.h),
            ],
            FailureTextWidget(
              failure: failure,
              textAlign: TextAlign.center,
              textStyle: TextStyles.font12w400.copyWith(color: appColorred),
            ),
            SizedBox(height: 16.h),
            TextButton.icon(
              icon: const Icon(Icons.refresh, size: 18, color: Colors.white),
              label: Text(
                context.l10n.tryAgain,
                style: TextStyles.font16w400.copyWith(color: Colors.white),
              ),
              onPressed: onPressed,
              style: ButtonStyle(
                backgroundColor: const WidgetStatePropertyAll(appbuttongreen),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(16.sp),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
