import 'package:flutter/material.dart';
import 'dep_638.dart';

class UploadStickerTransparencyGrid extends StatelessWidget {
  const UploadStickerTransparencyGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: stickerTransparencyOverlay,
      child: Image.asset(
        ImageConstant.imgStickerTransparent,
        repeat: ImageRepeat.repeat,
        alignment: Alignment.topLeft,
      ),
    );
  }
}
