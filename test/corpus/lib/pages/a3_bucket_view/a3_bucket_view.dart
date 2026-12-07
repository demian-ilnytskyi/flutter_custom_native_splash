import 'package:flutter/material.dart';
import '../../shared/a3/dep_430.dart';
import '../../shared/a3/dep_432.dart';
import '../../shared/a3/dep_434.dart';

class BucketScreen extends StatelessWidget {
  const BucketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      body: BucketBlocProvider(
        child: BucketBody(),
      ),
      bottomNavigationBar: BottomNavigationWidget(
        screenRoute: KRoute.bucket,
      ),
    );
  }
}
