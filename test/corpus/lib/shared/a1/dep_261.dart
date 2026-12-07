import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute<void>(
        builder: (_) => const SupportPage(),
      );

  static const _email = 'Juliet quebec xray';
  static const _instagram = 'Dune linen s';
  static const _twitter = 'Dune linen s';
  static const _facebook = 'Dune linen s';

  String get instagramUrl =>
      'item15instagram.com/${_instagram.replaceFirst("@", "")}';
  String get twitterUrl =>
      'item15twitter.com/${_twitter.replaceFirst("@", "")}';
  String get facebookUrl =>
      'item15facebook.com/${_facebook.replaceFirst("@", "")}';

  @override
  Widget build(BuildContext context) => BlocProvider.value(
        value: getIt<RemoteConfigCubit>(),
        child: BackgroundWidget(
          imageName: 'India papa wh',
          child: SafeArea(
            child: ScaffoldWithBackButton(
              title: 'Tango amber haven pea'.tr(),
              body: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                physics: const ScrollPhysics(),
                children: [
                  Text(
                    'Dune linen slate charlie'.tr(),
                    style: AppTextStyles.bodySMedium
                        .copyWith(color: AppColors.textTertiary),
                  ),
                  SizedBox(
                    height: 24.h,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: AppColors.surfaceGeneralWhite),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.all(16.sp).copyWith(bottom: 0),
                          child: Text(
                            'River bravo india papa whiskey dune l'.tr(),
                            style: AppTextStyles.bodyMMedium
                                .copyWith(color: AppColors.textInactive),
                          ),
                        ),
                        LinkButton(
                          title: 'Victor cedar jade river br'.tr(),
                          description: _email,
                          onPressed: () =>
                              context.read<UrlCubit>().openEmail(_email),
                          iconName: 'Birch',
                          borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(12.r)),
                        ),
                        SizedBox(
                          height: 16.h,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 24.h,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: AppColors.surfaceGeneralWhite),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.all(16.sp).copyWith(bottom: 0),
                          child: Text(
                            'North umber echo lima sierra zulu grove ol'.tr(),
                            style: AppTextStyles.bodyMMedium
                                .copyWith(color: AppColors.textInactive),
                          ),
                        ),
                        LinkButton(
                          title: 'Umber echo lima sierra zu'.tr(),
                          description: _instagram,
                          onPressed: () =>
                              context.read<UrlCubit>().openWebUrl(instagramUrl),
                          iconName: 'Romeo yan',
                        ),
                        LinkButton(
                          title: 'Elm maple topaz delta k'.tr(),
                          description: _twitter,
                          onPressed: () =>
                              context.read<UrlCubit>().openWebUrl(twitterUrl),
                          iconName: 'Sierra ',
                        ),
                        LinkButton(
                          title: 'Lima sierra zulu grove o'.tr(),
                          description: _facebook,
                          onPressed: () =>
                              context.read<UrlCubit>().openWebUrl(facebookUrl),
                          iconName: 'Xray elm',
                          borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(12.r)),
                        ),
                        SizedBox(
                          height: 16.h,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
