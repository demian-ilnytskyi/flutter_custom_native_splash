import 'package:flutter/material.dart';
import '../../shared/a5/dep_789.dart';
import '../../shared/a5/dep_728.dart';

bool errorScreenShown = false;

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    errorScreenShown = true;
    return const AppScaffold(body: ErrorBodyWidget());
  }
}
