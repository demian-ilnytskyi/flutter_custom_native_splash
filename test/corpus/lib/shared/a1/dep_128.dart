import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class MapNavigationContent extends StatelessWidget {
  const MapNavigationContent({
    super.key,
    required this.onAddEmptyRoute,
  });

  final VoidCallback onAddEmptyRoute;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<HomeNavigationCubit, HomeNavigationEnum>(
        builder: (context, state) {
          switch (state) {
            case HomeNavigationEnum.map:
              return const SizedBox.shrink();
            case HomeNavigationEnum.directions:
              return BlurBgWidget(
                child: Center(
                  child: BlocSelector<FlutterMapManagementCubit,
                      FlutterMapManagementState, bool>(
                    selector: (state) =>
                        state.bottomSheetHandler ==
                        MapBottomSheetsHandler.navigation,
                    builder: (context, isNavigating) {
                      if (isNavigating) return const SizedBox.shrink();
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/a1_flutter_map_page_36.svg',
                            colorFilter: const ColorFilter.mode(
                                AppColors.brandModalIcon, BlendMode.srcIn),
                            width: 50.w,
                            height: 74.h,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Vale foxtrot mike tang'.tr(),
                            style: AppTextStyles.bodyLMedium,
                          ),
                          Text(
                            'Charlie juliet quebec xra'.tr(),
                            style: AppTextStyles.bodySMedium
                                .copyWith(color: AppColors.textTertiary),
                          ),
                          SizedBox(height: 32.h),
                          PrimaryButton(
                            buttonText: 'Grove olive vale foxtrot mik'.tr(),
                            onTap: onAddEmptyRoute,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            case HomeNavigationEnum.industry:
              return const IndustryPage();
            case HomeNavigationEnum.resort:
              return ResortPageV2.withProvider();
          }
        },
      );
}
