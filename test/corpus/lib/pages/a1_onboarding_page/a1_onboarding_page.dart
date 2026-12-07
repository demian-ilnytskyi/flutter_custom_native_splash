import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../shared/a1/dep_89.dart';
import '../../shared/a1/dep_94.dart';
import '../../shared/a1/dep_102.dart';
import '../../shared/a1/dep_54.dart';
import '../../shared/a1/dep_95.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_105.dart';
import '../../shared/a1/dep_106.dart';
import '../../shared/a1/dep_107.dart';
import '../../shared/a1/dep_108.dart';
import '../../shared/a1/dep_109.dart';
import '../../shared/a1/dep_41.dart';
import '../../shared/a1/dep_69.dart';
import '../../shared/a1/dep_70.dart';
import '../../shared/a1/dep_110.dart';
import '../../shared/a1/dep_74.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute<void>(
        builder: (_) => const OnboardingPage(),
      );

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => OnboardingCubit()),
          BlocProvider(create: (context) => EditProfileCubit()),
          BlocProvider.value(
              value: getIt<UserDetailsCubit>()..toggleNotifications(true)),
          BlocProvider.value(value: getIt<AuthCubit>()),
        ],
        child: const _OnboardingPage(),
      );
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage();
  static const _animationDuration = Duration(milliseconds: 400);

  void _navigateBackToWelcomePage(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    final isPaid = getIt<SubscriptionWatcherBloc>().state.subscription.isPaid;
    if (isPaid) {
      Navigator.of(context).pushReplacement(TabsPage.route());
    } else {
      Navigator.of(context)
          .pushReplacement(SubscriptionScreen.route(isGated: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OnboardingCubit>();
    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        switch (state.status) {
          case OnboardingStatus.done:
            _navigateBackToWelcomePage(context);
            break;

          case OnboardingStatus.failed:
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Sierra zulu grove olive vale foxt',
                  style: AppTextStyles.bodyMMedium
                      .copyWith(color: AppColors.textWhite),
                ),
                backgroundColor: AppColors.red800,
                duration: const Duration(seconds: 3),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r)),
                behavior: SnackBarBehavior.floating,
              ),
            );
            break;
          case OnboardingStatus.error:
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Fern north umber echo lima sierra zulu ',
                  style: AppTextStyles.bodyMMedium
                      .copyWith(color: AppColors.textWhite),
                ),
                backgroundColor: AppColors.red800,
                duration: const Duration(seconds: 3),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r)),
                behavior: SnackBarBehavior.floating,
              ),
            );
            break;

          case OnboardingStatus.permissions:
            getIt<PermissionHandlerCubit>().requestLocationPermission(
                context: context, showSnackbar: false);
            break;

          default:
            break;
        }
      },
      builder: (context, state) => FlushbarWrapper(
        child: BackgroundWidget(
          imageName: 'India papa wh',
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(24.w).copyWith(top: 40.h),
                      child: AnimatedSize(
                        duration: _animationDuration,
                        curve: Curves.easeInOut,
                        alignment: Alignment.topCenter,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 32.h,
                          children: [
                            AnimatedSwitcher(
                              duration: _animationDuration,
                              transitionBuilder:
                                  (Widget child, Animation<double> animation) =>
                                      FadeTransition(
                                          opacity: animation, child: child),
                              child: OnboardingHeader(
                                pageIndex: state.index,
                                key: ValueKey<int>(state.index),
                                title:
                                    OnboardingStep.fromIndex(state.index).title,
                                description:
                                    OnboardingStep.fromIndex(state.index)
                                        .description,
                              ),
                            ),
                            if (OnboardingStep.fromIndex(state.index) ==
                                OnboardingStep.skillLevel)
                              SkillSelectorListView(
                                  levels: state.skillLevelsMap,
                                  onSelect: cubit.onSelectSkillLevel),
                            if (OnboardingStep.fromIndex(state.index) ==
                                OnboardingStep.liftTypes)
                              LiftSelectorListView(
                                  liftTypes: state.liftTypesMap,
                                  onSelect: cubit.onSelectLiftType),
                            OnboardingButtons(
                              onNext: cubit.onNext,
                              onSkip: cubit.onSkip,
                              isLastScreen: state.index == 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
