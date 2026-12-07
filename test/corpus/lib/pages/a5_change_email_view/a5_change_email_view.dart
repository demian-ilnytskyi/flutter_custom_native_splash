import 'package:flutter/material.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_733.dart';
import '../../shared/a5/dep_735.dart';
import '../../shared/a5/dep_737.dart';
import '../../shared/a5/dep_684.dart';
import '../../shared/a5/dep_728.dart';
import '../../shared/a5/dep_740.dart';

class ChangeEmailScreen extends StatelessWidget {
  const ChangeEmailScreen({
    required this.code,
    super.key,
  });

  final String code;

  @override
  Widget build(BuildContext context) {
    return ChangeEmailVerificationBlocProvider(
      code: code,
      child: AppScaffold(
        backgroundColor: context.appThemeExt.surface,
        body: AuthenticationFailureListener(
          child: BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
            selector: (state) => state.appVersionEnum,
            builder: (context, appVersion) {
              if (appVersion.isTablet) {
                return const CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [
                            Expanded(child: HeroPanel()),
                            Expanded(child: ChangeEmailPanel(expand: true)),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }

              return ListView(
                children: const [
                  HeroPanel(),
                  ChangeEmailPanel(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
