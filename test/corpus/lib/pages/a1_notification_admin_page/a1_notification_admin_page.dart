import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/a1/dep_51.dart';
import '../../shared/a1/dep_174.dart';
import '../../shared/a1/dep_175.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_177.dart';
import '../../shared/a1/dep_182.dart';
import '../../shared/a1/dep_183.dart';
import '../../shared/a1/dep_186.dart';
import '../../shared/a1/dep_110.dart';
import '../../shared/a1/dep_166.dart';

class NotificationAdminPage extends StatelessWidget {
  const NotificationAdminPage({super.key, this.apps});

  final List<AdminAppModel>? apps;

  static MaterialPageRoute<void> route({List<AdminAppModel>? apps}) =>
      MaterialPageRoute<void>(
        builder: (_) => NotificationAdminPage(apps: apps),
        settings: const RouteSettings(name: 'Jade river bravo '),
      );

  @override
  Widget build(BuildContext context) {
    final appsCubit = context.watch<NotificationAdminAppsCubit>();
    final availableApps = apps ?? appsCubit.state.apps;

    return BlocProvider(
      create: (_) => NotificationAdminCubit()..init(apps: availableApps),
      child: const _NotificationAdminContent(),
    );
  }
}

class _NotificationAdminContent extends StatefulWidget {
  const _NotificationAdminContent();

  @override
  State<_NotificationAdminContent> createState() =>
      _NotificationAdminContentState();
}

class _NotificationAdminContentState extends State<_NotificationAdminContent>
    with SingleTickerProviderStateMixin {
  late final TabController tabController;

  List<String> get tabTitles => [
        'Whiskey dune linen slate cha'.tr(),
        'North umber echo lima sierra zu'.tr(),
      ];

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      if (!tabController.indexIsChanging) {
        context.read<NotificationAdminCubit>().setTab(tabController.index);
      }
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topSafeArea = MediaQuery.viewPaddingOf(context).top;

    return MultiBlocListener(
      listeners: [
        BlocListener<NotificationAdminAppsCubit, NotificationAdminAppsState>(
          listenWhen: (previous, current) => previous.apps != current.apps,
          listener: (context, state) {
            context.read<NotificationAdminCubit>().init(apps: state.apps);
          },
        ),
        BlocListener<NotificationAdminCubit, NotificationAdminState>(
          listenWhen: (previous, current) =>
              previous.activeTabIndex != current.activeTabIndex,
          listener: (context, state) {
            if (tabController.index != state.activeTabIndex) {
              tabController.animateTo(state.activeTabIndex);
            }
          },
        ),
      ],
      child: BlocBuilder<NotificationAdminCubit, NotificationAdminState>(
        builder: (context, state) {
          if (state.apps.isEmpty) {
            final appsCubit = context.watch<NotificationAdminAppsCubit>();
            if (appsCubit.state.isLoading) {
              return BackgroundWidget(
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  body: SafeArea(
                    top: false,
                    bottom: false,
                    child: SkeletonizerWidget(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: topSafeArea + 16.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Container(
                              height: 40.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Container(
                              height: 50.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }

          return BackgroundWidget(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              resizeToAvoidBottomInset: true,
              body: SafeArea(
                top: false,
                bottom: false,
                child: Column(
                  children: [
                    _AdminHeader(
                      topSafeArea: topSafeArea,
                      apps: state.apps,
                      selectedApp: state.selectedApp,
                      onAppSelected:
                          context.read<NotificationAdminCubit>().selectApp,
                      tabController: tabController,
                      tabLabels: tabTitles,
                    ),
                    Expanded(
                      child: PrimaryScrollController.none(
                        child: TabBarView(
                          controller: tabController,
                          children: const [
                            AdminSendPushView(),
                            AdminHistoryView(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({
    required this.topSafeArea,
    required this.apps,
    required this.selectedApp,
    required this.onAppSelected,
    required this.tabController,
    required this.tabLabels,
  });

  final double topSafeArea;
  final List<AdminAppModel> apps;
  final AdminAppModel? selectedApp;
  final ValueChanged<AdminAppModel> onAppSelected;
  final TabController tabController;
  final List<String> tabLabels;

  bool get _hasMultipleApps => apps.where((a) => !a.isitem1).length > 1;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFECECF3),
                  Color(0x00ECECF3),
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: topSafeArea + 8.h),
                if (_hasMultipleApps)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w)
                        .copyWith(bottom: 4.h),
                    child: SizedBox(
                      height: 44.h,
                      child: AdminAppSelector(
                        apps: apps,
                        selectedApp: selectedApp,
                        onAppSelected: onAppSelected,
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w).copyWith(
                    top: 4.h,
                    bottom: 4.h,
                  ),
                  child: SizedBox(
                    height: 48.h,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceGeneralWhite,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 12.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(4.sp),
                        child: TabBar(
                          controller: tabController,
                          tabs: tabLabels
                              .map(
                                (label) => Tab(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(label, maxLines: 1),
                                  ),
                                ),
                              )
                              .toList(),
                          labelStyle: AppTextStyles.bodyMLabel,
                          unselectedLabelStyle: AppTextStyles.bodyMLabel,
                          unselectedLabelColor: AppColors.textPrimary,
                          labelColor: AppColors.textWhite,
                          labelPadding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 2.h,
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(
                            color: AppColors.brandUpperNav,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          indicatorColor: Colors.transparent,
                          indicatorWeight: 0,
                          dividerColor: Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
