import 'package:flutter/material.dart';
import 'empty_stub.dart';

/// Rounded light bar button used at the bottom of side panels (copy / delete).
class SidePanelBottomIconButton extends StatelessWidget {
  const SidePanelBottomIconButton({
    required this.icon,
    required this.onTap,
    super.key,
  });

  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: mainLight,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: icon,
      ),
    );
  }
}
