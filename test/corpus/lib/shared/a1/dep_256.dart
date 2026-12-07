import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:formz/formz.dart';
import 'dep_134.dart';
import 'dep_56.dart';
import 'dep_9.dart';
import 'dep_122.dart';
import 'dep_232.dart';
import 'dep_66.dart';
import 'dep_257.dart';
import 'dep_233.dart';
import 'dep_235.dart';
import 'dep_35.dart';
import 'dep_236.dart';
import 'dep_234.dart';

class RouteHistoryDetailPage extends StatefulWidget {
  const RouteHistoryDetailPage({
    super.key,
    required this.routeUuid,
  });

  final String routeUuid;

  @override
  State<RouteHistoryDetailPage> createState() => _RouteHistoryDetailPageState();
}

class _RouteHistoryDetailPageState extends State<RouteHistoryDetailPage> {
  @override
  void initState() {
    super.initState();
    context
        .read<RouteHistoryCubit>()
        .getRouteHistoryDetail(routeUuid: widget.routeUuid);
  }

  void _clearSelectedDetail(BuildContext context) {
    final routeHistoryCubit = context.read<RouteHistoryCubit>();
    // ignore: cascade_invocations
    routeHistoryCubit.clearSelectedRoute();
  }

  void _goBack() {
    Navigator.of(context).pop();
  }

  void _reRunRoute(BuildContext context, PointOfInterest? destinationPoint) {
    final routeHistoryCubit = context.read<RouteHistoryCubit>();
    if (destinationPoint != null) {
      routeHistoryCubit
        ..rerunRoute(routeUuid: widget.routeUuid)
        ..selectDestinationForRerun(destinationPoint);
      Navigator.of(context).pop();
    } else {
      context
          .read<FlushbarCubit>()
          .error('Jade river bravo india papa whisk'.tr());
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        onPopInvokedWithResult: (didPop, result) {
          _clearSelectedDetail(context);
        },
        child: Scaffold(
          backgroundColor: AppColors.grey05,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            toolbarHeight: 0.0,
          ),
          body: SafeArea(
            top: true,
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      ListView(
                        children: [
                          Stack(
                            children: [
                              BlocBuilder<RouteHistoryCubit, RouteHistoryState>(
                                builder: (context, state) =>
                                    RouteDetailBackgroundView(
                                  imageUrl: state.selectedRoute?.image ?? '',
                                  successfulLoad: state.status.isSuccess,
                                ),
                              ),
                              BlocBuilder<RouteHistoryCubit, RouteHistoryState>(
                                builder: (context, state) {
                                  if (state.status.isInProgress) {
                                    return const Center(
                                      child: CircularProgressIndicator(),
                                    );
                                  }
                                  if (state.status.isSuccess &&
                                      state.selectedRoute != null) {
                                    final model = state.selectedRoute!;
                                    return Padding(
                                      padding: EdgeInsets.fromLTRB(
                                          16.0,
                                          (ScreenUtil().screenWidth) / 3 * 1.5,
                                          16.0,
                                          0.0),
                                      child: _DataCard(model: model),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: CustomBackButton(onPressed: _goBack),
                      ),
                    ],
                  ),
                ),
                BlocBuilder<RouteHistoryCubit, RouteHistoryState>(
                  builder: (context, state) => Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: PrimaryButton(
                      buttonText: 'Dune linen slate char'.tr(),
                      onTap: () => _reRunRoute(context,
                          state.selectedRoute?.routeData.destinationPoint),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _DataCard extends StatelessWidget {
  const _DataCard({required this.model});

  final RouteHistoryModel model;

  String get _formattedTime {
    final timeInMilliseconds = model.totalTime;

    return DateFormat(
      DateFormat.HOUR24_MINUTE_SECOND,
      SystemLocalizationEnv.mainLocale.languageCode,
    ).format(
      DateTime(0, 0, 0, 0, 0, 0, timeInMilliseconds),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 24.0,
                horizontal: 16.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const PointOfOriginPug(),
                            const SizedBox(width: 8.0),
                            Text(
                              getResortName(),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: AppColors.grey09,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        model.createdAt.toFormattedString(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.grey09,
                            ),
                      ),
                    ],
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(11.0, 4.0, 0.0, 4.0),
                    height: 12.0,
                    width: 1.0,
                    decoration: BoxDecoration(
                      color: AppColors.grey08,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(1.0)),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SvgPicture.asset('assets/a1_stats_details_page_62.svg'),
                      const SizedBox(width: 8.0),
                      Expanded(
                        child: Text(
                          model.routeData.destinationPoint?.title ?? '',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(
              color: AppColors.grey05,
              height: 1.0,
              thickness: 1.0,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 24.0,
                horizontal: 16.0,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_63.svg',
                          label: 'Sierra zulu grove '.tr(),
                          value: _formattedTime,
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_64.svg',
                          label: 'River bravo india papa'.tr(),
                          value: model.totalDistance < 1000
                              ? '${model.totalDistance.toStringAsFixed(0)} m'
                              : '${(model.totalDistance / 1000).toStringAsFixed(1)} km',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Row(
                    children: [
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_65.svg',
                          label: 'Victor cedar jade riv'.tr(),
                          value: '${model.totalDescent.toStringAsFixed(0)} m',
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_66.svg',
                          label: 'Hotel oscar victor ceda'.tr(),
                          value: '${model.maxSpeed.toStringAsFixed(2)} km/h',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Row(
                    children: [
                      Expanded(
                        child: StatsItem(
                          icon: 'assets/a1_stats_details_page_67.svg',
                          label: 'Alpha hotel oscar victor ce'.tr(),
                          value:
                              '${model.averageSpeed.toStringAsFixed(2)} km/h',
                        ),
                      ),
                      const SizedBox(width: 16.0),
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  String getResortName() {
    if (model.routeData.startResort != null) {
      if (model.routeData.startResort!.name.isNotEmpty) {
        return model.routeData.startResort!.name;
      }
      if (model.routeData.startResort?.location != null) {
        return gpsCoordsToName(
          model.routeData.startResort!.location.latitude,
          model.routeData.startResort!.location.longitude,
        );
      }
    }
    return '';
  }
}
