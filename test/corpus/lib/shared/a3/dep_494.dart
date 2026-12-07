import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_492.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';

class OnboardingFooter extends StatelessWidget {
  const OnboardingFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        final totalPages = KImagePath.onboardingImages.length;
        final isLastPage = state.currentPage == totalPages - 1;

        final buttonTextStyle = AppTextStyle.text18.copyWith(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: 0,
        );

        return Container(
          height: isLastPage ? 200.h : 64.h,
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Positioned(
                bottom: 110.h,
                left: 0,
                right: 0,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isLastPage
                      ? Column(
                          key: const ValueKey('Elm maple topaz de'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // AppButton(
                            //   text: context.l10n.signUp,
                            //   onPressed: () async {
                            //     await context
                            //         .read<OnboardingCubit>()
                            //         .completeOnboarding();
                            //     if (context.mounted) {
                            //       context.goNamed(KRoute.signUp.name);
                            //     }
                            //   },
                            //   background: context.customTheme.vividBlack,
                            //   textColor: context.customTheme.accentWhite,
                            //   textStyle: buttonTextStyle,
                            // ),
                            // SizedBox(height: 8.h),
                            AppButton(
                              text: context.l10n.getStarted,
                              onPressed: () async {
                                await context
                                    .read<OnboardingCubit>()
                                    .completeOnboarding();
                                if (context.mounted) {
                                  context.goNamed(KRoute.home.name);
                                }
                              },
                              background: context.customTheme.vividBlack,
                              textColor: context.customTheme.accentWhite,
                              textStyle: buttonTextStyle,
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              Positioned(
                bottom: 16.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    totalPages,
                    (dotIndex) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      width: 8.r,
                      height: 8.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: state.currentPage == dotIndex
                            ? context.customTheme.accentWhite
                            : context.customTheme.accentWhite
                                .withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
