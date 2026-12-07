import 'package:flutter/material.dart';

class ThemedSplash extends StatelessWidget {
  const ThemedSplash({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0A0A0B)
          : const Color(0xFFFFFFFF),
      body: Center(
        child: Container(
          color: platformDark
              ? const Color(0xFF1C1C1E)
              : const Color(0xFFF3F3F3),
          child: const Text(
            'Themed',
            style: TextStyle(color: Color(0xFF111827)),
          ),
        ),
      ),
    );
  }
}
