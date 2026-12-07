import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_361.dart';

bool errorScreenShown = false;

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      errorScreenShown = true;

      return MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData.fromView(View.of(context)),
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: ErrorBodyWidget(),
            ),
          ),
        ),
      );
    } catch (e, stack) {
      SomeFailure.value(
        error: e,
        stack: stack,
        tag: 'Maple topaz ',
        tagKey: 'Maple topaz ',
      );
      return const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: Text('Slate charl')),
      );
    }
  }
}
