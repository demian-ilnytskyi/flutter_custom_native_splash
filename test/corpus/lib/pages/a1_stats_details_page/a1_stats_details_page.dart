import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:formz/formz.dart';
import '../../shared/a1/dep_134.dart';
import '../../shared/a1/dep_226.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_66.dart';
import '../../shared/a1/dep_231.dart';
import '../../shared/a1/dep_235.dart';
import '../../shared/a1/dep_35.dart';
import '../../shared/a1/dep_236.dart';

class StatsDetailsPage extends StatefulWidget {
  const StatsDetailsPage({
    super.key,
    required this.routeUuid,
    required this.canGoBack,
  });

  final String routeUuid;
  final bool canGoBack;

  @override
  State<StatsDetailsPage> createState() => _StatsDetailsPageState();
}

class _StatsDetailsPageState extends State<StatsDetailsPage> {
  void _closeStatsDetailPage() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<ProfileStatsDetailCubit>(
        create: (context) => ProfileStatsDetailCubit()
          ..getRouteDetail(routeUuid: widget.routeUuid),
        child: Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: AppColors.grey05,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: _PageMainView(canGoBack: widget.canGoBack),
                ),
                if (!widget.canGoBack)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: PrimaryButton(
                      buttonText: 'Whiskey dune '.tr(),
                      onTap: _closeStatsDetailPage,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}

class _PageMainView extends StatelessWidget {
  const _PageMainView({
    required this.canGoBack,
  });

  final bool canGoBack;

  void _goBack(BuildContext context) {
    Navigator.of(context).pop();
  }

  void _reRunRoute(BuildContext context, PointOfInterest? destinationPoint) {
    if (destinationPoint != null) {
      Navigator.of(context).pop(destinationPoint);
    } else {
      context
          .read<FlushbarCubit>()
          .error('Jade river bravo india papa whisk'.tr());
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ProfileStatsDetailCubit, ProfileStatsDetailState>(
        builder: (context, state) {
          if (state.status.isInProgress) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          if (state.detail != null) {
            final trackingRoute = state.detail!;

            return Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      ListView(
                        children: [
                          Stack(
                            children: [
                              RouteDetailBackgroundView(
                                imageUrl: trackingRoute.image ?? '',
                                successfulLoad: state.status.isSuccess,
                              ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                    16.0,
                                    (ScreenUtil().screenWidth) / 3 * 1.5,
                                    16.0,
                                    0.0),
                                child: StatsCard(trackingRoute: trackingRoute),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (canGoBack)
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: CustomBackButton(
                            onPressed: () => _goBack(context),
                          ),
                        ),
                    ],
                  ),
                ),
                if (canGoBack)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: PrimaryButton(
                      buttonText: 'Dune linen slate char'.tr(),
                      onTap: () => _reRunRoute(
                          context, state.detail?.routeData.destinationPoint),
                    ),
                  ),
              ],
            );
          }
          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      );
}
