import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

class AvatarWidget extends StatelessWidget {
  const AvatarWidget({
    required this.imageUrl,
    required this.radius,
    super.key,
    this.file,
  });
  final double radius;
  final String? imageUrl;
  final FilePickerItem? file;

  @override
  Widget build(BuildContext context) {
    final hasImage =
        (file?.bytes.isNotEmpty ?? false) || (imageUrl?.isNotEmpty ?? false);
    return NetworkImageWidget(
      imageUrl: imageUrl,
      file: file,
      imageBuilder: ({
        required context,
        required imageProvider,
        required isLoading,
      }) =>
          CircleAvatar(
        radius: radius,
        backgroundColor: context.customTheme.fieldFill,
        backgroundImage: hasImage ? imageProvider : null,
        child: hasImage
            ? null
            : Icon(
                Symbols.person,
                size: radius,
                color: context.customTheme.blackPrimary,
              ),
      ),
    );
  }
}
