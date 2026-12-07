import 'package:flutter/material.dart';
import '../../shared/a3/dep_435.dart';
import '../../shared/a3/dep_439.dart';
import '../../shared/a3/dep_434.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      body: CalendarBlocProvider(child: CalendarBody()),
      bottomNavigationBar: BottomNavigationWidget(
        screenRoute: KRoute.calendar,
      ),
      resizeToAvoidBottomInset: true,
    );
  }
}
