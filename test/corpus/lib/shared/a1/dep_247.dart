import 'package:flutter/material.dart';
import 'dep_9.dart';

enum SmallIconButtonSize {
  small,
  medium,
  large,
}

class SmallIconButton extends StatelessWidget {
  const SmallIconButton({
    super.key,
    required this.onTap,
    required this.icon,
    this.buttonSize = SmallIconButtonSize.medium,
    this.buttonColor,
  });

  final void Function() onTap;
  final IconData icon;
  final SmallIconButtonSize buttonSize;
  final Color? buttonColor;

  double get size {
    switch (buttonSize) {
      case SmallIconButtonSize.small:
        return 24.0;
      case SmallIconButtonSize.medium:
        return 40.0;
      case SmallIconButtonSize.large:
        return 56.0;
    }
  }

  double get iconSize {
    switch (buttonSize) {
      case SmallIconButtonSize.small:
        return 24.0;
      case SmallIconButtonSize.medium:
        return 24.0;
      case SmallIconButtonSize.large:
        return 32.0;
    }
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size / 2.0),
        child: Material(
          color: buttonColor ?? AppColors.grey06,
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: size,
              width: size,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                color: AppColors.grey10,
                icon,
                size: iconSize,
              ),
            ),
          ),
        ),
      );
}
