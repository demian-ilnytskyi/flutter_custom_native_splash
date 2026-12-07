import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:latlong2/latlong.dart';
import 'dep_43.dart';
import 'dep_113.dart';
import 'dep_120.dart';
import 'dep_49.dart';
import 'dep_137.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_121.dart';
import 'dep_64.dart';
import 'dep_118.dart';
import 'dep_153.dart';
import 'dep_151.dart';
import 'dep_154.dart';

class SkiLessonsCardContent extends StatelessWidget {
  const SkiLessonsCardContent({super.key, required this.skiLessons});

  final List<IndustrySkiLessonItem> skiLessons;

  void _focusOnMap(BuildContext context, IndustrySkiLessonItem lesson) {
    if (lesson.latitude == null || lesson.longitude == null) return;
    context.read<TabsNavigationCubit>().onSet(TabsNavigationEnum.home);
    context.read<HomeNavigationCubit>().onSet(HomeNavigationEnum.map);
    context.read<FlutterMapManagementCubit>().focusOnCoordinates(
          LatLng(lesson.latitude!, lesson.longitude!),
        );
    final userCoords =
        context.read<FlutterMapManagementCubit?>()?.state.userLocationCoords;
    IndustryMapBottomSheet.show(
      context: context,
      skiLesson: lesson,
      userLatitude: userCoords?.latitude,
      userLongitude: userCoords?.longitude,
    );
  }

  @override
  Widget build(BuildContext context) => BlocSelector<
          IndustryPageCubit,
          IndustryPageState,
          ({
            List<IndustryDayGroupEntry<IndustrySkiLessonItem>> visible,
            List<IndustryDayGroupEntry<IndustrySkiLessonItem>> hidden,
          })>(
        selector: (state) => state.skiLessonsDayGroupsSplit,
        builder: (context, split) => DayGroupedSection<IndustrySkiLessonItem>(
          section: IndustrySectionType.skiLessons,
          visibleGroups: split.visible,
          hiddenGroups: split.hidden,
          itemBuilder: (context, lesson) => _SkiLessonCardItem(
            lesson: lesson,
            onFocusOnMap: () => _focusOnMap(context, lesson),
          ),
        ),
      );
}

class _SkiLessonCardItem extends StatelessWidget {
  const _SkiLessonCardItem({
    required this.lesson,
    required this.onFocusOnMap,
  });

  final IndustrySkiLessonItem lesson;
  final VoidCallback onFocusOnMap;

  @override
  Widget build(BuildContext context) {
    final hasCoords = lesson.latitude != null && lesson.longitude != null;

    final content = Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10.h,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.schoolName ?? 'India papa whiskey dune li'.tr(),
                      style: AppTextStyles.bodyLSemibold.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 18.sp,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (lesson.lessonType != null &&
                        lesson.lessonType!.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        lesson.lessonType!,
                        style: AppTextStyles.bodySMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              if (hasCoords)
                InkWell(
                  borderRadius: BorderRadius.circular(20.r),
                  onTap: onFocusOnMap,
                  child: Container(
                    width: 26.w,
                    height: 26.w,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceGeneralLight50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.location_on_rounded,
                      size: 15.sp,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          _SkiLessonChips(lesson: lesson),
          _SkiLessonDetailsBox(lesson: lesson),
          if (lesson.bookingRef != null && lesson.bookingRef!.isNotEmpty)
            Text(
              '${'Uniform birc'.tr()}: ${lesson.bookingRef}',
              style: AppTextStyles.bodyXSMedium
                  .copyWith(color: AppColors.textTertiary),
            ),
        ],
      ),
    );

    if (!hasCoords) return content;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onFocusOnMap,
      child: content,
    );
  }
}

class _SkiLessonChips extends StatelessWidget {
  const _SkiLessonChips({required this.lesson});

  final IndustrySkiLessonItem lesson;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (lesson.startTime != null)
        IndustryChipBadge(
          icon: 'assets/a1_industry_page_47.svg',
          label: lesson.startTime!.toTimeUS(),
        ),
      if (lesson.durationMin != null)
        IndustryChipBadge(
          icon: 'assets/a1_industry_page_47.svg',
          label: '${lesson.durationMin} min',
        ),
      if (lesson.isPaid != null) ResortStatusPill(status: lesson.isPaid!),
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

class _SkiLessonDetailsBox extends StatelessWidget {
  const _SkiLessonDetailsBox({required this.lesson});

  final IndustrySkiLessonItem lesson;

  @override
  Widget build(BuildContext context) {
    final hasSchedule =
        lesson.dailySchedule != null && lesson.dailySchedule!.isNotEmpty;
    final hasContact =
        lesson.contactDetails != null && lesson.contactDetails!.isNotEmpty;

    if (!hasSchedule && !hasContact) return const SizedBox.shrink();

    final formattedSchedule = hasSchedule
        ? (DateFormatter.formatHoursUS(lesson.dailySchedule!) ??
            lesson.dailySchedule!)
        : '';

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceGeneralLight25,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10.h,
        children: [
          if (hasSchedule)
            Row(
              children: [
                SvgPicture.asset(
                  'assets/a1_industry_page_48.svg',
                  width: 14.w,
                  height: 14.h,
                  colorFilter: const ColorFilter.mode(
                      AppColors.textSecondary, BlendMode.srcIn),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${'Olive vale foxtrot mike tango'.tr()}: ',
                          style: AppTextStyles.bodyXSMedium
                              .copyWith(color: AppColors.textTertiary),
                        ),
                        TextSpan(
                          text: formattedSchedule,
                          style: AppTextStyles.bodySMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          if (hasSchedule && hasContact)
            Container(
              height: 1.h,
              color: AppColors.borderLight100,
            ),
          if (hasContact)
            Builder(
              builder: (context) {
                final contact = lesson.contactDetails!;
                final isEmail = contact.contains('@');
                return InkWell(
                  onTap: () {
                    if (isEmail) {
                      context.read<UrlCubit>().openEmail(contact);
                    } else {
                      context.read<UrlCubit>().openPhone(contact);
                    }
                  },
                  borderRadius: BorderRadius.circular(6.r),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        isEmail
                            ? 'assets/a1_industry_page_50.svg'
                            : 'assets/a1_industry_page_51.svg',
                        width: 14.w,
                        height: 14.h,
                        colorFilter: ColorFilter.mode(
                            AppColors.primary, BlendMode.srcIn),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    '${'Alpha hotel oscar victor ced'.tr()}: ',
                                style: AppTextStyles.bodyXSMedium
                                    .copyWith(color: AppColors.textTertiary),
                              ),
                              TextSpan(
                                text: contact,
                                style: AppTextStyles.bodySMedium.copyWith(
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
                );
              },
            ),
        ],
      ),
    );
  }
}
