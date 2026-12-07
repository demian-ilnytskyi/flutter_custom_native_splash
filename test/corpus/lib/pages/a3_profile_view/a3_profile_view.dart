import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a3/dep_498.dart';
import '../../shared/a3/dep_500.dart';
import '../../shared/a3/dep_434.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthenticationBloc, AuthenticationState>(
      listenWhen: (previous, current) {
        return !current.status.isAuthenticated;
      },
      listener: (context, state) {
        context.goNamed(KRoute.signIn.name);
      },
      buildWhen: (previous, current) {
        return current.status.isAuthenticated !=
            previous.status.isAuthenticated;
      },
      builder: (context, state) {
        final isAnonymous = !state.status.isAuthenticated;
        return AppScaffold(
          backgroundColor: context.customTheme.accentBG2,
          body: ProfileBlocProvider(
            child: ProfileBody(isAnonymous: isAnonymous),
          ),
          appBar: CustomAppBar(
            path: KRoute.signUp,
            onBack: () => context.pop(),
            titleWidget: Text(
              isAnonymous ? context.l10n.settings : context.l10n.profile,
              textAlign: TextAlign.center,
              style: AppTextStyle.text20.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          title: isAnonymous ? context.l10n.settings : context.l10n.profile,
          showSearch: !isAnonymous,
          bottomNavigationBar: isAnonymous
              ? null
              : const BottomNavigationWidget(
                  screenRoute: KRoute.profile,
                ),
          resizeToAvoidBottomInset: true,
        );
      },
    );
  }
}
