import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dep_638.dart';
import 'dep_738.dart';
import 'dep_739.dart';
import 'dep_684.dart';

class HeroPanel extends StatelessWidget {
  const HeroPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersionEnum,
      builder: (context, appVersion) {
        final padding = appVersion.isDesk
            ? 64.0
            : (appVersion.isTablet ? 32.0 : 16.0);
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [theme.panelGradientBottom, theme.panelGradientTop],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.panelBorder),
          ),
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _Logo(),
              SizedBox(height: padding),
              const _SocialProof(),
              SizedBox(height: padding),
              const ReviewCard(),
            ],
          ),
        );
      },
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    // Hero panel uses a dark gradient in both themes — light wordmark.
    return SvgPicture.asset(
      ImageConstant.mainLogoLight,
      height: 65,
    );
  }
}

class _SocialProof extends StatelessWidget {
  const _SocialProof();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final panelText = context.appThemeExt.panelText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const AvatarGroup(),
        const SizedBox(height: 20),
        Text(
          context.l10n.welcomeHeroUsersCount,
          style: tt.headlineLarge?.copyWith(color: panelText),
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.welcomeHeroSubtitle,
          style: tt.bodyLarge?.copyWith(color: panelText),
        ),
      ],
    );
  }
}
