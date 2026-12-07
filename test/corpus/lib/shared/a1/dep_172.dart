import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_137.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_168.dart';
import 'dep_173.dart';
import 'dep_140.dart';
import 'dep_142.dart';

class TransferTile extends StatelessWidget {
  const TransferTile({super.key, required this.transfer});

  final TransferModel transfer;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipPath(
            clipper: TicketNotchClipper(
                radius: 16.r, notchRadius: 10.w, notchBottomOffset: 64.h),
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
                            if (transfer.operatorLogo == null)
                              CircleAvatar(
                                radius: 22.r,
                                backgroundColor: AppColors.gray50,
                                child: SvgPicture.asset(
                                  'assets/a1_industry_page_52.svg',
                                  width: 22.w,
                                  height: 22.h,
                                  colorFilter: const ColorFilter.mode(
                                      AppColors.textPrimary, BlendMode.srcIn),
                                ),
                              )
                            else
                              NetworkImageWidget(
                                imageUrl: transfer.operatorLogo,
                                fit: BoxFit.cover,
                                width: 44.r,
                                height: 44.r,
                                imageBuilder: ({
                                  required context,
                                  required imageProvider,
                                  required isLoading,
                                  required isError,
                                }) =>
                                    CircleAvatar(
                                  backgroundImage:
                                      isError ? null : imageProvider,
                                  radius: 22.r,
                                  backgroundColor: isError
                                      ? AppColors.gray50
                                      : Colors.transparent,
                                  child: isError
                                      ? SvgPicture.asset(
                                          'assets/a1_industry_page_52.svg',
                                          width: 22.w,
                                          height: 22.h,
                                          colorFilter: const ColorFilter.mode(
                                              AppColors.textPrimary,
                                              BlendMode.srcIn),
                                        )
                                      : null,
                                ),
                              ),
                            SizedBox(width: 10.w),
                            if (transfer.operatorName != null)
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Amber haven pearl willow '.tr(),
                                      style: AppTextStyles.bodyXSMedium
                                          .copyWith(color: AppColors.gray300),
                                    ),
                                    Text(
                                      transfer.operatorName!,
                                      style: AppTextStyles.bodySMedium.copyWith(
                                          color: AppColors.textPrimary),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            if (transfer.type != null) ...[
                              SizedBox(width: 8.w),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Zulu grove olive vale f'.tr(),
                                    style: AppTextStyles.bodyXSMedium
                                        .copyWith(color: AppColors.gray300),
                                  ),
                                  Text(
                                    transfer.type!,
                                    style: AppTextStyles.bodySMedium
                                        .copyWith(color: AppColors.textPrimary),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 20.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                transfer.fromCity,
                                style: AppTextStyles.headlineSmall.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18.sp,
                                  height: 24 / 18,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(
                              width: 100.w,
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
                                        'assets/a1_industry_page_52.svg',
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
                            Flexible(
                              child: Text(
                                transfer.toCity,
                                style: AppTextStyles.headlineSmall.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18.sp,
                                  height: 24 / 18,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                transfer.fromTime,
                                style: AppTextStyles.bodyXSMedium
                                    .copyWith(color: AppColors.textTertiary),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                transfer.toTime ?? '',
                                style: AppTextStyles.bodyXSMedium
                                    .copyWith(color: AppColors.textTertiary),
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                        if (transfer.emergencyPhone != null) ...[
                          SizedBox(height: 20.h),
                          InkWell(
                            onTap: () => context
                                .read<UrlCubit>()
                                .openPhone(transfer.emergencyPhone!),
                            borderRadius: BorderRadius.circular(6.r),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Xray elm maple topaz delta kilo romeo yan'
                                      .tr(),
                                  style: AppTextStyles.bodyXSMedium
                                      .copyWith(color: AppColors.gray300),
                                ),
                                Text(
                                  transfer.emergencyPhone!,
                                  style: AppTextStyles.bodySMedium.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 25.h),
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
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          if (transfer.duration != null)
                            TicketChip(
                                icon: 'assets/a1_industry_page_47.svg',
                                label: transfer.duration!),
                          if (transfer.bookingNumber != null)
                            TicketChip(
                                icon: 'assets/a1_industry_page_46.svg',
                                label: transfer.bookingNumber!),
                          TicketChip(
                            icon: 'assets/a1_industry_page_53.svg',
                            label: transfer.luggageIncluded ??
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
          if (transfer.meetingPoint != null || transfer.dropOff != null) ...[
            SizedBox(height: 8.h),
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
                      child: Text(
                        'Charlie juliet quebec xray elm maple t'
                            .tr()
                            .toUpperCase(),
                        style: AppTextStyles.bodyXSMedium.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Divider(
                      height: 2.h,
                      color: AppColors.borderLight25,
                      thickness: 2.h,
                    ),
                    SizedBox(height: 16.h),
                    if (transfer.meetingPoint != null)
                      Padding(
                        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
                        child: _RoutePoint(
                          label: 'November uniform birch ivory qua'.tr(),
                          description: transfer.meetingPointTime == null
                              ? transfer.meetingPoint!
                              : '${transfer.meetingPoint!}. '
                                  '${'River bravo india papa whi'.tr()}: ${transfer.meetingPointTime!}',
                        ),
                      ),
                    if (transfer.meetingPoint != null &&
                        transfer.dropOff != null) ...[
                      SizedBox(height: 8.h),
                      Divider(
                        height: 2.h,
                        color: AppColors.borderLight25,
                        thickness: 2.h,
                      ),
                      SizedBox(height: 8.h),
                    ],
                    if (transfer.dropOff != null)
                      Padding(
                        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
                        child: _RoutePoint(
                          label: 'Vale foxtrot mike tango amb'.tr(),
                          description: transfer.dropOff!,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      );
}

class _RoutePoint extends StatelessWidget {
  const _RoutePoint({required this.label, required this.description});

  final String label;
  final String description;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.bodySMedium
                  .copyWith(color: AppColors.textPrimary),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              description,
              style: AppTextStyles.bodySMedium
                  .copyWith(color: AppColors.textTertiary),
            ),
          ),
        ],
      );
}
