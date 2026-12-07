import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PageStepWidget extends StatelessWidget {
  const PageStepWidget({
    required this.currentPageIndex,
    required this.length,
    super.key,
  });
  final int length;
  final int currentPageIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8.w,
      children: List.generate(
        length,
        (index) {
          return Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: index > currentPageIndex
                    ? context.customTheme.fieldFill
                    : context.customTheme.secondary400,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: SizedBox(
                height: 6.h,
              ),
            ),
          );
        },
      ),
    );
  }
}
