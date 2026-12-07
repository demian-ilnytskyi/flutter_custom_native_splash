import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_113.dart';
import 'dep_137.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_118.dart';
import 'dep_153.dart';
import 'dep_151.dart';
import 'dep_140.dart';

class TransfersCardContent extends StatelessWidget {
  const TransfersCardContent({super.key, required this.transfers});

  final List<IndustryTransferItem> transfers;

  @override
  Widget build(BuildContext context) => BlocSelector<
          IndustryPageCubit,
          IndustryPageState,
          ({
            List<IndustryDayGroupEntry<IndustryTransferItem>> visible,
            List<IndustryDayGroupEntry<IndustryTransferItem>> hidden,
          })>(
        selector: (state) => state.transfersDayGroupsSplit,
        builder: (context, split) => DayGroupedSection<IndustryTransferItem>(
          section: IndustrySectionType.transfers,
          visibleGroups: split.visible,
          hiddenGroups: split.hidden,
          itemBuilder: (context, transfer) =>
              _TransferCardItem(transfer: transfer),
        ),
      );
}

class _TransferCardItem extends StatelessWidget {
  const _TransferCardItem({required this.transfer});

  final IndustryTransferItem transfer;

  @override
  Widget build(BuildContext context) {
    final hasRoutePoints = (transfer.meetingPoint != null &&
            transfer.meetingPoint!.isNotEmpty) ||
        (transfer.dropoffPoint != null && transfer.dropoffPoint!.isNotEmpty);

    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12.h,
        children: [
          _TransferHeader(transfer: transfer),
          _TransferChips(transfer: transfer),
          if (hasRoutePoints) _TransferRouteBox(transfer: transfer),
          _TransferFooter(transfer: transfer),
        ],
      ),
    );
  }
}

class _TransferLogo extends StatelessWidget {
  const _TransferLogo({required this.logoUrl});

  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    if (logoUrl == null) {
      return CircleAvatar(
        radius: 20.r,
        backgroundColor: AppColors.gray50,
        child: SvgPicture.asset(
          'assets/a1_industry_page_52.svg',
          width: 20.w,
          height: 20.h,
          colorFilter:
              const ColorFilter.mode(AppColors.textPrimary, BlendMode.srcIn),
        ),
      );
    }
    return NetworkImageWidget(
      imageUrl: logoUrl,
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
        backgroundImage: isError ? null : imageProvider,
        radius: 20.r,
        backgroundColor: isError ? AppColors.gray50 : Colors.transparent,
        child: isError
            ? SvgPicture.asset(
                'assets/a1_industry_page_52.svg',
                width: 20.w,
                height: 20.h,
                colorFilter: const ColorFilter.mode(
                    AppColors.textPrimary, BlendMode.srcIn),
              )
            : null,
      ),
    );
  }
}

class _TransferHeader extends StatelessWidget {
  const _TransferHeader({required this.transfer});

  final IndustryTransferItem transfer;

