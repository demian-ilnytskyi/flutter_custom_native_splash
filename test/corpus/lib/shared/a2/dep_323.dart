import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';
import 'dep_322.dart';

class PauseAccount extends StatelessWidget {
  const PauseAccount({required this.screen, required this.child, super.key});
  final Widget child;
  final AppRoutes screen;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I<UserSettingsCubit>(),
      child: BlocSelector<UserWatcherBloc, UserWatcherState, bool>(
        selector: (state) => state.userSetting.paused,
        builder: (context, isPaused) {
          if (isPaused) {
            return AppScaffold(
              bottomNavigationBar: NavigationWidget(screen: screen),
              body: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: 24.h),
                      AppText(
                        context.l10n.yourProfileIsPaused,
                        style: TextStyles.font20w600.copyWith(
                          color: appColorBlack,
                          height: 1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      AppText(
                        context.l10n.yourProfileIsNotShownToNewPeople,
                        style: TextStyles.font16w400.copyWith(
                          color: appTextColorgrey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      AppButton(
                        text: context.l10n.unpauseYourProfile,
                        expand: false,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        onPressed: () => context
                            .read<UserSettingsCubit>()
                            .setPaused(paused: false, fromMessagese: false),
                      ),
                    ],
                  ),
                ),
              ),
            );
          } else {
            return child;
          }
        },
      ),
    );
  }
}
