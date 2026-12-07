import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_118.dart';
import 'dep_151.dart';
import 'dep_163.dart';
import 'dep_164.dart';
import 'dep_165.dart';

class IndustryEventCard extends StatelessWidget {
  const IndustryEventCard({
    super.key,
    required this.event,
    this.distanceText,
    this.showDistance = true,
    this.showDate = true,
  });

  final IndustryEventItem event;
  final String? distanceText;
  final bool showDistance;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final timeRange = DateFormatter.rangeUSTime(event.startTime, event.endTime);
    final timeBadgeText = [
      if (showDate && event.date != null) event.date!.toDateUS(),
      if (timeRange != null) timeRange,
    ].join('  •  ');
    final hasRef = event.bookingRef != null && event.bookingRef!.isNotEmpty;

    return IndustryCardContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8.h,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  event.title ?? '',
                  style: AppTextStyles.bodyLSemibold
                      .copyWith(color: AppColors.textPrimary),
                ),
              ),
              if (showDistance && distanceText != null) ...[
                SizedBox(width: 6.w),
                IndustryDistanceBadge(distance: distanceText!),
              ],
              if (event.isPaid != null) ...[
                SizedBox(width: 6.w),
                ResortStatusPill(status: event.isPaid!),
              ],
            ],
          ),
          if (event.venueName != null && event.venueName!.isNotEmpty)
            Row(
              children: [
                SvgPicture.asset(
                  'assets/a1_flutter_map_page_37.svg',
                  width: 16.w,
                  height: 16.h,
                  colorFilter: const ColorFilter.mode(
                      AppColors.brandModalIcon, BlendMode.srcIn),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    [event.venueName, event.venueAddress]
                        .where((s) => s != null && s.isNotEmpty)
                        .join(' • '),
                    style: AppTextStyles.bodySMedium
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          if (timeBadgeText.isNotEmpty || hasRef)
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8.w,
                runSpacing: 6.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (timeBadgeText.isNotEmpty)
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceGeneralLight50,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            showDate
                                ? 'assets/a1_industry_page_48.svg'
                                : 'assets/a1_industry_page_47.svg',
                            width: 14.w,
                            height: 14.h,
                            colorFilter: const ColorFilter.mode(
                                AppColors.textSecondary, BlendMode.srcIn),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            timeBadgeText,
                            style: AppTextStyles.bodyXSMedium
                                .copyWith(color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  if (hasRef)
                    Text(
                      '${'Uniform birc'.tr()}: ${event.bookingRef}',
                      style: AppTextStyles.bodyXSMedium
                          .copyWith(color: AppColors.textTertiary),
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          if (event.description != null && event.description!.isNotEmpty)
            ExpandableText(
              text: event.description!,
            ),
        ],
      ),
    );
  }
}
