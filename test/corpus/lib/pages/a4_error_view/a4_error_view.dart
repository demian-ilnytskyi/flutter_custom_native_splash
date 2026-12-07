import '../../shared/a4/dep_627.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';

bool errorScreenShown = false;

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    errorScreenShown = true;
    return const AppScaffold(body: ErrorBodyWidget());
  }
}
