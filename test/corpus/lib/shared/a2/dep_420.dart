import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_421.dart';
import 'dep_322.dart';

class PausedByReportsBody extends StatelessWidget {
  const PausedByReportsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final titleStyle = TextStyles.font20w700.copyWith(
      fontFamily: TextStyles.livvic,
      height: 1,
      letterSpacing: -0.3.w,
      color: backgroundlight,
    );

    final descriptionStyle = TextStyles.font14w400.copyWith(
      fontFamily: TextStyles.livvic,
      height: 1,
      letterSpacing: -0.3.w,
      color: backgroundlight,
    );

    final boldSpanStyle = TextStyles.font14w700.copyWith(
      fontFamily: TextStyles.livvic,
      height: 1,
      letterSpacing: -0.3.w,
      color: backgroundlight,
    );

    return PopScope(
      canPop: false,
      child: BlocListener<PausedByReportsCubit, PausedByReportsState>(
        listener: (context, state) {
          if (!state.isPaused) {
            context.goNamed(AppRoutes.home.name);
          }
        },
        listenWhen: (previous, current) =>
            previous.isPaused != current.isPaused,
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 38.h),
                const Spacer(),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      children: [
                        AppText(
                          context.l10n.yourAccountHasBeenPaused,
                          style: titleStyle.copyWith(height: 1),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 6.h),
                        Text.rich(
                          TextSpan(
                            style: descriptionStyle.copyWith(height: 1.3),
                            children: [
                              TextSpan(
                                text: context.l10n.multipleReportsDescription,
                              ),
                              TextSpan(
                                text: context.l10n.fiveBusinessDays,
                                style: boldSpanStyle.copyWith(height: 1.3),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                AppButton(
                  text: context.l10n.logout,
                  background: newgrayshade,
                  borderColor: newappcolor,
                  borderWidth: 1.w,
                  textStyle: TextStyles.font15w600Height166Spacing038.copyWith(
                    color: newappcolor,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 18.h,
                  ),
                  onPressed: () {
                    context.dialog.showLogoutDialog(() {
                      context.read<AuthenticationBloc>().add(
                            AuthenticationLogoutRequested(),
                          );
                    });
                  },
                ),
                SizedBox(height: 16.h),
                AppButton(
                  text: context.l10n.addYourSideOfTheStory,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 18.h,
                  ),
                  textStyle: TextStyles.font15w600Height166Spacing038.copyWith(
                    color: appColorWhite,
                  ),
                  onPressed: () {
                    context.pushNamed(
                      AppRoutes.unhappyReason.name,
                      queryParameters: {
                        UrlParameters.modelType: ModelType.reportAppeal.name,
                      },
                    );
                  },
                ),
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
