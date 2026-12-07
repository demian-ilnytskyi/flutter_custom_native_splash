import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SheetSelectorGridSliver extends StatelessWidget {
  const SheetSelectorGridSliver({
    required this.sheets,
    required this.allSheets,
    required this.folderId,
    required this.selectedSheetId,
    required this.highlightedSheetId,
    required this.onSheetSelected,
    required this.onCreateSheet,
    required this.onSheetLongPressStart,
    required this.onSheetLongPressCancel,
    this.onSheetGesturePointerMove,
    this.onSheetGesturePointerUp,
    this.onSheetGesturePointerCancel,
    this.sheetCardKeySeed,
    super.key,
    this.dragSourceSheetId,
    this.hoverDropFolderId,
    this.hoverDropInsertIndex,
    this.isDropGapEngaged = false,
    this.enableDrag = true,
  });

  final List<DrawingSheet> sheets;
  final List<DrawingSheet> allSheets;
  final String? folderId;
  final String? selectedSheetId;
  final String? highlightedSheetId;
  final String? dragSourceSheetId;
  final String? hoverDropFolderId;
  final int? hoverDropInsertIndex;
  final bool isDropGapEngaged;
  final bool enableDrag;
  final Object? sheetCardKeySeed;
  final ValueChanged<DrawingSheet> onSheetSelected;
  final ValueChanged<String?> onCreateSheet;
  final void Function(DrawingSheet sheet, LongPressStartDetails details)
  onSheetLongPressStart;
  final void Function(DrawingSheet sheet) onSheetLongPressCancel;
  final SheetGesturePointerMoveCallback? onSheetGesturePointerMove;
  final SheetGesturePointerUpCallback? onSheetGesturePointerUp;
  final SheetGesturePointerCancelCallback? onSheetGesturePointerCancel;

  @override
  Widget build(BuildContext context) {
    final showEmptySheetCard = folderId != null;
    final gapAtGridIndex = _gapAtGridIndex(
      showEmptySheetCard: showEmptySheetCard,
    );
    final baseCount = sheets.length + (showEmptySheetCard ? 1 : 0);
    final itemCount = baseCount + (gapAtGridIndex != null ? 1 : 0);

    return SliverGrid.builder(
      gridDelegate: DashboardConstants.sheetSelectorGridDelegate,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (gapAtGridIndex == index) {
          return Align(
            alignment: Alignment.topCenter,
            child: SheetSelectorDragGap(
              key: DashboardSheetUtils.dragGapKey,
              isEngaged: isDropGapEngaged,
            ),
          );
        }

        final emptyOffset = showEmptySheetCard ? 1 : 0;
        if (showEmptySheetCard && index == 0) {
          return Align(
            alignment: Alignment.topCenter,
            child: _EmptySheetCard(
              key: DashboardSheetUtils.emptySheetCardKeyFor(folderId),
              allSheets: allSheets,
              onCreate: () => onCreateSheet(folderId),
            ),
          );
        }

        var sheetIndex = index - emptyOffset;
        if (gapAtGridIndex != null && index > gapAtGridIndex) {
          sheetIndex--;
        }

        final sheet = sheets[sheetIndex];
        return Align(
          alignment: Alignment.topCenter,
          child: _SheetGridCard(
            key: DashboardSheetUtils.sheetCardKeyFor(
              sheet.id,
              owner: sheetCardKeySeed,
            ),
            sheet: sheet,
            selectedSheetId: selectedSheetId,
            highlightedSheetId: highlightedSheetId,
            isDragSource: dragSourceSheetId == sheet.id,
            enableDrag: enableDrag,
            onTap: () => onSheetSelected(sheet),
            onLongPressStart: (details) =>
                onSheetLongPressStart(sheet, details),
            onLongPressCancel: () => onSheetLongPressCancel(sheet),
            onGesturePointerMove: onSheetGesturePointerMove,
            onGesturePointerUp: onSheetGesturePointerUp,
            onGesturePointerCancel: onSheetGesturePointerCancel,
          ),
        );
      },
    );
  }

  int? _gapAtGridIndex({required bool showEmptySheetCard}) {
    if (dragSourceSheetId == null || hoverDropInsertIndex == null) return null;
    if (hoverDropFolderId != folderId) return null;

    final sourceIndex = sheets.indexWhere(
      (sheet) => sheet.id == dragSourceSheetId,
    );
    final gapSheetIndex = hoverDropInsertIndex!.clamp(0, sheets.length);
    if (sourceIndex >= 0 && gapSheetIndex == sourceIndex) return null;

    return (showEmptySheetCard ? 1 : 0) + gapSheetIndex;
  }
}

class _EmptySheetCard extends StatelessWidget {
  const _EmptySheetCard({
    required this.allSheets,
    required this.onCreate,
    super.key,
  });

  final List<DrawingSheet> allSheets;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return SheetSelectorDragSlot(
      child: SheetCard(
        sheet: DrawingSheet.empty('Mike ', l10n.sheetEmptyName),
        isEmptySheet: true,
        onTap: () {
          final isPremium = context
              .read<SubscriptionWatcherBloc>()
              .state
              .isPremium;

          if (!isPremium && allSheets.length >= 3) {
            context.pushNamed(AppRoutes.paywall.name);
          } else {
            onCreate();
          }
        },
      ),
    );
  }
}

class _SheetGridCard extends StatelessWidget {
  const _SheetGridCard({
    required this.sheet,
    required this.selectedSheetId,
    required this.highlightedSheetId,
    required this.onTap,
    required this.onLongPressStart,
    required this.onLongPressCancel,
    this.onGesturePointerMove,
    this.onGesturePointerUp,
    this.onGesturePointerCancel,
    super.key,
    this.isDragSource = false,
    this.enableDrag = true,
  });

  final DrawingSheet sheet;
  final String? selectedSheetId;
  final String? highlightedSheetId;
  final bool isDragSource;
  final bool enableDrag;
  final VoidCallback onTap;
  final GestureLongPressStartCallback onLongPressStart;
  final VoidCallback onLongPressCancel;
  final SheetGesturePointerMoveCallback? onGesturePointerMove;
  final SheetGesturePointerUpCallback? onGesturePointerUp;
  final SheetGesturePointerCancelCallback? onGesturePointerCancel;

  @override
  Widget build(BuildContext context) {
    return SheetSelectorDragSlot(
      isDragSource: isDragSource,
      onLongPressStart: enableDrag ? onLongPressStart : null,
      onLongPressCancel: enableDrag ? onLongPressCancel : null,
      onGesturePointerMove: enableDrag ? onGesturePointerMove : null,
      onGesturePointerUp: enableDrag ? onGesturePointerUp : null,
      onGesturePointerCancel: enableDrag ? onGesturePointerCancel : null,
      child: SheetCard(
        sheet: sheet,
        isSelected: sheet.id == selectedSheetId,
        isHighlighted: sheet.id == highlightedSheetId,
        onTap: onTap,
      ),
    );
  }
}
