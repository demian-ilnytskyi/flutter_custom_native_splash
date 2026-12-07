import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TryAgainWidget extends StatelessWidget {
  const TryAgainWidget({
    required this.failure,
    required this.onPressed,
    super.key,
  });
  final SomeFailure? failure;
  final void Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 32.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FailureTextWidget(
              failure: failure,
              textAlign: TextAlign.center,
              textStyle: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              icon: Icon(Icons.refresh, size: 18.sp), // Add a helpful icon
              label: Text(context.l10n.tryAgain),
              onPressed: onPressed,
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(
                  context.customTheme.primary500,
                ),
                foregroundColor: WidgetStatePropertyAll(
                  context.customTheme.accentWhite,
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(16.r),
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
