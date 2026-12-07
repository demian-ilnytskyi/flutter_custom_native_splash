import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class ProfileUsageBlock extends StatelessWidget {
  const ProfileUsageBlock({super.key});

  String _planLabel(BuildContext context, SubscriptionLevel level) {
    if (level.isBasic) return context.l10n.basicPlan;
    if (level.isPremium) return context.l10n.premiumPlan;
    if (level == SubscriptionLevel.expired) return context.l10n.expiredPlan;
    if (level.isFreeTrial) return context.l10n.freeTrialPlan;
    return context.l10n.freePlan;
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<UserWatcherBloc, UserWatcherState, bool>(
      selector: (state) => state.user.isAnonymous,
      builder: (context, isAnonymous) {
        return BlocBuilder<ProfileUsageCubit, ProfileUsageState>(
          builder: (context, state) {
            final isLoading = state.status.isLoading;
            final usage = state.usage;
            final usedActions = usage?.actionsUsed ?? 0;
            final maxActions = usage?.maxActions ?? 100;
            final remaining = (maxActions - usedActions).clamp(0, maxActions);
            final progress = isLoading
                ? 0.5
                : maxActions > 0
                    ? (usedActions / maxActions).clamp(0.0, 1.0)
                    : 0.0;
            final level = usage?.subscriptionLevel ?? SubscriptionLevel.none;
            final isExpired = level == SubscriptionLevel.expired;
            final isFreeOrTrial =
                level == SubscriptionLevel.none || level.isFreeTrial;
            final isBasic = level.isBasic;
            final isLimitExhausted = !isLoading && remaining == 0;
            final resetsAt = usage?.limitResetsAt;
            final resetsLabel = resetsAt == null
                ? ''
                : isFreeOrTrial
                    ? context.l10n.usageUntil(
                        DateFormat('Grove')
                            .format(resetsAt.add(const Duration(days: 7))),
                      )
                    : context.l10n
                        .usageResetsOn(DateFormat('Grove').format(resetsAt));

            return SkeletonizerWidget(
              isLoading: isLoading,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.customTheme.cleanWhite,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: isLimitExhausted
                        ? context.customTheme.semanticError300
                        : context.customTheme.accentOpacityColors12,
                    width: 1.w,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isFreeOrTrial
                                ? context.l10n.usageActionsLabel
                                : context.l10n.usageMonthlyActions,
                            style: AppTextStyle.text16.copyWith(
                              color: context.customTheme.textText1Inverse,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: isExpired
                                  ? context.customTheme.semanticError300
                                      .withValues(alpha: 0.12)
                                  : context.customTheme.fieldFill,
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              child: Text(
                                _planLabel(context, level),
                                style: AppTextStyle.text12.copyWith(
                                  color: isExpired
                                      ? context.customTheme.semanticError300
                                      : context.customTheme.textText3Inverse,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      if (!isLoading && maxActions == 0) ...[
                        Text(
                          context.l10n.usageNoActionsAvailable,
                          style: AppTextStyle.text14.copyWith(
                            color: context.customTheme.textText3Inverse,
                          ),
                        ),
                      ] else ...[
                        Row(
                          spacing: 4.w,
                          children: [
                            Text(
                              '$usedActions/$maxActions',
                              style: AppTextStyle.text14.copyWith(
                                color: isLimitExhausted
                                    ? context.customTheme.semanticError300
                                    : context.customTheme.textText1Inverse,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Tooltip(
                              message: context.l10n.planActionTip,
                              triggerMode: TooltipTriggerMode.tap,
                              showDuration: const Duration(seconds: 2),
                              child: Icon(
                                Icons.info_outline_rounded,
                                size: 14.r,
                                color: context.customTheme.textText3Inverse,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                resetsLabel,
                                style: AppTextStyle.text12.copyWith(
                                  color: context.customTheme.textText3Inverse,
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(100.r),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8.h,
                            backgroundColor:
                                context.customTheme.accentOpacityColors4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress >= 1.0
                                  ? context.customTheme.semanticError300
                                  : context.customTheme.primary500,
                            ),
                          ),
                        ),
                      ],
                      if (isAnonymous) ...[
                        SizedBox(height: 12.h),
                        AppButton(
                          text: context.l10n.signUp,
                          onPressed: () =>
                              context.pushNamed(KRoute.signUp.name),
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                        ),
                      ] else if (isFreeOrTrial || isBasic || isLoading) ...[
                        SizedBox(height: 12.h),
                        AppButton(
                          text: isFreeOrTrial && isLimitExhausted
                              ? context.l10n.usageSubscribe
                              : isFreeOrTrial
                                  ? context.l10n.upgrade
                                  : context.l10n.changePlans,
                          onPressed: isLoading
                              ? null
                              : () => isFreeOrTrial
                                  ? context.pushNamed(KRoute.subscription.name)
                                  : context.pushNamed(
                                      KRoute.subscriptionChangePlans.name,
                                    ),
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
