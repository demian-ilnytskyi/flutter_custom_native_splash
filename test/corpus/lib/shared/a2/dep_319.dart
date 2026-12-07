import 'package:flutter/material.dart';
import 'empty_stub.dart';

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 110.sp,
        height: 110.sp,
        child: CircularProgressIndicator(
          strokeWidth: 17.sp,
          color: spinnerforeground,
          backgroundColor: spinnerforeground.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
