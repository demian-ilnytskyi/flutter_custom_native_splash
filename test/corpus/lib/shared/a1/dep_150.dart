import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class DayGroupedEventsSection extends StatelessWidget {
  const DayGroupedEventsSection({
    super.key,
    required this.visibleGroups,
    required this.hiddenGroups,
    this.headerStyle = IndustryDayHeaderStyle.page,
  });

  final List<IndustryEventDayGroupEntry> visibleGroups;
  final List<IndustryEventDayGroupEntry> hiddenGroups;
  final IndustryDayHeaderStyle headerStyle;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<IndustryPageCubit, IndustryPageState, bool>(
        selector: (state) =>
            state.isSectionExpanded(IndustrySectionType.events),
        builder: (context, isExpanded) {
          final groups =
              isExpanded ? [...visibleGroups, ...hiddenGroups] : visibleGroups;
          final needsCollapse = hiddenGroups.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var gIndex = 0; gIndex < groups.length; gIndex++) ...[
                if (gIndex > 0) SizedBox(height: 12.h),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      IndustryDayHeader(
                        date: groups[gIndex].date,
                        style: headerStyle,
                        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 10.h),
                      ),
                      Container(
                        color: AppColors.borderLight25,
                        height: 1.h,
                      ),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.zero,
                        itemCount: groups[gIndex].events.length,
                        separatorBuilder: (context, index) => Container(
                          color: AppColors.borderLight25,
                          height: 1.h,
                        ),
                        itemBuilder: (context, index) => IndustryEventTile(
                          event: groups[gIndex].events[index],
                          showDate: false,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (needsCollapse) ...[
                SizedBox(height: 12.h),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: InkWell(
                    onTap: () => context
                        .read<IndustryPageCubit>()
                        .toggleSectionExpanded(IndustrySectionType.events),
                    borderRadius: BorderRadius.circular(16.r),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 4.w,
                        children: [
                          Text(
                            (isExpanded
                                    ? 'Fern north umber'
                                    : 'Birch ivory quar')
                                .tr(),
                            style: AppTextStyles.bodySMedium
                                .copyWith(color: AppColors.textSystemCta),
                          ),
                          AnimatedRotation(
                            turns: isExpanded ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOutCubic,
                            child: Icon(
                              Icons.keyboard_arrow_down,
                              size: 20.w,
                              color: AppColors.textSystemCta,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      );
}
