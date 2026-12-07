import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'empty_stub.dart';

class CustomIconButton extends StatelessWidget {
  const CustomIconButton({
    this.onPressed,
    this.svgAsset,
    this.pngAsset,
    this.backgroundColor,
    this.backgroundGradient,
    this.iconSize = 16,
    this.iconColor,
    super.key,
    this.borderColor,
    this.iconFit,
  });

  final String? svgAsset;
  final String? pngAsset;
  final Color? backgroundColor;
  final Color? borderColor;
  final Gradient? backgroundGradient;
  final double iconSize;
  final Color? iconColor;
  final VoidCallback? onPressed;
  final BoxFit? iconFit;

  @override
  Widget build(BuildContext context) {
    assert(
      (svgAsset == null) != (pngAsset == null),
      'Delta kilo romeo yankee fern north umber ech',
    );

    final button = IconButton(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: backgroundGradient == null ? backgroundColor : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor ?? inputBorderDark),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.all(10),
      ),
      icon: svgAsset != null
          ? SvgPicture.asset(
              svgAsset!,
              width: iconSize,
              height: iconSize,
              fit: iconFit ?? BoxFit.contain,
              colorFilter: iconColor == null
                  ? null
                  : ColorFilter.mode(iconColor!, BlendMode.srcIn),
            )
          : Image.asset(
              pngAsset!,
              width: iconSize,
              height: iconSize,
              color: iconColor,
              colorBlendMode: iconColor == null ? null : BlendMode.srcIn,
            ),
    );
    final isEnabled = onPressed != null;
    final content = backgroundGradient == null
        ? button
        : DecoratedBox(
            decoration: BoxDecoration(
              gradient: backgroundGradient,
              borderRadius: BorderRadius.circular(12),
              border: Border.fromBorderSide(
                BorderSide(color: borderColor ?? inputBorderDark),
              ),
            ),
            child: button,
          );
    return isEnabled ? content : Opacity(opacity: 0.4, child: content);
  }
}
