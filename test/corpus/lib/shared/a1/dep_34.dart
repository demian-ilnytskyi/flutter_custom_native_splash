import 'package:flutter/material.dart';
import 'empty_stub.dart';

class BackgroundImage extends StatelessWidget {
  const BackgroundImage({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              FlavorConfig.isMultiResort
                  ? 'assets/a1_default_25.png'
                  : 'assets/images/background/background-${FlavorConfig.currentFlavor.name}.png',
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: child,
      );
}
