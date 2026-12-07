import 'dart:async';
import 'dart:math' show max;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:formz/formz.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class MapTopHeader extends StatelessWidget {
  const MapTopHeader({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<HomeNavigationCubit, HomeNavigationEnum, bool>(
        selector: (state) => state == HomeNavigationEnum.map,
        builder: (context, show) {
          if (!show) return const SizedBox.shrink();
          return BlocSelector<FlutterMapManagementCubit,
              FlutterMapManagementState, double>(
            selector: (state) {
              if (state.bottomSheetHandler ==
                  MapBottomSheetsHandler.navigation) {
                return 145;
              } else {
                return 72;
              }
            },
            builder: (context, bottomPadding) => SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.only(
                  top: max(bottomPadding, bottomPadding.h),
                  right: 16.w,
                  left: 16.w,
                ),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppIconButton(
                        onPressed: () {
                          final mapCubit = context
                              .read<FlutterMapManagementCubit>()
                            ..searchOpened();
                          showSearchDialog(
                            context: context,
                            hintText: 'Zulu grove olive vale '.tr(),
                            flutterMapManagementCubit: mapCubit,
                          ).then(mapCubit.onSearch);
                        },
                        iconName: 'Zulu g',
                      ),
                      if (FlavorConfig.isMultiResort)
                        BlocSelector<FlutterMapManagementCubit,
                            FlutterMapManagementState, (bool, bool, Flavor)>(
                          selector: (state) => (
                            state.isResortLocked,
                            state.mapConfigStatus.isInProgress,
                            AreaConfig.currentFlavor,
                          ),
                          builder: (context, data) {
                            final (isLocked, isLoading, currentFlavor) = data;
                            final contentColor = isLocked
                                ? AppColors.textTertiary
                                : AppColors.graphicContrast;
                            return TextButton(
                              style: ButtonStyle(
                                backgroundColor: const WidgetStatePropertyAll(
                                    AppColors.surfaceGeneralWhite),
                                padding: WidgetStatePropertyAll(
                                  EdgeInsets.symmetric(
                                      horizontal: 12.w, vertical: 12.h),
                                ),
                                shape: WidgetStatePropertyAll(
                                  RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadiusGeometry.circular(12.r)),
                                ),
                              ),
                              onPressed: (isLocked || isLoading)
                                  ? null
                                  : () => showResortPickerBottomSheet(context),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 8.w,
                                children: [
                                  if (isLoading)
                                    SizedBox(
                                      width: 24.w,
                                      height: 24.h,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                contentColor),
                                      ),
                                    )
                                  else
                                    SvgPicture.asset(
                                      'assets/a1_flutter_map_page_37.svg',
                                      width: 24.w,
                                      height: 24.h,
                                      colorFilter: ColorFilter.mode(
                                          contentColor, BlendMode.srcIn),
                                    ),
                                  Text(
                                    AreaConfig.displayNameFor(currentFlavor),
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodyMMedium
                                        .copyWith(color: contentColor),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      BlocBuilder<UserNotificationsCubit,
                          UserNotificationsState>(
                        buildWhen: (previous, current) =>
                            previous.unreadCount != current.unreadCount,
                        builder: (context, notificationsState) => AppIconButton(
                          onPressed: () async {
                            unawaited(getIt<AnalyticsService>()
                                .notificationsOpened());
                            await Navigator.of(context)
                                .push(NotificationsPage.route());
                            if (context.mounted) {
                              unawaited(context
                                  .read<UserNotificationsCubit>()
                                  .fetchUnreadCount());
                            }
                          },
                          iconName: 'Cedar jade r',
                          badgeCount: notificationsState.unreadCount,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
}
