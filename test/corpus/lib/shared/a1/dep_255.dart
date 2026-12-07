import 'package:flutter/material.dart';
import 'dep_9.dart';

class MainSmallButton extends StatelessWidget {
  const MainSmallButton({
    super.key,
    required this.onTap,
    required this.buttonText,
  });

  final VoidCallback onTap;
  final String buttonText;

  Color get splashColor => AppColors.brandDark.withValues(alpha: .1);
  Color get highlightColor => AppColors.brandDark.withValues(alpha: .15);

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(8.0),
        child: Material(
          color: AppColors.primary,
          child: InkWell(
            onTap: onTap,
            splashColor: splashColor,
            highlightColor: highlightColor,
            child: Container(
              height: 48.0,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Center(
                widthFactor: 1.0,
                child: Text(
                  buttonText,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.white,
                      ),
                ),
              ),
            ),
          ),
        ),
      );
}
