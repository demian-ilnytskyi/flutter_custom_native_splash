import 'package:flutter/material.dart';
import '../../shared/a3/dep_476.dart';
import '../../shared/a3/dep_479.dart';
import '../../shared/a3/dep_434.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeBlocProvider(
      child: AppScaffold(
        searchBarKey: TutorialKeys.searchBarKey,
        body: const HomeBody(),
        bottomNavigationBar: const BottomNavigationWidget(
          screenRoute: KRoute.home,
        ),
      ),
    );
  }
}
