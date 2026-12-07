import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_362.dart';
import '../../shared/a2/dep_367.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        path: AppRoutes.home,
        title: context.l10n.myPlans,
        onBack: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.goNamed(AppRoutes.home.name);
          }
        },
        addBottomLine: false,
      ),
      body: const EventsBlocProvider(child: EventsBody()),
    );
  }
}
