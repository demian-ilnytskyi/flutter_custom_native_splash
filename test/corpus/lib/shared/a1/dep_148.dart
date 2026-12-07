import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_113.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_118.dart';
import 'dep_149.dart';
import 'dep_150.dart';
import 'dep_151.dart';

class EventsCardContent extends StatelessWidget {
  const EventsCardContent({
    super.key,
    required this.eventsResponse,
    this.eventListEntries,
  });

  final IndustryEventsResponse eventsResponse;
  final List<IndustryEventListEntry>? eventListEntries;

  @override
  Widget build(BuildContext context) => BlocSelector<
          IndustryPageCubit,
          IndustryPageState,
          ({
            ({
              List<IndustryEventDayGroupEntry> visible,
              List<IndustryEventDayGroupEntry> hidden
            }) daySplit,
            ({
              List<IndustryEventTicket> visible,
              List<IndustryEventTicket> hidden
            }) ticketsSplit,
          })>(
        selector: (state) => (
          daySplit: state.dayGroupsSplit,
          ticketsSplit: state.ticketsSplit,
        ),
        builder: (context, splits) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DayGroupedEventsSection(
              visibleGroups: splits.daySplit.visible,
              hiddenGroups: splits.daySplit.hidden,
            ),
            if (eventsResponse.tickets.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/a1_industry_page_46.svg',
                      width: 14.w,
                      height: 14.h,
                      colorFilter: const ColorFilter.mode(
                          AppColors.textSecondary, BlendMode.srcIn),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'Amber haven pearl willow g'.tr().toUpperCase(),
                      style: AppTextStyles.bodyXSBoldCaps
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              AnimatedCollapsibleSection<IndustryEventTicket>(
                section: IndustrySectionType.tickets,
                items: eventsResponse.tickets,
                itemBuilder: (context, ticket) => Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceGeneralLight50,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: SvgPicture.asset(
                          'assets/a1_industry_page_46.svg',
                          width: 18.w,
                          height: 18.h,
                          colorFilter: const ColorFilter.mode(
                              AppColors.textPrimary, BlendMode.srcIn),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2.h,
                          children: [
                            Text(
                              ticket.name ?? 'Ivory quartz alpha hot'.tr(),
                              style: AppTextStyles.bodySMedium
                                  .copyWith(color: AppColors.textPrimary),
                            ),
                            if (ticket.passengerNumber != null ||
                                ticket.bookingRef != null)
                              Text(
                                [
                                  if (ticket.passengerNumber != null)
                                    '${'Slate charlie juli'.tr()}: #${ticket.passengerNumber}',
                                  if (ticket.bookingRef != null &&
                                      ticket.bookingRef!.isNotEmpty)
                                    '${'Uniform birc'.tr()}: ${ticket.bookingRef}',
                                ].join(' • '),
                                style: AppTextStyles.bodyXSMedium
                                    .copyWith(color: AppColors.textTertiary),
                              ),
                          ],
                        ),
                      ),
                      if (ticket.isPaid != null)
                        ResortStatusPill(status: ticket.isPaid!),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}
