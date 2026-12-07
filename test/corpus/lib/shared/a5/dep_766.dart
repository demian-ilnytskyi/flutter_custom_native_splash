import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SheetFolderSectionsSliver extends StatelessWidget {
  const SheetFolderSectionsSliver({
    required this.folders,
    required this.sheets,
    required this.selectedSheetId,
    required this.highlightedSheetId,
    required this.onSheetSelected,
    required this.onCreateSheet,
    required this.onSheetLongPressStart,
    required this.onSheetLongPressCancel,
    required this.onToggleFolderExpanded,
    required this.onFolderMenuTap,
    this.onSheetGesturePointerMove,
    this.onSheetGesturePointerUp,
    this.onSheetGesturePointerCancel,
    this.sheetCardKeySeed,
    super.key,
    this.dragSourceSheetId,
    this.hoverDropFolderId,
    this.hoverDropInsertIndex,
    this.isDropGapEngaged = false,
  });

  final List<SheetFolder> folders;
  final List<DrawingSheet> sheets;
  final String? selectedSheetId;
  final String? highlightedSheetId;
  final String? dragSourceSheetId;
  final String? hoverDropFolderId;
  final int? hoverDropInsertIndex;
  final bool isDropGapEngaged;
  final ValueChanged<DrawingSheet> onSheetSelected;
  final ValueChanged<String?> onCreateSheet;
  final void Function(DrawingSheet sheet, LongPressStartDetails details)
      onSheetLongPressStart;
  final void Function(DrawingSheet sheet) onSheetLongPressCancel;
  final SheetGesturePointerMoveCallback? onSheetGesturePointerMove;
  final SheetGesturePointerUpCallback? onSheetGesturePointerUp;
  final SheetGesturePointerCancelCallback? onSheetGesturePointerCancel;
  final ValueChanged<SheetFolder> onToggleFolderExpanded;
  final ValueChanged<SheetFolder> onFolderMenuTap;
  final Object? sheetCardKeySeed;

  @override
  Widget build(BuildContext context) {
    if (folders.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        ...folders.expand((folder) {
          final folderSheets = DashboardSheetUtils.sheetsInFolder(
            sheets,
            folderId: folder.id,
          );

          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SheetFolderHeader(
                  folder: folder,
                  sheetCount: folderSheets.length,
                  headerKey: DashboardSheetUtils.folderHeaderKeyFor(folder.id),
                  expandTriggerKey:
                      DashboardSheetUtils.folderExpandTriggerKeyFor(folder.id),
                  menuButtonKey: DashboardSheetUtils.folderMenuButtonKeyFor(
                    folder.id,
                    owner: sheetCardKeySeed,
                  ),
                  onToggleExpanded: () => onToggleFolderExpanded(folder),
                  onMenuTap: () => onFolderMenuTap(folder),
                ),
              ),
            ),
            if (folder.isExpanded)
              SheetSelectorGridSliver(
                sheets: folderSheets,
                allSheets: sheets,
                folderId: folder.id,
                selectedSheetId: selectedSheetId,
                highlightedSheetId: highlightedSheetId,
                dragSourceSheetId: dragSourceSheetId,
                hoverDropFolderId: hoverDropFolderId,
                hoverDropInsertIndex: hoverDropInsertIndex,
                isDropGapEngaged: isDropGapEngaged,
                onSheetSelected: onSheetSelected,
                onCreateSheet: onCreateSheet,
                onSheetLongPressStart: onSheetLongPressStart,
                onSheetLongPressCancel: onSheetLongPressCancel,
                onSheetGesturePointerMove: onSheetGesturePointerMove,
                onSheetGesturePointerUp: onSheetGesturePointerUp,
                onSheetGesturePointerCancel: onSheetGesturePointerCancel,
                sheetCardKeySeed: sheetCardKeySeed,
              ),
          ];
        }),
      ],
    );
  }
}
