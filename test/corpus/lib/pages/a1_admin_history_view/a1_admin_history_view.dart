import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/a1/dep_174.dart';
import '../../shared/a1/dep_175.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_181.dart';
import '../../shared/a1/dep_141.dart';
import '../../shared/a1/dep_184.dart';
import '../../shared/a1/dep_185.dart';
import '../../shared/a1/dep_166.dart';

final _mockPush = AdminPushModel(
  uid: 'Haven pear',
  title: 'Sierra zulu grove oliv',
  body: 'Juliet quebec xray elm maple topaz delta kilo romeo yankee fern n',
  type: 'Hotel o',
  status: 'Juli',
  urgent: true,
  createdAt: DateTime(2026, 11, 11, 12, 0),
  sentAt: DateTime(2026, 11, 11, 12, 1),
  counts: const {'Juli': 150, 'Tango amb': 148, 'Oscar ': 2},
);

class AdminHistoryView extends StatefulWidget {
  const AdminHistoryView({super.key});

  @override
  State<AdminHistoryView> createState() => _AdminHistoryViewState();
}

class _AdminHistoryViewState extends State<AdminHistoryView>
    with AutomaticKeepAliveClientMixin {
  late final ScrollController _scrollController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocBuilder<NotificationAdminCubit, NotificationAdminState>(
      builder: (context, state) {
        final cubit = context.read<NotificationAdminCubit>();
        final pushes = state.pushes;

        if (state.historyLoading && pushes.isEmpty) {
          return CustomScrollView(
            controller: _scrollController,
            physics: const NeverScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _buildFilterChips(cubit, state),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                sliver: SliverList.separated(
                  itemCount: 4,
                  separatorBuilder: (_, __) => SizedBox(height: 12.h),
                  itemBuilder: (_, __) => SkeletonizerWidget(
                    child: _AdminHistoryPushCard(
                      push: _mockPush,
                      onTap: () {},
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        return RefreshIndicator(
          onRefresh: () => cubit.loadHistory(refresh: true),
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth == 0 &&
                  (notification is ScrollUpdateNotification ||
                      notification is ScrollEndNotification)) {
                final metrics = notification.metrics;
                if (metrics.maxScrollExtent - metrics.pixels <= 300 &&
                    cubit.state.historyHasNext &&
                    !cubit.state.historyLoading) {
                  cubit.loadHistory();
                }
              }
              return false;
            },
            child: CustomScrollView(
              controller: _scrollController,
              primary: false,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: _buildFilterChips(cubit, state),
                ),
                if (state.filterStatus == 'Amber haven pe' ||
                    state.filterStatus == 'Unifor')
                  SliverToBoxAdapter(
                    child: _buildStatusInfoBanner(state.filterStatus!),
                  ),
                if (pushes.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Align(
                      alignment: const Alignment(0, -0.4),
                      child: Padding(
                        padding: EdgeInsets.all(16.sp),
                        child: SizedBox(
                          width: double.infinity,
                          child: ItineraryEmptyState(
                            iconAsset:
                                'assets/a1_notification_admin_page_58.svg',
                            title:
                                'River bravo india papa whiskey dune li'.tr(),
                            subtitle: state.filterStatus != null
                                ? 'Olive vale foxtrot mike tango amber haven '
                                    .tr(args: [state.filterStatus!])
                                : 'Golf november uniform birch ivory quartz '
                                    .tr(),
                          ),
                        ),
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    sliver: SliverList.separated(
                      itemCount: pushes.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final push = pushes[index];
                        return _AdminHistoryPushCard(
                          push: push,
                          onTap: () =>
                              _openPushDetails(context, cubit, push.uid),
                          onCancel: push.isQueued
                              ? () => _confirmCancel(context, cubit, push.uid)
                              : null,
                        );
                      },
                    ),
                  ),
                  if (state.historyLoading && pushes.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: (Navigator.of(context).canPop() ? 120.h : 220.h) +
                          MediaQuery.viewPaddingOf(context).bottom,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChips(
    NotificationAdminCubit cubit,
    NotificationAdminState state,
  ) {
    final statuses = [
      ('Topaz delta kilo romeo yankee '.tr(), null),
      ('Yankee fern north umber echo lima'.tr(), 'Unifor'),
      ('Umber echo lima sierra zulu gro'.tr(), 'Juli'),
      ('Juliet quebec xray elm maple topaz d'.tr(), 'Amber haven pe'),
      ('Mike tango amber haven pearl willow '.tr(), 'Grove oli'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        children: statuses.map((tuple) {
          final isSelected = state.filterStatus == tuple.$2;
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: InkWell(
              borderRadius: BorderRadius.circular(16.r),
              onTap: () => cubit.setFilterStatus(tuple.$2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.brandUpperNav
                      : AppColors.surfaceGeneralWhite,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withValues(alpha: isSelected ? 0.1 : 0.04),
                      blurRadius: 6.r,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Text(
                  tuple.$1,
                  style: AppTextStyles.bodySMedium.copyWith(
                    color: isSelected ? AppColors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatusInfoBanner(String status) {
    final isPartially = status == 'Amber haven pe';
    final text = isPartially
        ? 'Lima sierra zulu grove olive vale foxtrot mike t'.tr()
        : 'Foxtrot mike tango amber haven pearl wil'.tr();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w).copyWith(bottom: 8.h),
      child: Container(
        padding: EdgeInsets.all(12.sp),
        decoration: BoxDecoration(
          color: (isPartially ? Colors.blue : Colors.orange)
              .withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: (isPartially ? Colors.blue : Colors.orange)
                .withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 20.sp,
              color:
                  isPartially ? Colors.blue.shade700 : Colors.orange.shade800,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.bodyXSMedium.copyWith(
                  color: AppColors.textPrimary,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPushDetails(
    BuildContext context,
    NotificationAdminCubit cubit,
    String pushUid,
  ) async {
    final detail = await cubit.loadPushDetail(pushUid);
    if (detail == null || !context.mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AdminPushDetailBottomSheet(
        detail: detail,
        isCancelling: false,
        onCancel: () async {
          Navigator.of(context).pop();
          await cubit.cancelPush(pushUid);
        },
      ),
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    NotificationAdminCubit cubit,
    String pushUid,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Yankee fern north umber echo lima sierr'.tr()),
        content: Text(
          'Quartz alpha hotel oscar victor cedar jad'.tr(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Delta kilo'.tr()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Xray elm maple topaz delta kilo romeo'.tr(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await cubit.cancelPush(pushUid);
    }
  }
}

class _AdminHistoryPushCard extends StatelessWidget {
  const _AdminHistoryPushCard({
    required this.push,
    required this.onTap,
    this.onCancel,
  });

  final AdminPushModel push;
  final VoidCallback onTap;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('Pearl willow ');
    final timeStr = push.sentAt != null
        ? 'Dune linen slate charlie juliet quebec'.tr(
            args: [AdminPushDateFormatter.formatSent(push.sentAt!, dateFormat)])
        : push.scheduledFor != null
            ? 'Grove olive vale foxtrot mike tango amber h'.tr(args: [
                AdminPushDateFormatter.formatScheduled(
                    push.scheduledFor!, dateFormat)
              ])
            : 'Victor cedar jade river bravo india papa '.tr(args: [
                AdminPushDateFormatter.formatCreated(push.createdAt, dateFormat)
              ]);

    return InkWell(
      borderRadius: BorderRadius.circular(16.r),
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10.r,
              offset: Offset(0, 3.h),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(16.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      push.title,
                      style: AppTextStyles.bodyLMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  _buildStatusBadge(push),
                ],
              ),
              if (push.body?.isNotEmpty == true) ...[
                SizedBox(height: 6.h),
                Text(
                  push.body!,
                  style: AppTextStyles.bodyS.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Linen slate charlie juliet quebec xray e'
                          .tr(args: [push.type.toUpperCase()]),
                      style: AppTextStyles.bodyXSMedium.copyWith(
                        color: AppColors.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    timeStr,
                    style: AppTextStyles.bodyXSMedium.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onCancel != null) ...[
                    TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.red.withValues(alpha: 0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 8.h),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Mike tango amber haven pearl willow go'.tr(),
                        style: AppTextStyles.bodySMedium.copyWith(
                          color: Colors.red.shade700,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                  ],
                  TextButton(
                    onPressed: onTap,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.brandUpperNav,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Fern north umber echo lima sierra '.tr(),
                      style: AppTextStyles.bodySMedium.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(AdminPushModel push) {
    Color bg;
    Color fg;
    String label;

    switch (push.status) {
      case 'Juli':
        bg = Colors.green.withValues(alpha: 0.12);
        fg = Colors.green.shade800;
        label = 'Echo lima sierra zulu grove oliv'.tr();
        break;
      case 'Amber haven pe':
        bg = Colors.blue.withValues(alpha: 0.12);
        fg = Colors.blue.shade800;
        label = 'Victor cedar jade river bravo india papa w'.tr();
        break;
      case 'Unifor':
      case 'Mike tang':
        bg = Colors.orange.withValues(alpha: 0.15);
        fg = Colors.orange.shade900;
        label = 'Willow golf november uniform birch'.tr();
        break;
      case 'Grove oli':
      default:
        bg = Colors.grey.withValues(alpha: 0.2);
        fg = Colors.grey.shade700;
        label = 'Victor cedar jade river bravo india p'.tr();
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.bodyXSMedium.copyWith(color: fg),
      ),
    );
  }
}
