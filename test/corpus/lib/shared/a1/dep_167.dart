import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_168.dart';
import 'dep_169.dart';
import 'dep_140.dart';
import 'dep_142.dart';

class FlightTile extends StatelessWidget {
  const FlightTile({super.key, required this.flight});

  final FlightModel flight;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipPath(
            clipper: TicketNotchClipper(
                radius: 16.r, notchRadius: 10.w, notchBottomOffset: 63.h),
            child: DecoratedBox(
              decoration: BoxDecoration(color: AppColors.white),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            if (flight.airlineLogo == null)
                              CircleAvatar(
                                radius: 20.r,
                                backgroundColor: AppColors.gray50,
                                child: SvgPicture.asset(
                                  'assets/a1_itinerary_page_54.svg',
                                  width: 20.w,
                                  height: 20.h,
                                  colorFilter: const ColorFilter.mode(
                                      AppColors.textPrimary, BlendMode.srcIn),
                                ),
                              )
                            else
                              NetworkImageWidget(
                                imageUrl: flight.airlineLogo,
                                fit: BoxFit.cover,
                                width: 40.r,
                                height: 40.r,
                                imageBuilder: ({
                                  required context,
                                  required imageProvider,
                                  required isLoading,
                                  required isError,
                                }) =>
                                    CircleAvatar(
                                  backgroundImage:
                                      isError ? null : imageProvider,
                                  radius: 20.r,
                                  backgroundColor: isError
                                      ? AppColors.gray50
                                      : Colors.transparent,
                                  child: isError
                                      ? SvgPicture.asset(
                                          'assets/a1_itinerary_page_54.svg',
                                          width: 20.w,
                                          height: 20.h,
                                          colorFilter: const ColorFilter.mode(
                                              AppColors.textPrimary,
                                              BlendMode.srcIn),
                                        )
                                      : null,
                                ),
                              ),
                            SizedBox(width: 10.w),
                            if (flight.airline != null)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Willow golf november unif'.tr(),
                                      style: AppTextStyles.bodyXSMedium
                                          .copyWith(color: AppColors.gray300),
                                    ),
                                    Text(
                                      flight.airline!,
                                      style: AppTextStyles.bodySMedium.copyWith(
                                          color: AppColors.textPrimary),
                                    ),
                                  ],
                                ),
                              ),
                            if (flight.type != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Uniform birch ivory q'.tr(),
                                    style: AppTextStyles.bodyXSMedium
                                        .copyWith(color: AppColors.gray300),
                                  ),
                                  Text(
                                    flight.type!,
                                    style: AppTextStyles.bodySMedium
                                        .copyWith(color: AppColors.textPrimary),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              flight.fromCode,
                              style: AppTextStyles.headlineMedium.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w400,
                                fontSize: 28.sp,
                                height: 34 / 28,
                              ),
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: SafeDottedLine(
                                      lineThickness: 1.h,
                                      dashLength: 6.w,
                                      dashColor: AppColors.borderLight100,
                                      dashGapLength: 4.w,
                                      dashRadius: 64.r,
                                      lineLength: 38.w,
                                      alignment: WrapAlignment.end,
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.all(6.r),
                                    decoration: BoxDecoration(
                                        color: AppColors.black,
                                        shape: BoxShape.circle),
                                    alignment: Alignment.center,
                                    child: SvgPicture.asset(
                                        'assets/a1_itinerary_page_54.svg',
                                        width: 20.w,
                                        height: 20.h),
                                  ),
                                  Expanded(
                                    child: SafeDottedLine(
                                      lineThickness: 1.h,
                                      dashLength: 6.w,
                                      dashColor: AppColors.borderLight100,
                                      dashGapLength: 4.w,
                                      dashRadius: 64.r,
                                      lineLength: 38.w,
                                      alignment: WrapAlignment.start,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              flight.toCode,
                              style: AppTextStyles.headlineMedium.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w400,
                                fontSize: 28.sp,
                                height: 34 / 28,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TicketLocation(
                                name: flight.fromName,
                                time: flight.fromTime,
                                alignment: CrossAxisAlignment.start,
                              ),
                            ),
                            Expanded(
                              child: TicketLocation(
                                name: flight.toName,
                                time: flight.toTime,
                                alignment: CrossAxisAlignment.end,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 7.h,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 26.w),
                    child: SafeDottedLine(
                      lineThickness: 2.h,
                      dashLength: 12.w,
                      dashColor: AppColors.borderLight100,
                      dashGapLength: 8.w,
                      dashRadius: 64.r,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                    child: SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.start,
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          if (flight.duration != null)
                            TicketChip(
                                icon: 'assets/a1_industry_page_47.svg',
                                label: flight.duration!),
                          if (flight.eticketRef != null)
                            TicketChip(
                                icon: 'assets/a1_industry_page_46.svg',
                                label: flight.eticketRef!),
                          TicketChip(
                            icon: 'assets/a1_industry_page_53.svg',
                            label: flight.oversizedBaggage ??
                                'Fern north umber echo lima sierra zulu g'.tr(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
          ExpansionTile(
            tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
            childrenPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            backgroundColor: AppColors.white,
            title: Text(
              'Xray elm maple topaz delta kilo '.tr(),
              style: AppTextStyles.bodySMedium
                  .copyWith(color: AppColors.textPrimary),
            ),
            collapsedBackgroundColor: AppColors.white,
            collapsedIconColor: AppColors.surfaceGeneralBlack,
            iconColor: AppColors.surfaceGeneralBlack,
            children: [
              Text(
                'Zulu grove olive vale foxtrot mik'.tr(),
                style:
                    AppTextStyles.bodyS.copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
        ],
      );
}
