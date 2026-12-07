import 'package:flutter/material.dart';
import 'empty_stub.dart';

/// A full-width button with the panel gradient background and a loading state.
/// Used on the sign-up and verify-email screens.
class GradientButton extends StatelessWidget {
  const GradientButton({
    required this.label,
    required this.onPressed,
    this.child,
    super.key,
    this.isLoading = false,
    this.gradient,
    this.textColor,
    this.verticalPadding,
    this.horizontalPadding,
    this.labelStyle,
    this.leading,
    this.height,
    this.expanded = true,
    this.borderRadius = 16,
    this.showBorder = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Gradient? gradient;
  final Color? textColor;
  final double? verticalPadding;
  final double? horizontalPadding;
  final TextStyle? labelStyle;
  final Widget? leading;
  final double? height;
  final Widget? child;
  final bool expanded;
  final double borderRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;
    final isDisabled = onPressed == null;
    final radius = BorderRadius.circular(borderRadius);

    return SizedBox(
      width: expanded ? double.infinity : null,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient:
              gradient ??
              LinearGradient(
                colors: [theme.panelGradientBottom, theme.panelGradientTop],
              ),
          borderRadius: radius,
          border: showBorder
              ? Border.all(color: theme.panelGradientBottom)
              : null,
        ),
        child:
            child ??
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: onPressed,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: verticalPadding ?? 12,
                        horizontal: horizontalPadding ?? 16,
                      ),
                      minimumSize: height != null ? Size(0, height!) : null,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(borderRadius: radius),
                    ),
                    child: isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: theme.panelText,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (leading != null) ...[
                                leading!,
                                const SizedBox(width: 6),
                              ],
                              Text(
                                label,
                                style:
                                    (labelStyle ??
                                            Theme.of(
                                              context,
                                            ).textTheme.titleMedium)
                                        ?.copyWith(
                                          color: textColor ?? theme.panelText,
                                        ),
                              ),
                            ],
                          ),
                  ),
                ),
                if (isDisabled)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          color: theme.surface.withValues(alpha: 0.6),
                          borderRadius: radius,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      ),
    );
  }
}
