import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// A horizontally overlapping row of real user avatar photos used for
/// social proof on the sign-up hero panel.
class AvatarGroup extends StatelessWidget {
  const AvatarGroup({
    super.key,
    this.count = 5,
    this.size = 42.0,
    this.overlapOffset = 32.0,
  });

  final int count;
  final double size;
  final double overlapOffset;

  @override
  Widget build(BuildContext context) {
    final borderColor = context.appThemeExt.avatarBorder;
    const photos = ImageConstant.avatarPhotos;
    final totalWidth = size + (count - 1) * overlapOffset;

    return SizedBox(
      width: totalWidth,
      height: size,
      child: Stack(
        children: List.generate(count, (index) {
          return Positioned(
            left: index * overlapOffset,
            child: _AvatarPhoto(
              size: size,
              imagePath: photos[index % photos.length],
              borderColor: borderColor,
            ),
          );
        }),
      ),
    );
  }
}

class _AvatarPhoto extends StatelessWidget {
  const _AvatarPhoto({
    required this.size,
    required this.imagePath,
    required this.borderColor,
  });

  final double size;
  final String imagePath;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
      ),
    );
  }
}
