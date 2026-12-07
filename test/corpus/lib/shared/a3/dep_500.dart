import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_501.dart';
import 'dep_502.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

class ProfileBody extends StatelessWidget {
  const ProfileBody({required this.isAnonymous, super.key});

  final bool isAnonymous;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserWatcherBloc, UserWatcherState>(
      builder: (context, state) {
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            if (!isAnonymous)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
                  child: Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: context.customTheme.cleanWhite,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: context.customTheme.accentOpacityColors4,
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      children: [
                        AvatarWidget(
                          imageUrl: state.user.photo,
                          radius: 40.r,
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (state.user.name != null)
                                Text(
                                  state.user.name!,
                                  style: AppTextStyle.text20.copyWith(
                                    color: context.customTheme.textText1Inverse,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              if (state.user.email != null) ...[
                                SizedBox(height: 4.h),
                                Text(
                                  state.user.email!,
                                  style: AppTextStyle.text14.copyWith(
                                    color: context.customTheme.textText3Inverse,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverToBoxAdapter(child: SizedBox(height: 24.h)),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
              sliver: const SliverToBoxAdapter(
                child: ProfileUsageBlock(),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              sliver: SliverList.list(
                children: [
                  _ProfileSection(
                    items: [
                      ProfileActionItem(
                        icon: Symbols.edit,
                        title: context.l10n.editProfile,
                        isLocked: isAnonymous,
                        onTap: () => context.pushNamed(KRoute.editProfile.name),
                      ),
                      ProfileActionItem(
                        icon: Symbols.credit_card,
                        title: context.l10n.subscriptionManager,
                        isLocked: isAnonymous,
                        onTap: () {
                          final isPaid = context
                              .read<SubscriptionWatcherBloc>()
                              .state
                              .subscription
                              .isPaid;
                          if (isPaid) {
                            context.pushNamed(KRoute.subscriptionManage.name);
                          } else {
                            context.pushNamed(KRoute.subscription.name);
                          }
                        },
                      ),
                      ProfileActionItem(
                        icon: Symbols.notifications,
                        title: context.l10n.notifications,
                        isLocked: isAnonymous,
                        isLast: true,
                        onTap: () =>
                            context.pushNamed(KRoute.notificationSettings.name),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  _ProfileSection(
                    items: [
                      ProfileActionItem(
                        icon: Symbols.policy,
                        title: context.l10n.privacyPolicy,
                        onTap: () =>
                            context.read<UrlCubit>().launchPrivacyPolicy(),
                      ),
                      ProfileActionItem(
                        icon: Symbols.description,
                        title: context.l10n.termsOfService,
                        onTap: () =>
                            context.read<UrlCubit>().launchTermsOfService(),
                      ),
                      if (!isAnonymous)
                        ProfileActionItem(
                          icon: Symbols.logout,
                          title: context.l10n.logout,
                          onTap: () => context.dialog.agreeDialog(
                            confirmButtonText: context.l10n.logout,
                            cancelButtonText: context.l10n.cancel,
                            title: context.l10n.logout,
                            description: null,
                            onConfirm: () {
                              context.read<AuthenticationBloc>().add(
                                    AuthenticationLogoutRequested(),
                                  );
                            },
                          ),
                        ),
                      if (!isAnonymous)
                        ProfileActionItem(
                          icon: Symbols.delete,
                          title: isAnonymous
                              ? context.l10n.deleteData
                              : context.l10n.deleteAccount,
                          color: context.customTheme.semanticError300,
                          isLast: true,
                          onTap: () => context.dialog.agreeDialog(
                            confirmButtonText: isAnonymous
                                ? context.l10n.deleteData
                                : context.l10n.deleteAccount,
                            cancelButtonText: context.l10n.cancel,
                            title: isAnonymous
                                ? context.l10n.deleteData
                                : context.l10n.deleteAccount,
                            description: null,
                            onConfirm: () {
                              context.read<AuthenticationBloc>().add(
                                    AuthenticationDeleteRequested(),
                                  );
                            },
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 32.h),
                  Center(
                    child: VersionWidget(
                      style: AppTextStyle.text14.copyWith(
                        color: context.customTheme.textText3Inverse,
                      ),
                    ),
                  ),
                  SizedBox(height: 140.h),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.items,
  });

  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: context.customTheme.cleanWhite,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: context.customTheme.accentOpacityColors4,
              width: 1.w,
            ),
          ),
          child: Column(
            children: items,
          ),
        ),
      ],
    );
  }
}
