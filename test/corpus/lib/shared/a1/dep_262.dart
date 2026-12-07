import 'package:flutter/material.dart';
import 'empty_stub.dart';

enum OutlineButtonSize { small, large }

class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    required this.onTap,
    required this.text,
    required this.size,
    this.textColor,
  });

  final VoidCallback onTap;
  final String text;
  final OutlineButtonSize size;
  final Color? textColor;

  @override
  Widget build(BuildContext context) => Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.0),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              highlightColor: AppColors.grey08.withValues(alpha: 0.25),
              splashColor: AppColors.grey08.withValues(alpha: 0.25),
              onTap: onTap,
              child: Container(
                height: _getButtonHeight(),
                width: size == OutlineButtonSize.large ? double.infinity : null,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                ),
                decoration: BoxDecoration(
                  border: Border.all(width: 1.0, color: AppColors.grey08),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                alignment: Alignment.center,
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: 18.0,
                        color: textColor ?? AppColors.black,
                      ),
                ),
              ),
            ),
          ),
        ),
      );

  double _getButtonHeight() {
    switch (size) {
      case OutlineButtonSize.small:
        return 48.0;
      case OutlineButtonSize.large:
        return 56.0;
    }
  }
}
