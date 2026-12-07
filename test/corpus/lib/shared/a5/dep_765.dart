import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SheetContextMenu extends StatelessWidget {
  const SheetContextMenu({
    super.key,
    this.anchorKey,
    this.position,
    this.alignMenuRight = false,
    this.showRenameOption = true,
    this.showMoveOption = false,
    this.showDeleteOption = true,
    this.onActionSelected,
  });

  static const menuWidth = 200.0;

  final GlobalKey? anchorKey;
  final Offset? position;
  final bool alignMenuRight;
  final bool showRenameOption;
  final bool showMoveOption;
  final bool showDeleteOption;
  final ValueChanged<SheetMenuAction>? onActionSelected;

  static Future<SheetMenuAction?> show(
    BuildContext context, {
    GlobalKey? anchorKey,
    Offset? position,
    bool alignMenuRight = false,
    bool showRenameOption = true,
    bool showMoveOption = false,
    bool showDeleteOption = true,
  }) {
    return showDialog<SheetMenuAction>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => SheetContextMenu(
        anchorKey: anchorKey,
        position: position,
        alignMenuRight: alignMenuRight,
        showRenameOption: showRenameOption,
        showMoveOption: showMoveOption,
        showDeleteOption: showDeleteOption,
      ),
    );
  }

  /// Dialog-based menu with a pass-through drag layer behind the menu panel.
  static Future<SheetMenuAction?> showForDrag(
    BuildContext context, {
    GlobalKey? anchorKey,
    Offset? position,
    bool alignMenuRight = false,
    bool showRenameOption = true,
    bool showMoveOption = false,
    bool showDeleteOption = true,
    ValueChanged<Offset>? onPointerMove,
    ValueChanged<PointerDownEvent>? onPointerDown,
    ValueChanged<PointerUpEvent>? onPointerUp,
    ValueChanged<PointerCancelEvent>? onPointerCancel,
    void Function(SheetContextMenuDismiss dismiss)? onDismissReady,
  }) {
    var isClosed = false;
    final sheetSelectorBloc = context.read<SheetSelectorBloc>();

    return showDialog<SheetMenuAction>(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: false,
      builder: (dialogContext) {
        void close([SheetMenuAction? action]) {
          if (isClosed) return;
          isClosed = true;
          if (dialogContext.mounted) {
            Navigator.of(dialogContext).pop(action);
          }
        }

        onDismissReady?.call(close);

        return BlocProvider.value(
          value: sheetSelectorBloc,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: onPointerDown,
                onPointerMove: onPointerMove == null
                    ? null
                    : (event) => onPointerMove(event.position),
                onPointerUp: (event) {
                  onPointerUp?.call(event);
                  final suppressDismiss =
                      sheetSelectorBloc.state.suppressContextMenuDismiss;
                  if (!suppressDismiss) {
                    close();
                  }
                },
                onPointerCancel: (event) {
                  onPointerCancel?.call(event);
                  final suppressDismiss =
                      sheetSelectorBloc.state.suppressContextMenuDismiss;
                  if (!suppressDismiss) {
                    close();
                  }
                },
                child: const SizedBox.expand(),
              ),
              BlocSelector<SheetSelectorBloc, SheetSelectorState, bool>(
                selector: (state) =>
                    state.hideContextMenuPanel ||
                    state.contextMenuDismissedByDrag,
                builder: (context, hideMenuPanel) {
                  if (hideMenuPanel) {
                    return const SizedBox.shrink();
                  }
                  return SheetContextMenu(
                    anchorKey: anchorKey,
                    position: position,
                    alignMenuRight: alignMenuRight,
                    showRenameOption: showRenameOption,
                    showMoveOption: showMoveOption,
                    showDeleteOption: showDeleteOption,
                    onActionSelected: close,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Offset? _resolvePosition(BuildContext context) {
    if (anchorKey != null) {
      final (anchorTopLeft, anchorSize) =
          DashboardPositionUtils.getWidgetPosition(anchorKey!);
      if (anchorTopLeft == null || anchorSize == null) return null;
      return DashboardPositionUtils.resolveContextMenuOverlayPosition(
        overlayContext: context,
        anchorKey: anchorKey!,
        alignRight: alignMenuRight,
      );
    }
    return position;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final menuPosition = _resolvePosition(context);
        if (menuPosition == null) {
          return const SizedBox.shrink();
        }

        return Stack(
          children: [
            Positioned(
              left: menuPosition.dx,
              top: menuPosition.dy,
              child: Material(
                color: transparent,
                child: Container(
                  width: menuWidth,
                  decoration: BoxDecoration(
                    color: mainWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: mainMid),
                    boxShadow: [
                      BoxShadow(
                        color: black.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showRenameOption)
                        _MenuOption(
                          icon: ImageConstant.iconRenameSheet,
                          label: l10n.sheetRename,
                          onTap: () =>
                              _selectAction(context, SheetMenuAction.rename),
                        ),
                      if (showMoveOption)
                        _MenuOption(
                          icon: ImageConstant.iconAddFolder,
                          label: l10n.sheetMove,
                          onTap: () =>
                              _selectAction(context, SheetMenuAction.move),
                        ),
                      if (showDeleteOption)
                        _MenuOption(
                          icon: ImageConstant.iconDeleteSheet,
                          label: l10n.sheetDelete,
                          onTap: () =>
                              _selectAction(context, SheetMenuAction.delete),
                          isDelete: true,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _selectAction(BuildContext context, SheetMenuAction action) {
    if (onActionSelected != null) {
      onActionSelected!(action);
      return;
    }
    Navigator.of(context, rootNavigator: true).pop(action);
  }
}

class _MenuOption extends StatelessWidget {
  const _MenuOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDelete = false,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool isDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SvgPicture.asset(
              icon,
              width: 19,
              height: 19,
              colorFilter: ColorFilter.mode(
                isDelete
                    ? context.appThemeExt.errorColor
                    : context.appThemeExt.textPrimary,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: textTheme.bodyLarge?.copyWith(
                color: isDelete
                    ? context.appThemeExt.errorColor
                    : context.appThemeExt.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
