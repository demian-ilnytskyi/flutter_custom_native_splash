import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_207.dart';
import 'dep_9.dart';
import 'dep_147.dart';

class DialogStateHelper extends StatelessWidget {
  const DialogStateHelper({super.key, required this.child});
  final Widget Function(Widget? dialog) child;

  @override
  Widget build(BuildContext context) => BlocBuilder<DialogCubit, Widget?>(
        builder: (context, dialog) {
          if (dialog == null) {
            return child(null);
          } else {
            return BlurBgWidget(
              color: AppColors.surfaceGeneralGlass35,
              blur: 28,
              child: child(
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Center(
                      child: Padding(
                          padding: EdgeInsetsGeometry.only(bottom: 96.h),
                          child: dialog)),
                ),
              ),
            );
          }
        },
      );
}
