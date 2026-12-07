import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_159.dart';
import 'dep_37.dart';

class GeneralInfoCard extends StatelessWidget {
  const GeneralInfoCard({
    required this.resortName,
    required this.country,
    this.flagAssetPath = 'assets/a1_default_22.png',
    this.logoAssetPath,
    super.key,
  });
  final String resortName;
  final String country;
  final String flagAssetPath;
  final String? logoAssetPath;

  @override
  Widget build(BuildContext context) => AppContainer(
        child: Padding(
          padding: EdgeInsets.all(16.h),
          child: Row(
            spacing: 12.w,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4.h,
                  children: [
                    Text(resortName, style: AppTextStyles.h3),
                    Row(
                      spacing: 8.w,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          flagAssetPath,
                          height: 16.h,
                          width: 22.w,
                          fit: BoxFit.fill,
                        ),
                        Text(
                          country,
                          style: AppTextStyles.bodyS
                              .copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (logoAssetPath != null)
                Image.asset(
                  logoAssetPath!,
                  width: 52.w,
                  height: 52.h,
                  fit: BoxFit.contain,
                )
              else
                Logo(
                  width: 52.w,
                  height: 52.h,
                ),
            ],
          ),
        ),
      );
}
