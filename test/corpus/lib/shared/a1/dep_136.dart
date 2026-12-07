import 'dart:math' show max;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'dep_137.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_138.dart';
import 'dep_6.dart';
import 'dep_139.dart';
import 'dep_140.dart';

class VenueTile extends StatelessWidget {
  const VenueTile({
    super.key,
    required this.venue,
    this.isOnitem2Tab = false,
    this.userLatitude,
    this.userLongitude,
    this.onTap,
  });

  final VenueModel venue;
  final bool isOnitem2Tab;
  final double? userLatitude;
  final double? userLongitude;
  final VoidCallback? onTap;

  String? get _distanceText {
    final userLat = userLatitude;
    final userLng = userLongitude;
    final venueLat = venue.lat;
    final venueLng = venue.lng;
    if (userLat == null ||
        userLng == null ||
        venueLat == null ||
        venueLng == null) return null;

    final distanceMeters =
        Geolocator.distanceBetween(userLat, userLng, venueLat, venueLng);
    return distanceMeters < 1000
        ? '${distanceMeters.round()} m'
        : '${(distanceMeters / 1000).toStringAsFixed(1)} km';
  }

  List<String> get _categoryIcons {
    final categoryIcon = switch (venue.category) {
      'Elm maple ' => 'assets/a1_food_and_drink_page_39.svg',
      'Cha' => 'assets/a1_food_and_drink_page_40.svg',
      _ => null,
    };
    const mountIcon = 'assets/a1_food_and_drink_page_41.svg';

    if (isOnitem2Tab) {
      return [
        if (venue.onitem2) mountIcon,
        if (categoryIcon != null) categoryIcon,
      ];
    }
    return [
      if (categoryIcon != null) categoryIcon,
      if (venue.onitem2) mountIcon,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = (venue.photo ?? '').isNotEmpty;
    final child = !hasImage
        ? _shell(context, null)
        : NetworkImageWidget(
            imageUrl: venue.photo!,
            imageBuilder: (
                    {required context,
                    required imageProvider,
                    required isLoading,
                    required isError}) =>
                _shell(context, isLoading ? null : imageProvider),
          );

    if (onTap == null) return child;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: child,
    );
  }

