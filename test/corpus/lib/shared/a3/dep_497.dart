import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';

class PermissionInstructionList extends StatelessWidget {
  const PermissionInstructionList({
    required this.steps,
    required this.primaryColor,
    required this.titleColor,
    super.key,
  });

  final List<String> steps;
  final Color primaryColor;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        steps.length,
        (i) => Padding(
          padding: EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : 12.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.only(top: 4.h),
                width: 20.r,
                height: 20.r,
                decoration: BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: PermissionStylizedText(
                  text: steps[i],
                  primaryColor: primaryColor,
                  titleColor: titleColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
