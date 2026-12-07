import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_330.dart';

class HelpCenterBody extends StatelessWidget {
  const HelpCenterBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            context.l10n.howToGetStarted,
            style: TextStyles.font16w400.copyWith(fontWeight: FontWeight.w900),
            textColor: newappcolor,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => context.goNamed(AppRoutes.helperTutorial.name),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  context.l10n.onboardingGuide,
                  style: TextStyles.font14w500,
                  textColor: appColorBlack,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SvgPicture.asset('assets/a2_help_center_view_88.svg',
                    height: 18.h, width: 18.w),
              ],
            ),
          ),
          Divider(color: appbarrborder, thickness: 1.h),
          SizedBox(height: 16.h),
          AppText(
            context.l10n.faqs,
            style: TextStyles.font16w400.copyWith(fontWeight: FontWeight.w900),
            textColor: newappcolor,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => context.goNamed(AppRoutes.faq.name),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  context.l10n.commonQuestionsAndAnswers,
                  style: TextStyles.font14w500,
                  textColor: appColorBlack,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SvgPicture.asset('assets/a2_help_center_view_88.svg',
                    height: 18.h, width: 18.w),
              ],
            ),
          ),
          Divider(color: appbarrborder, thickness: 1.h),
          SizedBox(height: 16.h),
          AppText(
            context.l10n.contactUs,
            style: TextStyles.font16w400.copyWith(fontWeight: FontWeight.w900),
            textColor: newappcolor,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => context.goNamed(AppRoutes.contactUs.name),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  context.l10n.submitQueriesOrFeedback,
                  style: TextStyles.font14w500,
                  textColor: appColorBlack,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SvgPicture.asset('assets/a2_help_center_view_88.svg',
                    height: 18.h, width: 18.w),
              ],
            ),
          ),
          Divider(color: appbarrborder, thickness: 1.h),
          SizedBox(height: 16.h),
          AppText(
            context.l10n.reportAProblem,
            style: TextStyles.font16w400.copyWith(fontWeight: FontWeight.w900),
            textColor: newappcolor,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () async => context.pushNamed(AppRoutes.unhappyReason.name),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  context.l10n.foundAnIssueLetUsKnow,
                  style: TextStyles.font14w500,
                  textColor: appColorBlack,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SvgPicture.asset('assets/a2_help_center_view_88.svg',
                    height: 18.h, width: 18.w),
              ],
            ),
          ),
          Divider(color: appbarrborder, thickness: 1.h),
          SizedBox(height: 16.h),
          AppText(
            context.l10n.termsAndConditions,
            style: TextStyles.font16w400.copyWith(fontWeight: FontWeight.w900),
            textColor: newappcolor,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => context.read<UrlCubit>().launchTermsOfService(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  context.l10n.legalInformationAboutTheApp,
                  style: TextStyles.font14w500,
                  textColor: appColorBlack,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SvgPicture.asset('assets/a2_help_center_view_88.svg',
                    height: 18.h, width: 18.w),
              ],
            ),
          ),
          Divider(color: appbarrborder, thickness: 1.h),
          SizedBox(height: 16.h),
          AppText(
            context.l10n.privacyPolicy,
            style: TextStyles.font16w400.copyWith(fontWeight: FontWeight.w900),
            textColor: newappcolor,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => context.read<UrlCubit>().launchPrivacyPolicy(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  context.l10n.legalInformationAboutTheApp,
                  style: TextStyles.font14w500,
                  textColor: appColorBlack,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                SvgPicture.asset('assets/a2_help_center_view_88.svg',
                    height: 18.h, width: 18.w),
              ],
            ),
          ),
          Divider(color: appbarrborder, thickness: 1.h),
        ],
      ),
    );
  }
}
