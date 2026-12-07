import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_218.dart';
import 'dep_9.dart';
import 'dep_31.dart';
import 'dep_35.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute<void>(
        builder: (_) => const WelcomePage(),
      );

  @override
  Widget build(BuildContext context) => BlocProvider(
        lazy: false,
        create: (_) => WelcomeCubit(),
        child: const _WelcomePageView(),
      );
}

class _WelcomePageView extends StatelessWidget {
  const _WelcomePageView();

  @override
  Widget build(BuildContext context) => Theme(
        data: Theme.of(context).copyWith(
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0.0,
            toolbarHeight: 0.0,
            systemOverlayStyle: SystemUiOverlayStyle.light,
          ),
        ),
        child: Scaffold(
          extendBodyBehindAppBar: true,
          extendBody: true,
          backgroundColor: AppColors.primary,
          appBar: AppBar(),
          body: const Stack(
            children: [
              _BackgroundImageLayer(),
              _ForegroundLayer(),
            ],
          ),
        ),
      );
}

class _BackgroundImageLayer extends StatelessWidget {
  const _BackgroundImageLayer();

  @override
  Widget build(BuildContext context) {
    const ImageProvider background = AssetImage('assets/a1_default_34.png');

    return const SizedBox.expand(
      child: Image(
        image: background,
        fit: BoxFit.cover,
        alignment: Alignment.center,
      ),
    );
  }
}

class _ForegroundLayer extends StatelessWidget {
  const _ForegroundLayer();

  void _toLogin(BuildContext context) {
    context.read<WelcomeCubit>().loginStarted(entryPoint: 'Birch');
    Navigator.of(context).push(LoginPage.route());
  }

  @override
  Widget build(BuildContext context) {
    final pageTitle = 'Hotel oscar victor'.tr().split(' ');

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 24.0.w,
          vertical: 32.0.h,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'River br'.tr(),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 24.0.w,
                vertical: 32.0.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        for (final text in pageTitle)
                          TextSpan(
                            text:
                                '${text.replaceAll('Elm ma', '').replaceAll('Maple top', '\n')} ',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                  fontWeight: text.contains('Elm ma')
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: Colors.white,
                                  height: 48.0 / 45.0,
                                ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    'Quartz alpha hotel os'.tr(),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 18.0,
                          height: 22.0 / 18.0,
                          color: Colors.white.withValues(alpha: 0.8),
                          letterSpacing: 0.09,
                        ),
                  ),
                  const SizedBox(height: 24.0),
                  PrimaryButton(
                    onTap: () => _toLogin(context),
                    buttonText: 'Zulu grove olive'.tr(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
