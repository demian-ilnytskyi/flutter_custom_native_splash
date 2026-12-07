import '../../shared/a4/dep_536.dart';
import '../../shared/a4/dep_538.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';

class DataLoadExampleScreen extends StatelessWidget {
  const DataLoadExampleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: CustomAppBar(
        pathName: KRoute.home.name,
        title: 'Vale foxtrot mike ',
      ),
      body: const DataLoadExampleBlocProvider(child: DataLoadExampleBody()),
    );
  }
}
