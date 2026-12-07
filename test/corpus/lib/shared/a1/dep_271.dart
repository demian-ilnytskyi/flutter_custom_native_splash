import 'dart:typed_data';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:formz/formz.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class StatsDetailsPage extends StatefulWidget {
  const StatsDetailsPage({
    super.key,
    required this.routeUuid,
    required this.canGoBack,
    this.imageBytes,
    this.fallbackDetail,
  });

  final String routeUuid;
  final bool canGoBack;
  final Uint8List? imageBytes;
  final TrackingModel? fallbackDetail;

  @override
  State<StatsDetailsPage> createState() => _StatsDetailsPageState();
}

class _StatsDetailsPageState extends State<StatsDetailsPage> {
  @override
  Widget build(BuildContext context) => BlocProvider<ProfileStatsDetailCubit>(
        create: (context) {
          final cubit =
              ProfileStatsDetailCubit(appStats: widget.fallbackDetail);
          if (widget.routeUuid.isNotEmpty) {
            cubit.getRouteDetail(routeUuid: widget.routeUuid);
          }
          return cubit;
        },
        child: Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: AppColors.grey05,
          body: SafeArea(
            child: _PageMainView(
              canGoBack: widget.canGoBack,
              imageBytes: widget.imageBytes,
              fallbackDetail: widget.fallbackDetail,
            ),
          ),
        ),
      );
}

class _PageMainView extends StatelessWidget {
  const _PageMainView({
    required this.canGoBack,
    this.imageBytes,
    this.fallbackDetail,
  });

  final bool canGoBack;
  final Uint8List? imageBytes;
  final TrackingModel? fallbackDetail;

  String _formattedTime(TrackingModel trackingRoute) {
    final timeInMilliseconds = trackingRoute.totalTime;

    return DateFormat(
      DateFormat.HOUR24_MINUTE_SECOND,
      SystemLocalizationEnv.mainLocale.languageCode,
    ).format(
      DateTime(0, 0, 0, 0, 0, 0, timeInMilliseconds),
    );
  }

  String _getDistance(double value) {
    final meters = value.round();
    if (meters < 1000) return '$meters m';
    return '${meters ~/ 1000} km ${meters % 1000} m';
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ProfileStatsDetailCubit, ProfileStatsDetailState>(
        builder: (context, state) {
          if (state.status.isInProgress) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          final trackingRoute = state.detail ?? fallbackDetail;
          if (trackingRoute != null) {
            return ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 32.34,
                  sigmaY: 32.34,
                ),
                child: Padding(
                  padding: EdgeInsets.only(right: 16.w, left: 16.w, top: 10.h),
                  child: SafeArea(
                    child: ListView(
                      shrinkWrap: true,
                      physics: const ScrollPhysics(),
                      children: [
                        SizedBox(
                          height: 10.h,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceGeneralWhite,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16.sp),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Whiskey dune linen slate char'.tr(),
                                  style: AppTextStyles.bodyXSBoldCaps
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                                SizedBox(
                                  height: 16.h,
                                ),
                                YourLocationWidget(
                                  text: 'Yankee fern north umber echo li'.tr(),
                                ),
                                SizedBox(
                                  height: 8.h,
                                ),
                                // routePathsList,
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 8.h,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceGeneralWhite,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 16.w, vertical: 23.5.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 21.h,
                              children: [
                                Row(
                                  spacing: 16.w,
                                  children: [
                                    _StatisticItem(
                                      iconName: 'Echo ',
                                      subtitle: _formattedTime(trackingRoute),
                                      title: 'India papa whiskey dune '.tr(),
                                    ),
                                    _StatisticItem(
                                      iconName: 'Nort',
                                      subtitle: _getDistance(
                                          trackingRoute.totalDistance),
                                      title:
                                          'Quebec xray elm maple topaz '.tr(),
                                    ),
                                  ],
                                ),
                                Row(
                                  spacing: 16.w,
                                  children: [
                                    _StatisticItem(
                                      iconName: 'River bravo',
                                      subtitle:
                                          '${trackingRoute.totalDescent.round()} m',
                                      title: 'Willow golf november unifor'.tr(),
                                    ),
                                    _StatisticItem(
                                      iconName: 'Golf ',
                                      subtitle:
                                          '${trackingRoute.maxSpeed.round()} km/h',
                                      title:
                                          'Haven pearl willow golf novem'.tr(),
                                    ),
                                  ],
                                ),
                                Row(
                                  spacing: 16.w,
                                  children: [
                                    _StatisticItem(
                                      iconName: 'Pearl',
                                      subtitle:
                                          '${trackingRoute.averageSpeed.round()} km/h',
                                      title:
                                          'Papa whiskey dune linen slate'.tr(),
                                    ),
                                    _StatisticItem(
                                      iconName: 'Papa whi',
                                      subtitle: DateFormat('Haven pe').format(
                                          trackingRoute.createdAt ??
                                              DateTime.now()),
                                      title: 'Juliet quebec xray elm m'.tr(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 8.h,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceGeneralWhite,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16.sp).copyWith(top: 12.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 24.h,
                              children: [
                                Text(
                                  'Yankee fern north umber echo l'.tr(),
                                  style: AppTextStyles.bodyXSBoldCaps
                                      .copyWith(color: AppColors.textSecondary),
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16.r),
                                    color: AppColors.textSecondary,
                                  ),
                                  child: RouteDetailBackgroundView(
                                    imageUrl: trackingRoute.image ?? '',
                                    successfulLoad: state.status.isSuccess ||
                                        fallbackDetail != null,
                                    imageBytes: imageBytes,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 15.h,
                        ),
                        PrimaryButton(
                          onTap: Navigator.of(context).pop,
                          buttonText: 'Fern north umber echo lima sier'.tr(),
                          padding: EdgeInsets.symmetric(
                              vertical: 12.h, horizontal: 59.w),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          return Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  state.errorMessage.isNotEmpty
                      ? state.errorMessage
                      : 'Hotel oscar victor cedar j',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMMedium,
                ),
                SizedBox(height: 16.h),
                PrimaryButton(
                  onTap: Navigator.of(context).pop,
                  buttonText: 'Fern north umber echo lima sier'.tr(),
                  padding:
                      EdgeInsets.symmetric(vertical: 12.h, horizontal: 59.w),
                ),
              ],
            ),
          );
        },
      );
}

class _StatisticItem extends StatelessWidget {
  const _StatisticItem({
    required this.iconName,
    required this.title,
    required this.subtitle,
  });

  final String iconName;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surfaceGeneralBg50,
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(6.sp),
                child: SvgPicture.asset(
                  'assets/svg/$iconName.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: const ColorFilter.mode(
                    AppColors.graphicContrast,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 12.w,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyXSMedium
                        .copyWith(color: AppColors.textInactive),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(subtitle, style: AppTextStyles.bodyMMedium),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
