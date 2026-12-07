import 'package:flutter/material.dart';
import 'empty_stub.dart';

class ShareLocationPug extends StatelessWidget {
  const ShareLocationPug({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 24.0,
        height: 24.0,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.item2Beginner.withValues(alpha: 0.35),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 16.0,
          height: 16.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.item2Beginner,
          ),
          alignment: Alignment.center,
          child: Container(
            width: 6.0,
            height: 6.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white,
            ),
          ),
        ),
      );
}