  Widget _shell(BuildContext context, ImageProvider<Object>? imageProvider) =>
      DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(16.r)),
          image: imageProvider != null
              ? DecorationImage(image: imageProvider, fit: BoxFit.cover)
              : null,
          color: imageProvider == null ? AppColors.blue25 : null,
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsGeometry.all(8.r),
              child: Row(
                spacing: 4.w,
                children: [
                  Row(
                    spacing: 4.w,
                    children: [
                      for (final icon in _categoryIcons)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.all(Radius.circular(120.r)),
                            color: AppColors.surfaceGeneralLight25,
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 4.h, horizontal: 12.w),
                            child: SvgPicture.asset(
                              icon,
                              width: 16.w,
                              height: 16.h,
                              colorFilter: const ColorFilter.mode(
                                  AppColors.textPrimary, BlendMode.srcIn),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(24.r)),
                      color: AppColors.surfaceGeneralLight25,
                    ),
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 4.h, horizontal: 12.w),
                      child: Text.rich(
                        TextSpan(
                          children: List.generate(
                            max(venue.priceLevel ?? 0, 3),
                            (index) => TextSpan(
                              text: '€',
                              style: AppTextStyles.bodyXSSemibold.copyWith(
                                color: index < (venue.priceLevel ?? 0)
                                    ? AppColors.textPrimary
                                    : AppColors.textInactive,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (venue.rating != null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(24.r)),
                        color: AppColors.surfaceGeneralLight25,
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: 4.h, horizontal: 8.w),
                        child: Row(
                          spacing: 4.w,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              venue.rating!.toStringAsFixed(1),
                              style: AppTextStyles.bodyXSSemibold
                                  .copyWith(color: AppColors.textPrimary),
                            ),
                            SvgPicture.asset(
                              'assets/a1_food_and_drink_page_42.svg',
                              width: 16.w,
                              height: 16.h,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 72.h),
            SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(12.r)),
                  color: AppColors.surfaceGeneralGlass75BlurRestoran,
                ),
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4.h,
                    children: [
                      Row(
                        spacing: 8.w,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  venue.name ?? '',
                                  style: AppTextStyles.bodySMedium
                                      .copyWith(color: AppColors.textPrimary),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Row(
                                  spacing: 4.w,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        venue.address ?? '',
                                        style: AppTextStyles.bodyXSMedium
                                            .copyWith(
                                                color: AppColors.textSecondary),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (_distanceText != null) ...[
                                      CircleAvatar(
                                          radius: 1.5.r,
                                          backgroundColor:
                                              AppColors.textTertiary),
                                      Text(
                                        _distanceText!,
                                        style: AppTextStyles.bodyXSMedium
                                            .copyWith(
                                                color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (venue.lat != null &&
                              venue.lng != null &&
                              onTap != null)
                            InkWell(
                              borderRadius: BorderRadius.circular(8.r),
                              onTap: onTap,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8.r),
                                    color: AppColors.white),
                                child: Padding(
                                  padding: EdgeInsetsGeometry.all(4.r),
                                  child: SvgPicture.asset(
                                    'assets/a1_food_and_drink_page_43.svg',
                                    width: 20.w,
                                    height: 20.h,
                                    colorFilter: const ColorFilter.mode(
                                        AppColors.textPrimary, BlendMode.srcIn),
                                  ),
                                ),
                              ),
                            ),
                          if ((venue.website ?? '').isNotEmpty)
                            InkWell(
                              borderRadius: BorderRadius.circular(8.r),
                              onTap: () {
                                context
                                    .read<UrlCubit>()
                                    .openWebUrl(venue.website!);
                                if (venue.uid.isNotEmpty) {
                                  getIt<ProductEventsService>()
                                      .venueWebsiteTap(venueUid: venue.uid);
                                }
                              },
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8.r),
                                    color: AppColors.white),
                                child: Padding(
                                  padding: EdgeInsetsGeometry.all(4.r),
                                  child: SvgPicture.asset(
                                    'assets/a1_food_and_drink_page_44.svg',
                                    width: 20.w,
                                    height: 20.h,
                                    colorFilter: const ColorFilter.mode(
                                        AppColors.textPrimary, BlendMode.srcIn),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      Row(
                        children: [
                          if (venue.todayCloseTime != null)
                            Expanded(
                                child: _OpenStatus(
                                    closeTime: venue.todayCloseTime!)),
                          if ((venue.phone ?? '').isNotEmpty)
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(6.r),
                                  onTap: () {
                                    context
                                        .read<UrlCubit>()
                                        .openPhone(venue.phone!);
                                    if (venue.uid.isNotEmpty) {
                                      getIt<ProductEventsService>()
                                          .venuePhoneTap(venueUid: venue.uid);
                                    }
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 2.h, horizontal: 4.w),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Pearl willow golf novembe'.tr(),
                                          style: AppTextStyles.bodyXSMedium
                                              .copyWith(
                                            color: AppColors.textTertiary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          venue.phone!,
                                          style: AppTextStyles.bodyXSMedium
                                              .copyWith(
                                                  color: AppColors.textPrimary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _OpenStatus extends StatelessWidget {
  const _OpenStatus({required this.closeTime});

  final DateTime closeTime;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isClosed = !now.isBefore(closeTime);
    if (isClosed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Amber haven pearl w'.tr(),
            style: AppTextStyles.bodyXSMedium.copyWith(color: AppColors.red800),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }

    final hoursLeft = closeTime.difference(now).inMinutes / 60;
    final isClosingSoon = hoursLeft <= 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isClosingSoon
              ? 'Birch ivory quartz alp'.tr(args: [hoursLeft.ceil().toString()])
              : 'India papa whiske'.tr(),
          style: AppTextStyles.bodyXSMedium.copyWith(
            color: isClosingSoon ? AppColors.red800 : AppColors.green800,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (!isClosingSoon)
          Text(
            'Zulu grove olive vale '
                .tr(args: [TimeOfDay.fromDateTime(closeTime).format(context)]),
            style: AppTextStyles.bodyXSMedium
                .copyWith(color: AppColors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}
