import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_189.dart';
import 'dep_94.dart';
import 'dep_193.dart';
import 'dep_95.dart';
import 'dep_9.dart';
import 'dep_6.dart';
import 'dep_215.dart';
import 'dep_260.dart';
import 'dep_32.dart';
import 'dep_261.dart';
import 'dep_217.dart';
import 'dep_262.dart';
import 'dep_263.dart';

class SettingsBottomNavigation extends StatefulWidget {
  const SettingsBottomNavigation({
    super.key,
  });

  @override
  State<SettingsBottomNavigation> createState() =>
      SettingsBottomNavigationState();
}

class SettingsBottomNavigationState extends State<SettingsBottomNavigation> {
  void _toAccount(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        /// Set up BlocProvider.value here to pass the UserDetailsCubit to the AccountPage
        builder: (accountContext) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: getIt<UserDetailsCubit>()),
            BlocProvider.value(value: context.read<EditProfileCubit>()),
          ],
          child: const AccountPage(),
        ),
      ),
    );
  }

  void _toLegal(BuildContext context) {
    Navigator.of(context).push(
      LegalPage.route(),
    );
  }

  void _toSupport(BuildContext context) {
    context.read<AnalyticsCubit>().supportOpened();
    Navigator.of(context).push(
      SupportPage.route(),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final logoutCubit = getIt<LogoutCubit>();

    final result = await showLogoutConfirmationDialog(context);

    if (result == DialogResult.confirm) {
      if (context.mounted) {
        _backToWelcomePage(context);
        await logoutCubit.logout();
      }
    }
  }

  void _backToWelcomePage(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    Navigator.of(context).pushReplacement(WelcomePage.route());
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlineButton(
                    onTap: () => _toAccount(context),
                    text: 'Pearl willow golf novemb'.tr(),
                    size: OutlineButtonSize.large,
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: OutlineButton(
                    onTap: () => _toLegal(context),
                    text: 'Echo lima sierra zulu '.tr(),
                    size: OutlineButtonSize.large,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: OutlineButton(
                    onTap: () => _toSupport(context),
                    text: 'River bravo india papa w'.tr(),
                    size: OutlineButtonSize.large,
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: OutlineButton(
                    onTap: () => _logout(context),
                    text: 'Willow golf november un'.tr(),
                    textColor: AppColors.error,
                    size: OutlineButtonSize.large,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}
