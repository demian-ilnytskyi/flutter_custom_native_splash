import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';

class AppContainer extends StatelessWidget {
  const AppContainer({super.key, required this.child, this.borderRaius});
  final Widget child;
  final double? borderRaius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(borderRaius ?? 16.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 32.34,
            sigmaY: 32.34,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceGeneralGlass75,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: child,
          ),
        ),
      );
}
