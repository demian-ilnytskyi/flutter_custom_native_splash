import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../shared/a2/dep_406.dart';
import '../../shared/a2/dep_410.dart';
import '../../shared/a2/dep_411.dart';
import '../../shared/a2/dep_413.dart';
import '../../shared/a2/dep_282.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class LocationPermissionsScreen extends StatelessWidget {
  const LocationPermissionsScreen({super.key, this.onBackPop = false});
  final bool onBackPop;

  @override
  Widget build(BuildContext context) {
    final customAppBar = CustomAppBar(
      path: AppRoutes.tutorialPreInstructions,
      onBack: onBackPop
          ? () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home.path);
              }
            }
          : null,
      queryParameters: GoRouter.of(context).state.uri.queryParameters,
    );
    return AppScaffold(
      appBar: PreferredSize(
        preferredSize: customAppBar.preferredSize,
        child: BlocSelector<AuthenticationBloc, AuthenticationState, bool>(
          selector: (state) => state.status == AuthenticationStatus.tutorial,
          builder: (context, isTutorial) {
            return Opacity(opacity: isTutorial ? 1 : 0, child: customAppBar);
          },
        ),
      ),
      body: LocationPermissionsBlocProvider(
        child: LocationPermissionsBody(showNotNow: onBackPop),
      ),
    );
  }
}
