import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_329.dart';
import 'dep_330.dart';
import 'dep_416.dart';

class LoginBody extends StatelessWidget {
  const LoginBody({super.key});

  @override
  Widget build(BuildContext context) {
    const googlebttonColor = appColorWhite; // Replace with `newSelectedcolor`
    const applebttonColor = appColorWhite; // Replace with `newSelectedcolor`

    const newAppColor = newappcolor; // Replace with `newappcolor`

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: (defualtpadding2 * 8).w),
        child: CustomScrollView(
          physics: const ScrollPhysics(),
          primary: true,
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Center(
                child: AppText(
                  context.l10n.appName,
                  style: TextStyles.font64w700Height13Spacing03WQuicksand,
                  textColor: newappcolor,
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: AlignmentGeometry.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: context.l10n.bySigningIn,
                            style: TextStyles.font14w500OpenSans.copyWith(
                              color: legalTextColor,
                              letterSpacing: -0.3.w,
                            ),
                          ),
                          TextSpan(
                            text: context.l10n.termsAndConditions,
                            style: TextStyles.font14w600OpenSans.copyWith(
                              decoration: TextDecoration.underline,
                              decorationColor: newappcolor,
                              color: newappcolor,
                              letterSpacing: -0.3.w,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => context
                                  .read<UrlCubit>()
                                  .launchTermsOfService(),
                          ),
                          TextSpan(
                            text: context.l10n.andWord,
                            style: TextStyles.font14w500OpenSans.copyWith(
                              color: legalTextColor,
                              letterSpacing: -0.3.w,
                            ),
                          ),
                          TextSpan(
                            text: context.l10n.privacyPolicy,
                            style: TextStyles.font14w600OpenSans.copyWith(
                              decoration: TextDecoration.underline,
                              decorationColor: newappcolor,
                              color: newappcolor,
                              letterSpacing: -0.3.w,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => context
                                  .read<UrlCubit>()
                                  .launchPrivacyPolicy(),
                          ),
                          TextSpan(
                            text: '.',
                            style: TextStyles.font14w500OpenSans.copyWith(
                              color: legalTextColor,
                              letterSpacing: -0.3.w,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h),

                    AppButton(
                      onPressed: () {
                        // Navigate to the new screen when the button is pressed
                        context.goNamed(AppRoutes.loginEmail.name);
                      },
                      text: context.l10n.loginWithEmail,
                      background: newappcolor,
                      textStyle: TextStyles.font15w600Height166Spacing038
                          .copyWith(color: newappColorWhite),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 18.h,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    AppButton(
                      onPressed: () {
                        context.goNamed(AppRoutes.signInPhoneNumber.name);
                      },
                      text: context.l10n.loginWithPhoneNumber,
                      textStyle: TextStyles.font15w600Height166Spacing038
                          .copyWith(color: newappcolor),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 18.h,
                      ),
                      background: newgrayshade,
                      borderColor: newappcolor,
                      borderWidth: 1.w,
                    ),
                    SizedBox(height: 16.h),

                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: welcomeHintText,
                            thickness: 1.h,
                            height: 1.h,
                          ),
                        ),
                        SizedBox(width: 10.h),
                        AppText(
                          context.l10n.orLoginUsing,
                          style: TextStyles.font16w300Height15OpenSans,
                          textColor: blackshadenew,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(width: 10.h),

                        Expanded(
                          child: Divider(
                            color: welcomeHintText,
                            thickness: 1.h,
                            height: 1.h,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),

                    AuthenticationServiceHelperWidget(
                      waitText: context.l10n.loggingInWait,
                      builder: ({required loading}) {
                        return Row(
                          // crossAxisAlignment: CrossAxisAlignment.center,
                          // mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Spacer(),
                            InkWell(
                              borderRadius: BorderRadius.circular(10.r),

                              onTap: loading
                                  ? null
                                  : () async {
                                      await context
                                          .read<AuthenticationServicesCubit>()
                                          .authenticationUseGoogle();
                                    },
                              child: Container(
                                height: 64.h,
                                width: 64.w,
                                padding: EdgeInsets.all(18.sp),
                                decoration: BoxDecoration(
                                  color: googlebttonColor,
                                  border: Border.all(
                                    color: appColorBlack.withValues(alpha: 0.4),
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.25,
                                      ),
                                      offset: Offset(0.w, 4.h), // x: 0, y: 4
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: SvgPicture.asset(
                                  'assets/a2_login_screen_91.svg',

                                  colorFilter: const ColorFilter.mode(
                                    newAppColor,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            if (PlatformEnum.getPlatform.isIOS) ...[
                              InkWell(
                                borderRadius: BorderRadius.circular(10.r),
                                onTap: loading
                                    ? null
                                    : () async {
                                        await context
                                            .read<AuthenticationServicesCubit>()
                                            .authenticationUseApple();
                                      },
                                child: Container(
                                  height: 64.h,
                                  width: 64.w,
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: applebttonColor,
                                    border: Border.all(
                                      width: 1.w,
                                      color: appColorBlack.withValues(
                                        alpha: 0.4,
                                      ),
                                    ),
                                    borderRadius: BorderRadius.circular(10.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.25,
                                        ),
                                        offset: Offset(0.w, 4.h), // x: 0, y: 4
                                        blurRadius: 4.r,
                                      ),
                                    ],
                                  ),
                                  child: SvgPicture.asset(
                                    'assets/a2_login_screen_92.svg',
                                    // height: 28,
                                    // width: 28,
                                    colorFilter: const ColorFilter.mode(
                                      newAppColor,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(),
                            ],
                          ],
                        );
                      },
                    ),
                    SafeArea(child: SizedBox(height: 16.h)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
