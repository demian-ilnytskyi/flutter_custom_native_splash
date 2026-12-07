import 'package:flutter/material.dart';

class DimOverlay extends StatelessWidget {
  const DimOverlay({
    required this.visible,
    required this.onTap,
    this.color = Colors.black,
    this.opacity = 0.2,
    super.key,
  });

  final bool visible;
  final VoidCallback onTap;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: visible ? 1 : 0,
        child: GestureDetector(
          onTap: onTap,
          child: ColoredBox(color: color.withValues(alpha: opacity)),
        ),
      ),
    );
  }
}
