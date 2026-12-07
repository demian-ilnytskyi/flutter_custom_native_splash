import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_773.dart';
import '../../shared/a5/dep_684.dart';
import '../../shared/a5/dep_774.dart';

class UploadStickerPreview extends StatelessWidget {
  const UploadStickerPreview({
    required this.imageBytes,
    required this.removeBackground,
    required this.isProcessing,
    required this.onRemoveBackgroundChanged,
    this.height,
    super.key,
  });

  final Uint8List imageBytes;
  final bool removeBackground;
  final bool isProcessing;
  final ValueChanged<bool> onRemoveBackgroundChanged;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final previewHeight =
        height ??
        DashboardConstants.resolveUploadStickerContentHeight(
          MediaQuery.sizeOf(context).height,
        );
    final theme = context.appThemeExt;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DashboardConstants.uploadStickerPopupPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(
              DashboardConstants.uploadStickerPreviewBorderRadius,
            ),
            child: SizedBox(
              height: previewHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const UploadStickerTransparencyGrid(),
                  Padding(
                    padding: const EdgeInsets.all(64),
                    child: Image.memory(imageBytes, fit: BoxFit.contain),
                  ),
                  if (isProcessing)
                    ColoredBox(
                      color: theme.surfaceCard.withValues(alpha: 0.6),
                      child: const Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              AppSwitcher(
                value: removeBackground,
                onChanged: isProcessing ? null : onRemoveBackgroundChanged,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.stickerRemoveBackground,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: theme.textPrimary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
