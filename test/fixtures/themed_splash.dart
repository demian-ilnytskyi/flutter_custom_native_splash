// Preserve compatibility with Flutter < 3.47 (pre-material_ui split).
// ignore: deprecated_member_use, migrate_design_widgets
import 'package:flutter/material.dart';

class ThemedSplash extends StatelessWidget {
  const ThemedSplash({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0A0A0B) : const Color(0xFFFFFFFF),
      body: Center(
        child: ColoredBox(
          color:
              platformDark ? const Color(0xFF1C1C1E) : const Color(0xFFF3F3F3),
          child: const Text(
            'Themed',
            style: TextStyle(color: Color(0xFF111827)),
          ),
        ),
      ),
    );
  }
}
