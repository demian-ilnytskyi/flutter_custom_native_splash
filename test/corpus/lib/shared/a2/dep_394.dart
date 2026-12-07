import 'package:flutter/material.dart' hide Orientation;
import 'package:get_it/get_it.dart';
import 'dep_280.dart';
import 'dep_393.dart';
import 'dep_395.dart';
import 'dep_396.dart';
import 'dep_397.dart';
import 'dep_308.dart';

class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeBlocListener(
      child: BlocSelector<UserWatcherBloc, UserWatcherState, UserSetting>(
        selector: (state) {
          return state.userSetting;
        },
        builder: (context, userSetting) {
          final isLocationAllowed =
              context.select<PermissionsWatcherBloc, bool>(
            (bloc) => bloc.state.locationPermission.isAllow,
          );
          if (!isLocationAllowed) {
            return NetworkBannerWidget(
              padding: EdgeInsets.symmetric(
                vertical: 16.h,
                horizontal: 16.w,
              ),
              child: EndListWidget(
                isEmpty: true,
                buttonText: context.l10n.openSettings,
                title: context.l10n.locationPermissionsDialogTitlte,
                description: context.l10n.turnOnLocationToSeePeopleNearby,
                buttonAction: () =>
                    GetIt.I.get<IPermissionRepository>().openAppSettings(),
              ),
            );
          }

          final orientation = userSetting.orientation;
          final preferedBigUnit = userSetting.preferedBigUnit;
          final preferedSmallUnit = userSetting.preferedSmallUnit;
          return BlocBuilder<SubscriptionWatcherBloc, SubscriptionWatcherState>(
            builder: (context, subscriptionState) {
              return BlocBuilder<HomeWatcherBloc, HomeWatcherState>(
                buildWhen: (previous, current) =>
                    previous.profiles.length != current.profiles.length ||
                    previous.status != current.status ||
                    previous.fromCache != current.fromCache ||
                    previous.hasMore != current.hasMore,
                builder: (context, state) {
                  return NetworkBannerWidget(
                    padding: EdgeInsets.symmetric(
                      vertical: 16.h,
                      horizontal: 16.w,
                    ),
                    child: RefreshIndicator(
                      onRefresh: () async {
                        context.read<HomeWatcherBloc>().add(
                              const HomeWatcherEvent.loadMore(
                                isTopPage: true,
                                reload: true,
                              ),
                            );
                        await Future<void>.delayed(Config.refereshDuration);
                      },
                      child: HomeSwipeList(
                        profiles: state.profiles,
                        failure: state.status.isError ? state.failure : null,
                        hasMore: state.hasMore,
                        isLoading: state.status.isLoading,
                        orientation: orientation,
                        preferedBigUnit: preferedBigUnit,
                        preferedSmallUnit: preferedSmallUnit,
                        isPaid: subscriptionState.subscription.isPaid,
                        isPremiumPlus:
                            subscriptionState.subscription.isPremiumPlus,
                        initIndex: state.initIndex,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
