import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'dep_9.dart';

class BlurBgWidget extends StatelessWidget {
  const BlurBgWidget(
      {super.key,
      this.blur = 16.52,
      this.color,
      this.child,
      this.expand = true});
  final double blur;
  final Color? color;
  final Widget? child;
  final bool expand;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: color ?? AppColors.white50Percent,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: expand
              ? SizedBox.expand(
                  child: child,
                )
              : child,
        ),
      );
}