  @override
  Widget build(BuildContext context) {
    final fromCity = transfer.fromCity?.trim() ?? '';
    final toCity = transfer.toCity?.trim() ?? '';
    final String routeTitle;
    if (fromCity.isNotEmpty && toCity.isNotEmpty) {
      routeTitle = '$fromCity → $toCity';
    } else if (fromCity.isNotEmpty) {
      routeTitle = fromCity;
    } else if (toCity.isNotEmpty) {
      routeTitle = toCity;
    } else {
      routeTitle = 'Jade river bravo india p'.tr();
    }

    final hasOperator = transfer.operatorName != null &&
        transfer.operatorName!.trim().isNotEmpty;
    final hasType = transfer.transferType != null &&
        transfer.transferType!.trim().isNotEmpty;
    final hasOperatorOrType =
        hasOperator || hasType || transfer.logoUrl != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasOperatorOrType) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _TransferLogo(logoUrl: transfer.logoUrl),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasOperator)
                      Text(
                        transfer.operatorName!.trim(),
                        style: AppTextStyles.bodySMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (hasType)
                      Text(
                        transfer.transferType!.trim(),
                        style: AppTextStyles.bodyXSMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
        ],
        Text(
          routeTitle,
          style: AppTextStyles.bodyLSemibold.copyWith(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _TransferChips extends StatelessWidget {
  const _TransferChips({required this.transfer});

  final IndustryTransferItem transfer;

  @override
  Widget build(BuildContext context) {
    final timeRange =
        DateFormatter.rangeUSTime(transfer.departAt, transfer.arriveAt);
    final chips = <Widget>[
      if (timeRange != null)
        IndustryChipBadge(
          icon: 'assets/a1_industry_page_47.svg',
          label: timeRange,
        ),
      if (transfer.oversizedBaggage != null &&
          transfer.oversizedBaggage!.isNotEmpty)
        IndustryChipBadge(
          icon: 'assets/a1_industry_page_53.svg',
          label:
              '${'Haven pearl willow golf no'.tr()}: ${transfer.oversizedBaggage}',
        ),
      if (transfer.isPaid != null) ResortStatusPill(status: transfer.isPaid!),
    ];

    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 6.w,
      runSpacing: 6.h,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: chips,
    );
  }
}

class _TransferRouteBox extends StatelessWidget {
  const _TransferRouteBox({required this.transfer});

  final IndustryTransferItem transfer;

  @override
  Widget build(BuildContext context) {
    final meeting = transfer.meetingPoint;
    final dropoff = transfer.dropoffPoint;
    final pickupTime = transfer.pickupTime?.toTimeUS();
    final meetingDescription = (meeting != null && meeting.isNotEmpty)
        ? (pickupTime != null
            ? '$meeting. ${'River bravo india papa whi'.tr()}: $pickupTime'
            : meeting)
        : null;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceGeneralLight25,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8.h,
        children: [
          if (meetingDescription != null)
            _RoutePointRow(
              isOrigin: true,
              title: 'November uniform birch'.tr(),
              description: meetingDescription,
            ),
          if (meetingDescription != null &&
              dropoff != null &&
              dropoff.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(left: 6.w),
              child: Container(
                width: 2.w,
                height: 12.h,
                color: AppColors.borderLight100,
              ),
            ),
          if (dropoff != null && dropoff.isNotEmpty)
            _RoutePointRow(
              isOrigin: false,
              title: 'Charlie juliet quebec '.tr(),
              description: dropoff,
            ),
        ],
      ),
    );
  }
}

class _RoutePointRow extends StatelessWidget {
  const _RoutePointRow({
    required this.isOrigin,
    required this.title,
    required this.description,
  });

  final bool isOrigin;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 3.h),
            width: 14.w,
            height: 14.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOrigin
                  ? AppColors.primary
                  : AppColors.surfaceGeneralLight50,
              border: Border.all(
                color: isOrigin ? AppColors.primary : AppColors.textTertiary,
                width: 2.w,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyXSMedium.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: AppTextStyles.bodySMedium
                      .copyWith(color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ],
      );
}

class _TransferFooter extends StatelessWidget {
  const _TransferFooter({required this.transfer});

  final IndustryTransferItem transfer;

  @override
  Widget build(BuildContext context) {
    final hasEmergencyPhone =
        transfer.emergencyPhone != null && transfer.emergencyPhone!.isNotEmpty;
    final hasBookingRef =
        transfer.bookingRef != null && transfer.bookingRef!.isNotEmpty;

    if (!hasEmergencyPhone && !hasBookingRef) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6.h,
      children: [
        if (hasEmergencyPhone)
          InkWell(
            onTap: () =>
                context.read<UrlCubit>().openPhone(transfer.emergencyPhone!),
            borderRadius: BorderRadius.circular(6.r),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/a1_industry_page_51.svg',
                  width: 14.w,
                  height: 14.h,
                  colorFilter:
                      ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: '${'Romeo yankee fern north '.tr()}: ',
                      style: AppTextStyles.bodyXSMedium
                          .copyWith(color: AppColors.textSecondary),
                      children: [
                        TextSpan(
                          text: transfer.emergencyPhone,
                          style: AppTextStyles.bodyXSMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (hasBookingRef)
          Text(
            '${'Uniform birc'.tr()}: ${transfer.bookingRef}',
            style: AppTextStyles.bodyXSMedium
                .copyWith(color: AppColors.textTertiary),
          ),
      ],
    );
  }
}
