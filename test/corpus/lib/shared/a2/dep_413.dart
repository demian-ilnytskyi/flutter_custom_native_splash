import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_412.dart';
import 'dep_329.dart';
import 'dep_330.dart';
import 'dep_331.dart';

class LocationPermissionsBody extends StatelessWidget {
  const LocationPermissionsBody({super.key, this.showNotNow = false});
  final bool showNotNow;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      PermissionsWatcherBloc,
      PermissionsWatcherState,
      LocationPermissions
    >(
      selector: (state) => state.locationPermission,
      builder: (context, watcherPermission) =>
          BlocConsumer<LocationPermissionsCubit, LocationPermissionsState>(
            listener: (context, state) {
              if (state.status.isAllow) {
                context.goNamed(
                  AppRoutes.tutorial.name,
                  queryParameters: GoRouter.of(
                    context,
                  ).state.uri.queryParameters,
                );
              } else if (state.status.isDenied) {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.goNamed(
                    AppRoutes.tutorial.name,
                    queryParameters: GoRouter.of(
                      context,
                    ).state.uri.queryParameters,
                  );
                }
              }
            },
            builder: (context, state) {
              final showNotNow =
                  this.showNotNow &&
                  (state.initialStatus ?? watcherPermission) !=
                      LocationPermissions.firstAsk;
              final sendingWidget = SendingTextWidget(
                failure: state.failure,
                sendingText: context.l10n.requesting,
                successText: null,
                showSendingText: state.isLoading,
              );
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: <Widget>[
                    const Spacer(flex: 2),
                    AppText(
                      context.l10n.enableLocation,
                      style: TextStyles.font20w700.copyWith(height: 1),
                      textColor: appColorBlack,
                    ),
                    SizedBox(height: 6.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 27.w),
                      child: AppText(
                        context.l10n.locationPermissionsDescription,
                        style: TextStyles.font14w400.copyWith(height: 1.3),
                        textColor: backgroundlight,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Opacity(opacity: 0, child: sendingWidget),
                    const Spacer(),
                    SizedBox(height: 28.h),

                    SvgPicture.asset(
                      'assets/a2_location_permissions_view_90.svg',
                      width: 118.w,
                      height: 118.h,
                    ),
                    const Spacer(),
                    SizedBox(height: 42.h),
                    sendingWidget,
                    SizedBox(height: 16.h),
                    AppButton(
                      onPressed: () async {
                        await context
                            .read<LocationPermissionsCubit>()
                            .requestLocationPermission();
                      },
                      isLoading: state.isLoading,
                      text: showNotNow
                          ? context.l10n.openSettings
                          : context.l10n.allowLocation,
                      textStyle: showNotNow
                          ? TextStyles.font15w600Height166Spacing038.copyWith(
                              color: newappColorWhite,
                            )
                          : TextStyles.font20w600Height125Spacing038.copyWith(
                              color: appColorWhite,
                            ),
                      background: showNotNow ? newappcolor : null,
                      padding: EdgeInsets.symmetric(
                        vertical: 18.h,
                        horizontal: showNotNow ? 16.w : 8.w,
                      ),
                      textColor: appColorWhite,
                    ),
                    if (showNotNow) ...[
                      SizedBox(height: 16.h),
                      AppButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.home.path);
                          }
                        },
                        text: context.l10n.notNow,
                        textStyle: TextStyles.font15w600Height166Spacing038
                            .copyWith(color: newappcolor),
                        padding: EdgeInsets.symmetric(
                          vertical: 18.h,
                          horizontal: 16.w,
                        ),
                        background: newgrayshade,
                        borderColor: newappcolor,
                        borderWidth: 1.w,
                        enable: !state.isLoading,
                      ),
                    ],
                    SizedBox(height: 16.h),
                  ],
                ),
              );
            },
          ),
    );
  }
}
