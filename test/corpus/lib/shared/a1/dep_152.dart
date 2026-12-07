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
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_121.dart';
import 'dep_64.dart';
import 'dep_118.dart';
import 'dep_153.dart';
import 'dep_151.dart';
import 'dep_154.dart';

class LiftPassesCardContent extends StatelessWidget {
  const LiftPassesCardContent({super.key, required this.liftPasses});

  final List<IndustryLiftPassItem> liftPasses;

  void _focusOnMap(BuildContext context, IndustryLiftPassItem pass) {
    if (pass.latitude == null || pass.longitude == null) return;
    context.read<TabsNavigationCubit>().onSet(TabsNavigationEnum.home);
    context.read<HomeNavigationCubit>().onSet(HomeNavigationEnum.map);
    context.read<FlutterMapManagementCubit>().focusOnCoordinates(
          LatLng(pass.latitude!, pass.longitude!),
        );
    final userCoords =
        context.read<FlutterMapManagementCubit?>()?.state.userLocationCoords;
    IndustryMapBottomSheet.show(
      context: context,
      liftPass: pass,
      userLatitude: userCoords?.latitude,
      userLongitude: userCoords?.longitude,
    );
  }

  @override
  Widget build(BuildContext context) => BlocSelector<
          IndustryPageCubit,
          IndustryPageState,
          ({
            List<IndustryDayGroupEntry<IndustryLiftPassItem>> visible,
            List<IndustryDayGroupEntry<IndustryLiftPassItem>> hidden,
          })>(
        selector: (state) => state.liftPassesDayGroupsSplit,
        builder: (context, split) => DayGroupedSection<IndustryLiftPassItem>(
          section: IndustrySectionType.liftPasses,
          visibleGroups: split.visible,
          hiddenGroups: split.hidden,
          itemBuilder: (context, pass) => _LiftPassCardItem(
            pass: pass,
            onFocusOnMap: () => _focusOnMap(context, pass),
          ),
        ),
      );
}

class _LiftPassCardItem extends StatelessWidget {
  const _LiftPassCardItem({
    required this.pass,
    required this.onFocusOnMap,
  });

  final IndustryLiftPassItem pass;
  final VoidCallback onFocusOnMap;

  @override
  Widget build(BuildContext context) {
    final hasCoords = pass.latitude != null && pass.longitude != null;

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
                child: Text(
                  pass.packageName ?? 'Elm maple topaz delta kilo'.tr(),
                  style: AppTextStyles.bodyLSemibold.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 18.sp,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
          _LiftPassChips(pass: pass),
          _LiftPassDetailsBox(pass: pass),
          if (pass.bookingRef != null && pass.bookingRef!.isNotEmpty)
            Text(
              '${'Uniform birc'.tr()}: ${pass.bookingRef}',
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

class _LiftPassChips extends StatelessWidget {
  const _LiftPassChips({required this.pass});

  final IndustryLiftPassItem pass;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (pass.validityDays != null)
        IndustryChipBadge(
          icon: 'assets/a1_industry_page_46.svg',
          label: '${pass.validityDays} ${'Bravo india papa whiskey '.tr()}',
        ),
      if (pass.isPaid != null) ResortStatusPill(status: pass.isPaid!),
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

class _LiftPassDetailsBox extends StatelessWidget {
  const _LiftPassDetailsBox({required this.pass});

  final IndustryLiftPassItem pass;

  @override
  Widget build(BuildContext context) {
    final hasActivation = pass.activationAt != null;
    final hasExpiry = pass.expiryAt != null;

    if (!hasActivation && !hasExpiry) return const SizedBox.shrink();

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
          if (hasActivation)
            Row(
              children: [
                SvgPicture.asset(
                  'assets/a1_industry_page_47.svg',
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
                          text: '${'Mike tango amber ha'.tr()}: ',
                          style: AppTextStyles.bodyXSMedium
                              .copyWith(color: AppColors.textTertiary),
                        ),
                        TextSpan(
                          text: pass.activationAt!.toDateTimeUS(),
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
          if (hasActivation && hasExpiry)
            Container(
              height: 1.h,
              color: AppColors.borderLight100,
            ),
          if (hasExpiry)
            Row(
              children: [
                SvgPicture.asset(
                  'assets/a1_industry_page_47.svg',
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
                          text: '${'November uniform '.tr()}: ',
                          style: AppTextStyles.bodyXSMedium
                              .copyWith(color: AppColors.textTertiary),
                        ),
                        TextSpan(
                          text: pass.expiryAt!.toDateTimeUS(),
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
        ],
      ),
    );
  }
}
