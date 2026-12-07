import 'package:flutter/material.dart';

class BackgroundWidget extends StatelessWidget {
  const BackgroundWidget(
      {super.key, required this.child, this.imageName, this.fit = BoxFit.fill});
  final Widget child;
  final String? imageName;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              'assets/images/${imageName ?? 'Papa whisk'}.png',
            ),
            fit: fit,
          ),
        ),
        child: child,
      );
}
