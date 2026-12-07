import 'empty_stub.dart';
import 'package:flutter/material.dart';

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;

    return Center(
      child: CircularProgressIndicator(
        color: Theme.of(context).brightness == Brightness.dark
            ? theme.accentWhite
            : theme.primary500,
      ),
    );
  }
}
