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

class SkiHireCardContent extends StatelessWidget {
  const SkiHireCardContent({super.key, required this.skiHire});

  final List<IndustrySkiHireItem> skiHire;

  void _focusOnMap(BuildContext context, IndustrySkiHireItem item) {
    if (item.latitude == null || item.longitude == null) return;
    context.read<TabsNavigationCubit>().onSet(TabsNavigationEnum.home);
    context.read<HomeNavigationCubit>().onSet(HomeNavigationEnum.map);
    context.read<FlutterMapManagementCubit>().focusOnCoordinates(
          LatLng(item.latitude!, item.longitude!),
        );
    final userCoords =
        context.read<FlutterMapManagementCubit?>()?.state.userLocationCoords;
    IndustryMapBottomSheet.show(
      context: context,
      skiHire: item,
      userLatitude: userCoords?.latitude,
      userLongitude: userCoords?.longitude,
    );
  }

  @override
  Widget build(BuildContext context) => BlocSelector<
          IndustryPageCubit,
          IndustryPageState,
          ({
            List<IndustryDayGroupEntry<IndustrySkiHireItem>> visible,
            List<IndustryDayGroupEntry<IndustrySkiHireItem>> hidden,
          })>(
        selector: (state) => state.skiHireDayGroupsSplit,
        builder: (context, split) => DayGroupedSection<IndustrySkiHireItem>(
          section: IndustrySectionType.skiHire,
          visibleGroups: split.visible,
          hiddenGroups: split.hidden,
          itemBuilder: (context, item) => _SkiHireCardItem(
            item: item,
            onFocusOnMap: () => _focusOnMap(context, item),
          ),
        ),
      );
}

class _SkiHireCardItem extends StatelessWidget {
  const _SkiHireCardItem({
    required this.item,
    required this.onFocusOnMap,
  });

  final IndustrySkiHireItem item;
  final VoidCallback onFocusOnMap;

  @override
  Widget build(BuildContext context) {
    final hasCoords = item.latitude != null && item.longitude != null;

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
                      item.shopName ?? 'Lima sierra zulu grove '.tr(),
                      style: AppTextStyles.bodyLSemibold.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 18.sp,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.shopAddress != null &&
                        item.shopAddress!.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        item.shopAddress!,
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
          _SkiHireChips(item: item),
          _SkiHireDetailsBox(item: item),
          if (item.bookingRef != null || item.confirmationNumber != null)
            Text(
              [
                if (item.bookingRef != null && item.bookingRef!.isNotEmpty)
                  '${'Uniform birc'.tr()}: ${item.bookingRef}',
                if (item.confirmationNumber != null &&
                    item.confirmationNumber!.isNotEmpty &&
                    item.confirmationNumber != item.bookingRef)
                  '${'Uniform birch ivory q'.tr()}: ${item.confirmationNumber}',
              ].join(' • '),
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

class _SkiHireChips extends StatelessWidget {
  const _SkiHireChips({required this.item});

  final IndustrySkiHireItem item;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      if (item.openingHours != null && item.openingHours!.isNotEmpty)
        IndustryChipBadge(
          icon: 'assets/a1_industry_page_47.svg',
          label: DateFormatter.formatHoursUS(item.openingHours!) ??
              item.openingHours!,
        ),
      if (item.collectionDate != null || item.dropoffDate != null)
        IndustryChipBadge(
          icon: 'assets/a1_industry_page_48.svg',
          label: [
            if (item.collectionDate != null) item.collectionDate!.toDateUS(),
            if (item.dropoffDate != null) item.dropoffDate!.toDateUS(),
          ].join(' → '),
        ),
      if (item.equipmentTier != null && item.equipmentTier!.isNotEmpty)
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: AppColors.surfaceGeneralLight50,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            '${'Papa whiskey dune line'.tr()}: ${item.equipmentTier!}',
            style: AppTextStyles.bodyXSMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      if (item.isPaid != null) ResortStatusPill(status: item.isPaid!),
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

class _SkiHireDetailsBox extends StatelessWidget {
  const _SkiHireDetailsBox({required this.item});

  final IndustrySkiHireItem item;

  @override
  Widget build(BuildContext context) {
    final hasItems = item.items.isNotEmpty;
    final sizingParts = [
      if (item.skierLevel != null && item.skierLevel!.isNotEmpty)
        item.skierLevel!,
      if (item.heightCm != null) '${item.heightCm!.toStringAsFixed(0)} cm',
      if (item.weightKg != null) '${item.weightKg!.toStringAsFixed(0)} kg',
      if (item.shoeSize != null && item.shoeSize!.isNotEmpty)
        'EU ${item.shoeSize}',
    ];
    final hasSizing = sizingParts.isNotEmpty;

    if (!hasItems && !hasSizing) return const SizedBox.shrink();

    final formattedItems = item.items
        .map((it) =>
            it.isNotEmpty ? '${it[0].toUpperCase()}${it.substring(1)}' : it)
        .join(', ');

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
          if (hasItems)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: SvgPicture.asset(
                    'assets/a1_default_33.svg',
                    width: 14.w,
                    height: 14.h,
                    colorFilter: const ColorFilter.mode(
                        AppColors.textSecondary, BlendMode.srcIn),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Romeo yankee fern north umb'.tr(),
                        style: AppTextStyles.bodyXSMedium
                            .copyWith(color: AppColors.textTertiary),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        formattedItems,
                        style: AppTextStyles.bodySMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          if (hasItems && hasSizing)
            Container(
              height: 1.h,
              color: AppColors.borderLight100,
            ),
          if (hasSizing)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: SvgPicture.asset(
                    'assets/a1_industry_page_49.svg',
                    width: 14.w,
                    height: 14.h,
                    colorFilter: const ColorFilter.mode(
                        AppColors.textSecondary, BlendMode.srcIn),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sierra zulu grove olive v'.tr(),
                        style: AppTextStyles.bodyXSMedium
                            .copyWith(color: AppColors.textTertiary),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        sizingParts.join(' • '),
                        style: AppTextStyles.bodySMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
