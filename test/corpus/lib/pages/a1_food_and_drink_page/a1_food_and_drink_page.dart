import 'dart:math' show max;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:formz/formz.dart';
import 'package:latlong2/latlong.dart';
import '../../shared/a1/dep_43.dart';
import '../../shared/a1/dep_44.dart';
import '../../shared/a1/dep_49.dart';
import '../../shared/a1/dep_58.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_64.dart';
import '../../shared/a1/dep_135.dart';
import '../../shared/a1/dep_136.dart';
import '../../shared/a1/dep_141.dart';
import '../../shared/a1/dep_110.dart';
import '../../shared/a1/dep_143.dart';
import '../../shared/a1/dep_146.dart';

enum _FoodAndDrinkTab {
  bars,
  restaurants,
  onitem2,
}

class FoodAndDrinkPage extends StatelessWidget {
  const FoodAndDrinkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final topSafeArea = MediaQuery.viewPaddingOf(context).top;
    return BackgroundWidget(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          top: false,
          bottom: false,
          child: DefaultTabController(
            length: _FoodAndDrinkTab.values.length,
            child: NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _TabBarHeaderDelegate(
                    topSafeArea: topSafeArea,
                    child: PillTabBar(
                      tabLabels: _FoodAndDrinkTab.values
                          .map((v) => 'foodAndDrink.tabs.${v.name}'.tr())
                          .toList(),
                    ),
                  ),
                ),
              ],
              body: TabBarView(
                children: [
                  for (final tab in _FoodAndDrinkTab.values)
                    _VenueList(tab: tab),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VenueList extends StatelessWidget {
  const _VenueList({required this.tab});

  final _FoodAndDrinkTab tab;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<GpsPositionCubit, GpsPositionState, Position?>(
        selector: (state) => state.userLocation,
        builder: (context, userLocation) => BlocBuilder<VenueCubit, VenueState>(
          builder: (context, state) {
            if (state.status == FormzSubmissionStatus.inProgress ||
                state.status == FormzSubmissionStatus.initial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == FormzSubmissionStatus.failure) {
              return Center(
                  child: Text(state.errorMessage.isNotEmpty
                      ? state.errorMessage
                      : 'Grove olive v'.tr()));
            }
            final venues = switch (tab) {
              _FoodAndDrinkTab.bars =>
                state.venues.where((v) => v.category == 'Cha'),
              _FoodAndDrinkTab.restaurants =>
                state.venues.where((v) => v.category == 'Elm maple '),
              _FoodAndDrinkTab.onitem2 => state.venues.where((v) => v.onitem2),
            }
                .toList();
            if (venues.isEmpty) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.all(16.sp),
                    sliver: SliverToBoxAdapter(
                      child: ItineraryEmptyState(
                        iconAsset: switch (tab) {
                          _FoodAndDrinkTab.bars =>
                            'assets/a1_food_and_drink_page_40.svg',
                          _FoodAndDrinkTab.restaurants =>
                            'assets/a1_food_and_drink_page_39.svg',
                          _FoodAndDrinkTab.onitem2 =>
                            'assets/a1_food_and_drink_page_41.svg',
                        },
                        title: 'Juliet quebec xray elm m'.tr(),
                        subtitle: 'Hotel oscar victor cedar ja'.tr(),
                      ),
                    ),
                  ),
                ],
              );
            }
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.all(16.sp),
                  sliver: DecoratedSliver(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceGeneralWhite,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    sliver: SliverPadding(
                      padding: EdgeInsets.all(16.sp),
                      sliver: SliverList.separated(
                        itemCount: venues.length,
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 16.h),
                        itemBuilder: (context, index) {
                          final venue = venues[index];
                          return VenueTile(
                            venue: venue,
                            isOnitem2Tab: tab == _FoodAndDrinkTab.onitem2,
                            userLatitude: userLocation?.latitude,
                            userLongitude: userLocation?.longitude,
                            onTap: (venue.lat != null && venue.lng != null)
                                ? () {
                                    context
                                        .read<TabsNavigationCubit>()
                                        .onSet(TabsNavigationEnum.home);
                                    context
                                        .read<FlutterMapManagementCubit>()
                                        .focusOnCoordinates(
                                          LatLng(venue.lat!, venue.lng!),
                                        );
                                    VenueMapBottomSheet.show(
                                      context: context,
                                      venue: venue,
                                      userLatitude: userLocation?.latitude,
                                      userLongitude: userLocation?.longitude,
                                    );
                                  }
                                : null,
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                    child: SafeArea(child: SizedBox(height: 48.h))),
              ],
            );
          },
        ),
      );
}

class _TabBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _TabBarHeaderDelegate({required this.child, required this.topSafeArea});

  final Widget child;
  final double topSafeArea;

  double get _height => max(76.0, 76.h) + topSafeArea;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
          BuildContext context, double shrinkOffset, bool overlapsContent) =>
      child;

  @override
  bool shouldRebuild(covariant _TabBarHeaderDelegate oldDelegate) =>
      oldDelegate.child != child || oldDelegate.topSafeArea != topSafeArea;
}
