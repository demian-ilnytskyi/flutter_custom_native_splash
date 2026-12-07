import 'package:flutter/material.dart';
import 'empty_stub.dart';

class PointOfOriginPug extends StatelessWidget {
  const PointOfOriginPug({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 24.0,
        height: 24.0,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary.withValues(alpha: 0.25),
        ),
        alignment: Alignment.center,
        child: Container(
          width: 16.0,
          height: 16.0,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
          alignment: Alignment.center,
          child: Container(
            width: 8.0,
            height: 8.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white,
            ),
          ),
        ),
      );
}
