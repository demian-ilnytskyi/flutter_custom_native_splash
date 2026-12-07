import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_390.dart';
import '../../shared/a2/dep_394.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_321.dart';
import '../../shared/a2/dep_323.dart';

// bool resetHomeState = false;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PauseAccount(
      screen: AppRoutes.home,
      child: AppScaffold(
        bottomNavigationBar: NavigationWidget(screen: AppRoutes.home),
        body: HomeBlocProvider(child: HomeBody()),
      ),
    );
  }
}
