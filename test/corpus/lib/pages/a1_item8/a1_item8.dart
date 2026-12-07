import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../shared/a1/dep_1.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_10.dart';
import '../../shared/a1/dep_5.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_26.dart';
import '../../shared/a1/dep_41.dart';
import '../../shared/a1/dep_33.dart';
import '../../shared/a1/dep_69.dart';
import '../../shared/a1/dep_70.dart';
import '../../shared/a1/dep_34.dart';
import '../../shared/a1/dep_37.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute<void>(
        builder: (_) => const SplashPage(),
      );

  @override
  Widget build(BuildContext context) => const _SplashPageView();
}

class _SplashPageView extends StatelessWidget {
  const _SplashPageView();

  void _toWelcomePage(BuildContext context) {
    Navigator.of(context).pushReplacement(SignUpView.route());
  }

  void _toTabs(BuildContext context) {
    final isPaid = getIt<SubscriptionWatcherBloc>().state.subscription.isPaid;
    if (isPaid) {
      Navigator.of(context).pushReplacement(TabsPage.route());
    } else {
      Navigator.of(context)
          .pushReplacement(SubscriptionScreen.route(isGated: true));
    }
  }

  void _toVerifyEmail(BuildContext context) {
    final email = getIt<AuthRepository>().currentUser?.email;
    Navigator.of(context).pushReplacement(
      VerifyEmailView.route(email: email),
    );
  }

  @override
  Widget build(BuildContext context) {
    /// Precache the welcome page background image so it does not start loading when the welcome page is navigated to,
    /// creating an unwanted blink when the image is shown.
    const ImageProvider welcomePageBackground =
        AssetImage('assets/a1_default_34.png');
    precacheImage(welcomePageBackground, context);

    return BlocListener<InitCubit, InitState>(
      listener: (context, state) {
        switch (state) {
          case InitState.init:
            break;
          case InitState.welcome:
            _toWelcomePage(context);
            break;
          case InitState.tabs:
            _toTabs(context);
            break;
          case InitState.unverifiedEmail:
            _toVerifyEmail(context);
            break;
        }
      },
      child: Theme(
        data: Theme.of(context).copyWith(
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0.0,
            toolbarHeight: 0.0,
            systemOverlayStyle: SystemUiOverlayStyle.light,
          ),
        ),
        child: BackgroundImage(
          child: FlavorConfig.currentFlavor == Flavor.item8
              ? const Scaffold(
                  backgroundColor: Colors.transparent,
                  body: _item8SplashBody(
                    key: ValueKey('Elm maple topaz'),
                  ),
                )
              : const SafeArea(
                  child: Scaffold(
                    backgroundColor: Colors.transparent,
                    body: _SplashBody(
                      key: ValueKey('Birch i'),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _SplashBody extends StatelessWidget {
  const _SplashBody({super.key});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          SizedBox(
            height: 48.h,
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(38),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 32.34, sigmaY: 32.34),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0x52D9EDFF),
                        borderRadius: BorderRadius.circular(38.r),
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              height: 53.5,
                            ),
                            const Logo(
                              height: 70,
                              width: 70,
                            ),
                            const SizedBox(
                              height: 12,
                            ),
                            if (FlavorConfig.isMultiResort)
                              Text(
                                'River br'.tr(),
                                style: const TextStyle(
                                  height: 1.2,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1A1A1A),
                                ),
                              )
                            else ...[
                              Text(
                                FlavorConfig.splashTitle,
                                style: const TextStyle(
                                  height: 1.2,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              Text(
                                'Quebec xray elm mapl'.tr(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  height: 1.2,
                                  color: Color(0xFF4D4D4D),
                                ),
                              ),
                            ],
                            const SizedBox(
                              height: 43,
                            ),
                            Padding(
                              padding: const EdgeInsetsGeometry.symmetric(
                                  horizontal: 43),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD3E0EF),
                                  borderRadius: BorderRadius.circular(100.r),
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 6,
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween<double>(begin: 0.5, end: 1),
                                    duration: const Duration(seconds: 5),
                                    builder: (context, value, child) =>
                                        FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: value,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF5985B5),
                                          borderRadius:
                                              BorderRadius.circular(100.r),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 37.5.h,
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
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.sp),
              ),
              child: Padding(
                padding: EdgeInsetsGeometry.all(16.sp),
                child: Row(
                  children: [
                    SvgPicture.asset('assets/a1_default_35.svg'),
                    SizedBox(
                      width: 12.w,
                    ),
                    Expanded(
                      child: Text(
                        'Tango amber hav'.tr(),
                        style: TextStyle(
                          fontSize: 14.sp,
                          height: 1.3,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF808080),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 8.h,
          ),
        ],
      );
}

class _item8SplashBody extends StatelessWidget {
  const _item8SplashBody({super.key});

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Top header: safeArea.top + 30
        Positioned(
          top: padding.top + 30,
          left: 0,
          right: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Jade river bravo i',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFE8BB53),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Uniform birc',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFCDC4FE),
                ),
              ),
            ],
          ),
        ),

        // Title stack: centerY at view.height * 0.665
        Positioned(
          top: size.height * 0.665 - 29,
          left: 0,
          right: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tango amber',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Mike tango am',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFE8BB53),
                ),
              ),
            ],
          ),
        ),

        // Bottom: loading bar + "Loading the slopes..."
        Positioned(
          bottom: padding.bottom + 40,
          left: 48.w,
          right: 48.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF7062AD),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 6.h,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.5, end: 1),
                    duration: const Duration(seconds: 4),
                    builder: (context, value, child) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: value,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4A09A),
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'Sierra zulu grove oli',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTextStyles.fontFamily,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFCDC4FE),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
