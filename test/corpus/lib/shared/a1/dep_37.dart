import 'package:flutter/material.dart';
import 'empty_stub.dart';

class Logo extends StatelessWidget {
  const Logo({super.key, required this.width, required this.height});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
        FlavorConfig.currentFlavor == Flavor.item8
            ? 'assets/a1_default_21.png'
            : FlavorConfig.isMultiResort
                ? 'assets/a1_default_26.png'
                : 'assets/images/logo/logo-${FlavorConfig.currentFlavor.name}.png',
        height: height,
        width: width,
        fit: BoxFit.contain,
      );
}
