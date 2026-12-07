import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_137.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_168.dart';
import 'dep_171.dart';
import 'dep_140.dart';
import 'dep_142.dart';

class HotelTile extends StatelessWidget {
  const HotelTile({super.key, required this.hotel});

  final HotelModel hotel;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HotelHeader(hotel: hotel),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Juliet quebec xray e'.tr(),
                        style: AppTextStyles.bodyXSMedium
                            .copyWith(color: AppColors.gray300),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        hotel.roomType,
                        style: AppTextStyles.bodyLMedium
                            .copyWith(color: AppColors.textPrimary),
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          if (hotel.view != null)
                            Text(
                              hotel.view!,
                              style: AppTextStyles.bodySMedium
                                  .copyWith(color: AppColors.textTertiary),
                            ),
                          if (hotel.view != null && hotel.sleeps != null)
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6.w),
                              child: CircleAvatar(
                                  radius: 1.5.r,
                                  backgroundColor: AppColors.textTertiary),
                            ),
                          if (hotel.sleeps != null)
                            Text(
                              hotel.sleeps!,
                              style: AppTextStyles.bodySMedium
                                  .copyWith(color: AppColors.textTertiary),
                            ),
                        ],
                      ),
                      if (hotel.checkInDate != null ||
                          hotel.checkOutDate != null) ...[
                        SizedBox(height: 20.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'River bravo india papa w'
                                        .tr()
                                        .toUpperCase(),
                                    style: AppTextStyles.bodyXSSemibold
                                        .copyWith(color: AppColors.gray300),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    hotel.checkInDate ?? '',
                                    style: AppTextStyles.bodyLMedium
                                        .copyWith(color: AppColors.textPrimary),
                                  ),
                                  Text(
                                    hotel.checkInDetail ?? '',
                                    style: AppTextStyles.bodyXSMedium.copyWith(
                                        color: AppColors.textTertiary),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsetsGeometry.only(top: 16.h),
                              child: Row(
                                children: [
                                  SafeDottedLine(
                                    lineThickness: 1.h,
                                    dashLength: 6.w,
                                    dashColor: AppColors.borderLight100,
                                    dashGapLength: 4.w,
                                    dashRadius: 64.r,
                                    lineLength: 32.w,
                                    alignment: WrapAlignment.end,
                                  ),
                                  Container(
                                    padding: EdgeInsets.all(6.r),
                                    decoration: BoxDecoration(
                                        color: AppColors.black,
                                        shape: BoxShape.circle),
                                    alignment: Alignment.center,
                                    child: SvgPicture.asset(
                                        'assets/a1_itinerary_page_55.svg',
                                        width: 20.w,
                                        height: 20.h),
                                  ),
                                  SafeDottedLine(
                                    lineThickness: 1.h,
                                    dashLength: 6.w,
                                    dashColor: AppColors.borderLight100,
                                    dashGapLength: 4.w,
                                    dashRadius: 64.r,
                                    lineLength: 32.w,
                                    alignment: WrapAlignment.start,
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Juliet quebec xray elm ma'
                                        .tr()
                                        .toUpperCase(),
                                    style: AppTextStyles.bodyXSSemibold
                                        .copyWith(color: AppColors.gray300),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    hotel.checkOutDate ?? '',
                                    style: AppTextStyles.bodyLMedium
                                        .copyWith(color: AppColors.textPrimary),
                                    textAlign: TextAlign.end,
                                  ),
                                  Text(
                                    hotel.checkOutDetail ?? '',
                                    style: AppTextStyles.bodyXSMedium.copyWith(
                                        color: AppColors.textTertiary),
                                    textAlign: TextAlign.end,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (hotel.frontDeskHours != null) ...[
                        SizedBox(height: 20.h),
                        Text(
                          'Dune linen slate charlie juliet '.tr(),
                          style: AppTextStyles.bodyXSMedium
                              .copyWith(color: AppColors.gray300),
                        ),
                        Text(
                          hotel.frontDeskHours!,
                          style: AppTextStyles.bodySMedium
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                      if (hotel.phoneNumber != null) ...[
                        SizedBox(height: 16.h),
                        InkWell(
                          onTap: () => context
                              .read<UrlCubit>()
                              .openPhone(hotel.phoneNumber!),
                          borderRadius: BorderRadius.circular(6.r),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'India papa whiskey dune line'.tr(),
                                style: AppTextStyles.bodyXSMedium
                                    .copyWith(color: AppColors.gray300),
                              ),
                              Text(
                                hotel.phoneNumber!,
                                style: AppTextStyles.bodySMedium.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: 16.h),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 6.w,
                          runSpacing: 6.h,
                          children: [
                            if (hotel.duration != null)
                              TicketChip(
                                  icon: 'assets/a1_industry_page_47.svg',
                                  label: hotel.duration!),
                            if (hotel.boardType != null)
                              TicketChip(
                                  icon: 'assets/a1_itinerary_page_56.svg',
                                  label: hotel.boardType!),
                            if (hotel.bookingRef != null)
                              TicketChip(
                                  icon: 'assets/a1_industry_page_46.svg',
                                  label: hotel.bookingRef!),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          ExpansionTile(
            tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
            childrenPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r)),
            collapsedShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r)),
            backgroundColor: AppColors.white,
            collapsedBackgroundColor: AppColors.white,
            collapsedIconColor: AppColors.surfaceGeneralBlack,
            iconColor: AppColors.surfaceGeneralBlack,
            title: Text(
              'Xray elm maple topaz delta kilo '.tr(),
              style: AppTextStyles.bodySMedium
                  .copyWith(color: AppColors.textPrimary),
            ),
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

class _HotelHeader extends StatelessWidget {
  const _HotelHeader({required this.hotel});

  final HotelModel hotel;

  @override
  Widget build(BuildContext context) {
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Padding(
        padding: hotel.image == null ? EdgeInsets.zero : EdgeInsets.all(12.r),
        child: Row(
          children: [
            if (hotel.logo == null)
              CircleAvatar(
                radius: 26.r,
                backgroundColor: AppColors.gray50,
                child: SvgPicture.asset(
                  'assets/a1_itinerary_page_55.svg',
                  width: 24.w,
                  height: 24.h,
                  colorFilter: const ColorFilter.mode(
                      AppColors.textPrimary, BlendMode.srcIn),
                ),
              )
            else
              NetworkImageWidget(
                imageUrl: hotel.logo,
                fit: BoxFit.cover,
                width: 52.r,
                height: 52.r,
                imageBuilder: ({
                  required context,
                  required imageProvider,
                  required isLoading,
                  required isError,
                }) =>
                    CircleAvatar(
                  backgroundImage: isError ? null : imageProvider,
                  radius: 26.r,
                  backgroundColor:
                      isError ? AppColors.gray50 : Colors.transparent,
                  child: isError
                      ? SvgPicture.asset(
                          'assets/a1_itinerary_page_55.svg',
                          width: 24.w,
                          height: 24.h,
                          colorFilter: const ColorFilter.mode(
                              AppColors.textPrimary, BlendMode.srcIn),
                        )
                      : null,
                ),
              ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Golf november uniform'.tr(),
                    style: AppTextStyles.bodyXSMedium
                        .copyWith(color: AppColors.gray300),
                  ),
                  Text(
                    hotel.name,
                    style: AppTextStyles.bodySMedium
                        .copyWith(color: AppColors.textPrimary),
                  ),
                  if (hotel.address != null)
                    Text(
                      hotel.address!,
                      style: AppTextStyles.bodyXSMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (hotel.image == null) {
      return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: card);
    }

    return ClipRRect(
      borderRadius: BorderRadiusGeometry.circular(12.r),
      child: NetworkImageWidget(
        imageUrl: hotel.image,
        borderRadius: 12.r,
        imageBuilder: (
                {required context,
                required imageProvider,
                required isLoading,
                required isError}) =>
            Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: isError
                  ? const AssetImage('assets/a1_itinerary_page_57.png')
                  : imageProvider,
              fit: BoxFit.cover,
            ),
          ),
          padding: EdgeInsets.fromLTRB(4.w, 118.h, 4.w, 4.h),
          child: card,
        ),
      ),
    );
  }
}
