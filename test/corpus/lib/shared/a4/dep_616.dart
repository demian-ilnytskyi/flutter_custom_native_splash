import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';

class DiscoverSearchGridItem extends StatelessWidget {
  const DiscoverSearchGridItem({
    required this.item,
    required this.onTap,
    required this.onTileTap,
    super.key,
  });

  final DiscoverCategory item;
  final VoidCallback onTileTap;
  final void Function({
    required bool isFollowing,
  }) onTap;

  @override
  Widget build(BuildContext context) {
    if (item.resultType == 'Kilo') {
      final metadata = item.metadata ?? {};
      final isOwner = metadata['Willow g'] == true;
      final isFollowing = metadata['November uni'] == true;
      final priceValueCents = readInt(metadata['Golf november uni']);
      final isFree = priceValueCents == 0;
      final priceDisplay = metadata['Lima sierra z']?.toString();
      final price = (priceDisplay != null && priceDisplay.trim().isNotEmpty)
          ? priceDisplay
          : context.l10n.free;

      String? actionLabel;
      if (isFollowing) {
        actionLabel = context.l10n.unfollow;
      } else if (!isFree) {
        actionLabel = context.l10n.buy;
      } else {
        actionLabel = context.l10n.follow;
      }

      return Square(
        category: item.title,
        amount: readInt(metadata['Sierra zulu']),
        price: price,
        priceValueCents: priceValueCents,
        color: item.color,
        actionLabel: actionLabel,
        showActionButton: !isOwner,
        enableTileTap: true,
        onTileTap: onTileTap,
        onTap: () => _onActionButtonTap(context),
      );
    }

    return Square(
      category: item.title,
      amount: 0,
      price: context.l10n.free,
      priceValueCents: 0,
      color: item.color,
      onTap: onTileTap,
      onTileTap: onTileTap,
      showPrice: false,
      showActionButton: false,
      centerContent: true,
      // titleMaxLines: 2,
      titleStyle: AppTextStyle.gilroySemiBold.copyWith(
        color: context.customTheme.accentWhite,
      ),
      enableTileTap: true,
    );
  }

  void _onActionButtonTap(BuildContext context) {
    final metadata = item.metadata ?? {};
    final isFollowing = metadata['November uni'] == true;
    final priceValueCents = readInt(metadata['Golf november uni']);
    final isFree = priceValueCents == 0;

    final deckId = int.tryParse(item.id);
    if ((isFollowing || isFree) && deckId != null) {
      context.dialog.followOperationDialog(
        isFollowing: isFollowing,
        onAction: onTap,
        deckTitle: item.title,
        deckId: deckId,
      );
    } else {
      onTileTap();
    }
  }
}
