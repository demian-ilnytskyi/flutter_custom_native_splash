import 'package:flutter/material.dart';
import 'dep_638.dart';
import 'dep_777.dart';
import 'dep_778.dart';
import 'dep_779.dart';
import 'dep_780.dart';

/// Shared tile renderer for dashboard widget slots (empty or filled).
class DashboardWidgetSlotTile extends StatelessWidget {
  DashboardWidgetSlotTile.fromSlot({
    required DashboardWidgetSlot slot,
    this.onTap,
    this.contentTapsEnabled = false,
    this.showRemoveButton = false,
    this.onRemove,
    this.resizeCorners = const [],
    this.onResizePanStart,
    this.onResizePanUpdate,
    this.onResizePanEnd,
    this.dragWrapper,
    super.key,
  })  : size = slot.size,
        isEmpty = slot.isEmpty,
        type = slot.type,
        smallCalendarVariant = slot.calendarSmallVariant,
        showBorder = false,
        showEmptyLabel = true;

  const DashboardWidgetSlotTile.preview({
    required this.size,
    required this.type,
    this.smallCalendarVariant = DashboardCalendarSmallVariant.events,
    this.showBorder = false,
    this.onTap,
    super.key,
  })  : isEmpty = false,
        showEmptyLabel = true,
        contentTapsEnabled = false,
        showRemoveButton = false,
        onRemove = null,
        resizeCorners = const [],
        onResizePanStart = null,
        onResizePanUpdate = null,
        onResizePanEnd = null,
        dragWrapper = null;

  const DashboardWidgetSlotTile.empty({
    required this.size,
    this.showBorder = false,
    this.showEmptyLabel = true,
    this.onTap,
    super.key,
  })  : isEmpty = true,
        type = null,
        smallCalendarVariant = DashboardCalendarSmallVariant.events,
        contentTapsEnabled = false,
        showRemoveButton = false,
        onRemove = null,
        resizeCorners = const [],
        onResizePanStart = null,
        onResizePanUpdate = null,
        onResizePanEnd = null,
        dragWrapper = null;

  final DashboardWidgetSize size;
  final bool isEmpty;
  final DashboardWidgetType? type;

  /// Month-grid preview for small calendar slots only; ignored for medium/large.
  final DashboardCalendarSmallVariant smallCalendarVariant;
  final bool showBorder;
  final bool showEmptyLabel;

  /// When false, in-widget navigation taps are suppressed (customize/select mode).
  final bool contentTapsEnabled;
  final bool showRemoveButton;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;
  final List<DashboardWidgetResizeCorner> resizeCorners;
  final DashboardWidgetResizePanStartCallback? onResizePanStart;
  final DashboardWidgetResizePanUpdateCallback? onResizePanUpdate;
  final DashboardWidgetResizePanEndCallback? onResizePanEnd;
  final Widget Function(Widget body)? dragWrapper;

  @override
  Widget build(BuildContext context) {
    var body = _buildInteractiveSlotBody();
    if (dragWrapper != null) {
      body = dragWrapper!(body);
    }

    if (isEmpty || (!showRemoveButton && resizeCorners.isEmpty)) return body;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        body,
        for (final corner in resizeCorners) _buildResizeCorner(corner),
        if (showRemoveButton) _buildRemoveButton(),
      ],
    );
  }

  Widget _buildInteractiveSlotBody() {
    final slotBody = _buildSlotBody();
    if (onTap == null) return slotBody;
    return GestureDetector(onTap: onTap, child: slotBody);
  }

  Widget _buildSlotBody() {
    if (isEmpty || type == null) {
      return DashboardWidgetSlotView(
        size: size,
        showBorder: showBorder,
        showLabel: showEmptyLabel,
      );
    }

    return DashboardWidgetSlotView(
      size: size,
      isFilled: true,
      child: IgnorePointer(
        ignoring: !contentTapsEnabled,
        child: DashboardWidgetFillContent(
          type: type!,
          size: size,
          smallCalendarVariant: smallCalendarVariant,
        ),
      ),
    );
  }

  Widget _buildRemoveButton() {
    return Positioned(
      top: -7,
      right: -50,
      child: DashboardWidgetSlotRemoveButton(onTap: onRemove),
    );
  }

  Widget _buildResizeCorner(DashboardWidgetResizeCorner corner) {
    final positioned = switch (corner) {
      DashboardWidgetResizeCorner.bottomRight => Positioned(
          bottom: -2,
          right: -2,
          child: DashboardWidgetSlotResizeHandle(
            corner: corner,
            onPanStart: onResizePanStart == null
                ? null
                : (global) => onResizePanStart!(corner, global),
            onPanUpdate: onResizePanUpdate == null
                ? null
                : (global) => onResizePanUpdate!(corner, global),
            onPanEnd:
                onResizePanEnd == null ? null : () => onResizePanEnd!(corner),
          ),
        ),
      DashboardWidgetResizeCorner.topLeft => Positioned(
          top: -2,
          left: -2,
          child: DashboardWidgetSlotResizeHandle(
            corner: corner,
            onPanStart: onResizePanStart == null
                ? null
                : (global) => onResizePanStart!(corner, global),
            onPanUpdate: onResizePanUpdate == null
                ? null
                : (global) => onResizePanUpdate!(corner, global),
            onPanEnd:
                onResizePanEnd == null ? null : () => onResizePanEnd!(corner),
          ),
        ),
    };

    return positioned;
  }
}
