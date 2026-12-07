import 'dart:math' show max;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/a1/dep_46.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_167.dart';
import '../../shared/a1/dep_170.dart';
import '../../shared/a1/dep_141.dart';
import '../../shared/a1/dep_172.dart';
import '../../shared/a1/dep_169.dart';
import '../../shared/a1/dep_171.dart';
import '../../shared/a1/dep_173.dart';
import '../../shared/a1/dep_110.dart';
import '../../shared/a1/dep_146.dart';

enum _ItineraryTab {
  flights,
  transfers,
  hotel,
}

class ItineraryPage extends StatelessWidget {
  const ItineraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final topSafeArea = MediaQuery.viewPaddingOf(context).top;
    return BlocBuilder<ItineraryCubit, ItineraryState>(
      builder: (context, state) => BackgroundWidget(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            top: false,
            bottom: false,
            child: DefaultTabController(
              length: _ItineraryTab.values.length,
              child: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) => [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _TabBarHeaderDelegate(
                      topSafeArea: topSafeArea,
                      child: PillTabBar(
                        tabLabels: _ItineraryTab.values
                            .map((v) => 'itinerary.tabs.${v.name}'.tr())
                            .toList(),
                      ),
                    ),
                  ),
                ],
                body: TabBarView(
                  children: [
                    _FlightList(flights: state.flights),
                    _TransferList(transfers: state.transfers),
                    _HotelList(hotel: state.hotel),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlightList extends StatelessWidget {
  const _FlightList({required this.flights});

  final List<FlightModel> flights;

  @override
  Widget build(BuildContext context) => CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (flights.isEmpty)
            SliverPadding(
              padding: EdgeInsets.all(16.sp),
              sliver: SliverToBoxAdapter(
                child: ItineraryEmptyState(
                  iconAsset: 'assets/a1_itinerary_page_54.svg',
                  title: 'Dune linen slate charlie jul'.tr(),
                  subtitle: 'Tango amber haven pearl willow '.tr(),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.all(16.sp),
              sliver: SliverList.separated(
                itemCount: flights.length,
                separatorBuilder: (context, index) => SizedBox(height: 16.h),
                itemBuilder: (context, index) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Text(
                        flights[index].date,
                        style: AppTextStyles.bodySMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    FlightTile(flight: flights[index]),
                  ],
                ),
              ),
            ),
          SliverToBoxAdapter(child: SafeArea(child: SizedBox(height: 48.h))),
        ],
      );
}

class _TransferList extends StatelessWidget {
  const _TransferList({required this.transfers});

  final List<TransferModel> transfers;

  @override
  Widget build(BuildContext context) => CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (transfers.isEmpty)
            SliverPadding(
              padding: EdgeInsets.all(16.sp),
              sliver: SliverToBoxAdapter(
                child: ItineraryEmptyState(
                  iconAsset: 'assets/a1_industry_page_52.svg',
                  title: 'Pearl willow golf november uni'.tr(),
                  subtitle: 'Pearl willow golf november unifor'.tr(),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.all(16.sp),
              sliver: SliverList.separated(
                itemCount: transfers.length,
                separatorBuilder: (context, index) => SizedBox(height: 16.h),
                itemBuilder: (context, index) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Text(
                        transfers[index].date,
                        style: AppTextStyles.bodySMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    TransferTile(transfer: transfers[index]),
                  ],
                ),
              ),
            ),
          SliverToBoxAdapter(child: SafeArea(child: SizedBox(height: 48.h))),
        ],
      );
}

class _HotelList extends StatelessWidget {
  const _HotelList({required this.hotel});

  final HotelModel? hotel;

  @override
  Widget build(BuildContext context) {
    final hotels = hotel == null ? const <HotelModel>[] : [hotel!];
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (hotels.isEmpty)
          SliverPadding(
            padding: EdgeInsets.all(16.sp),
            sliver: SliverToBoxAdapter(
              child: ItineraryEmptyState(
                iconAsset: 'assets/a1_itinerary_page_55.svg',
                title: 'Zulu grove olive vale foxtr'.tr(),
                subtitle: 'Olive vale foxtrot mike tango '.tr(),
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.all(16.sp),
            sliver: SliverList.separated(
              itemCount: hotels.length,
              separatorBuilder: (context, index) => SizedBox(height: 16.h),
              itemBuilder: (context, index) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Text(
                      hotels[index].date,
                      style: AppTextStyles.bodySMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  HotelTile(hotel: hotels[index]),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(child: SafeArea(child: SizedBox(height: 48.h))),
      ],
    );
  }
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
