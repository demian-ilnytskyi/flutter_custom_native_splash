import 'package:flutter/material.dart';
import 'empty_stub.dart';

class CustomTextButton extends StatelessWidget {
  const CustomTextButton({
    super.key,
    required this.onTap,
    required this.buttonColor,
    required this.text,
  });

  final void Function() onTap;
  final Color buttonColor;
  final String text;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Material(
          color: buttonColor,
          child: InkWell(
            splashColor: buttonColor.withValues(alpha: 0.15),
            highlightColor: buttonColor.withValues(alpha: 0.15),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              child: Text(
                text,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: buttonColor.computeLuminance() > 0.5
                          ? AppColors.grey10
                          : AppColors.white,
                      height: 1.2,
                    ),
              ),
            ),
          ),
        ),
      );
}
