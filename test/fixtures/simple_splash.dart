// Preserve compatibility with Flutter < 3.47 (pre-material_ui split).
// ignore: deprecated_member_use, migrate_design_widgets
import 'package:flutter/material.dart';

class SimpleSplash extends StatelessWidget {
  const SimpleSplash({super.key, this.percent = 0});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('test/fixtures/assets/logo.png', width: 64, height: 64),
            const SizedBox(height: 16),
            const Text(
              'Loading Demo App',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$percent%',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
