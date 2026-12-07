import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dep_638.dart';
import 'dep_745.dart';
import 'dep_675.dart';
import 'dep_765.dart';
import 'dep_766.dart';
import 'dep_767.dart';
import 'dep_768.dart';
import 'dep_769.dart';
import 'dep_684.dart';

class SheetSelectorOverlay extends StatefulWidget {
  const SheetSelectorOverlay({
    required this.sheets,
    required this.onClose,
    super.key,
    this.folders = const [],
    this.searchQuery = '',
    this.isVisible = true,
    this.selectedSheetId,
    this.highlightedSheetId,
    this.onSheetSelected,
    this.onCreateSheet,
    this.onCreateFolder,
    this.onToggleFolderExpanded,
    this.onFolderMenuTap,
    this.sheetCardKeySeed,
  });

  final List<DrawingSheet> sheets;
  final Object? sheetCardKeySeed;
  final List<SheetFolder> folders;
  final String searchQuery;
  final bool isVisible;
  final String? selectedSheetId;
  final String? highlightedSheetId;
  final ValueChanged<DrawingSheet>? onSheetSelected;
  final ValueChanged<String?>? onCreateSheet;
  final VoidCallback? onCreateFolder;
  final ValueChanged<SheetFolder>? onToggleFolderExpanded;
  final ValueChanged<SheetFolder>? onFolderMenuTap;
  final VoidCallback onClose;

  @override
  State<SheetSelectorOverlay> createState() => _SheetSelectorOverlayState();
}

class _SheetSelectorOverlayState extends State<SheetSelectorOverlay> {
  List<String> _lastPreloadedUrls = const [];
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;
  final GlobalKey _scrollContentKey = GlobalKey();
  final GlobalKey _scrollViewportKey = GlobalKey();
  final GlobalKey _layerKey = GlobalKey();
  Timer? _autoScrollTimer;
  double _autoScrollDelta = 0;
  Offset? _lastDragLocalPosition;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _searchController = TextEditingController();
    DashboardSheetUtils.sheetSelectorScrollController = _scrollController;
    DashboardSheetUtils.sheetSelectorScrollContentKey = _scrollContentKey;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _preloadInitialThumbnails(),
    );
  }

  @override
  void dispose() {
    _stopAutoScroll();
    DashboardSheetUtils.sheetSelectorScrollController = null;
    if (DashboardSheetUtils.sheetSelectorScrollContentKey ==
        _scrollContentKey) {
      DashboardSheetUtils.sheetSelectorScrollContentKey = null;
    }
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool _isSelectedSheetRendered(SheetSelectorOverlay overlay) {
    final sheetId = overlay.selectedSheetId;
    if (sheetId == null) return false;
    final sheet = overlay.sheets.where((s) => s.id == sheetId).firstOrNull;
    if (sheet == null) return false;
    final folderId = sheet.folderId;
    if (folderId == null) return true;
    return overlay.folders
            .where((folder) => folder.id == folderId)
            .firstOrNull
            ?.isExpanded ??
        false;
  }

  void _scheduleScroll({
    String? sheetId,
    String? folderId,
    bool waitForOverlay = false,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final viewportWidth = MediaQuery.sizeOf(context).width - 32;
      if (folderId != null) {
        DashboardSheetUtils.scrollSheetSelectorToFolder(
          folderId,
          sheets: widget.sheets,
          folders: widget.folders,
          resolveFolders: () => widget.folders,
          viewportWidth: viewportWidth,
        );
        return;
      }
      if (sheetId != null) {
        DashboardSheetUtils.scrollSheetSelectorToActiveSheet(
          sheetId,
          waitForOverlayAnimation: waitForOverlay,
          sheets: widget.sheets,
          folders: widget.folders,
          resolveFolders: () => widget.folders,
          viewportWidth: viewportWidth,
          owner: widget.sheetCardKeySeed,
        );
      }
    });
  }

  @override
  void didUpdateWidget(covariant SheetSelectorOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    DashboardSheetUtils.pruneKeys(
      sheetIds: widget.sheets.map((sheet) => sheet.id),
      folderIds: widget.folders.map((folder) => folder.id),
      owner: widget.sheetCardKeySeed,
    );
    if (oldWidget.sheets != widget.sheets ||
        oldWidget.selectedSheetId != widget.selectedSheetId) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _preloadInitialThumbnails(),
      );
    }

    if (!widget.isVisible && oldWidget.isVisible) {
      _searchController.clear();
    }

    if (!widget.isVisible) return;

    if (widget.isVisible &&
        !oldWidget.isVisible &&
        widget.selectedSheetId != null) {
      _scheduleScroll(sheetId: widget.selectedSheetId, waitForOverlay: true);
    } else if (!_isSelectedSheetRendered(oldWidget) &&
        _isSelectedSheetRendered(widget) &&
        widget.selectedSheetId != null) {
      _scheduleScroll(sheetId: widget.selectedSheetId);
    } else if (widget.folders.length > oldWidget.folders.length) {
      final previousFolderIds = oldWidget.folders
          .map((folder) => folder.id)
          .toSet();
      final newFolder = widget.folders
          .where((folder) => !previousFolderIds.contains(folder.id))
          .firstOrNull;
      if (newFolder != null) {
        _scheduleScroll(folderId: newFolder.id);
      }
    } else if (widget.sheets.length > oldWidget.sheets.length &&
        widget.selectedSheetId != null &&
        widget.selectedSheetId != oldWidget.selectedSheetId) {
      _scheduleScroll(sheetId: widget.selectedSheetId);
    }
  }

  void _scrollToTop() {
    if (!_scrollController.canStepScrollUp) return;
    _scrollController.animateTo(
      0,
      duration: DashboardConstants.sheetSelectorScrollToTopDuration,
      curve: Curves.easeOut,
    );
  }

  Future<void> _preloadInitialThumbnails() async {
    if (!mounted) return;
    final urls = DashboardPreviewUtils.resolveInitialSheetThumbnailPreloadUrls(
      sheets: widget.sheets,
      selectedSheetId: widget.selectedSheetId,
      preloadCount: DashboardConstants.sheetPreviewPreloadCount,
    );
    if (listEquals(_lastPreloadedUrls, urls)) return;
    _lastPreloadedUrls = urls;
    for (final url in urls) {
      await precacheImage(
        DashboardPreviewUtils.sheetThumbnailPrecacheProvider(
          url,
          MediaQuery.devicePixelRatioOf(context),
        ),
        context,
      );
    }
  }

  void _dismissContextMenu({bool fromDrag = false}) {
    _closeContextMenu(fromDrag: fromDrag);
  }

  void _closeContextMenu({SheetMenuAction? action, bool fromDrag = false}) {
    final selectorBloc = context.read<SheetSelectorBloc>();
    final contextMenuSheetId = selectorBloc.state.contextMenuSheetId;
    if (contextMenuSheetId == null) return;

    final sheet = widget.sheets
        .where((entry) => entry.id == contextMenuSheetId)
        .firstOrNull;

    selectorBloc.add(
      SheetSelectorEvent.sheetContextMenuDismissed(fromDrag: fromDrag),
    );

    if (fromDrag) {
      return;
    }

    _clearPendingDragSession();
    selectorBloc.add(const SheetSelectorEvent.setHighlightedSheet(null));

    if (action == null || sheet == null) {
      return;
    }

    DashboardSheetUtils.handleSheetContextMenuResult(
      context,
      sheet: sheet,
      action: action,
    );
  }

  void _clearPendingDragSession({
    bool clearBloc = true,
    bool clearHighlight = false,
  }) {
    if (!clearBloc) return;
    final bloc = context.read<SheetSelectorBloc>();
    if (bloc.state.pendingLongPressSheetId != null) {
      bloc.add(const SheetSelectorEvent.sheetLongPressPendingCleared());
    }
    if (clearHighlight) {
      bloc.add(const SheetSelectorEvent.setHighlightedSheet(null));
    }
  }

  bool _shouldIgnorePointerCancelDuringMenuHandoff(SheetSelectorState state) {
    return state.contextMenuSheetId != null &&
        state.dragSourceSheetId == null &&
        !state.contextMenuDismissedByDrag;
  }

  ({String sheetId, Offset startGlobal, Offset anchorOffset})?
  _resolvePendingDragSession(SheetSelectorState state) {
    final sheetId = state.pendingLongPressSheetId;
    final startGlobal = state.pendingLongPressStartGlobal;
    final anchorOffset = state.pendingLongPressAnchorOffset;
    if (sheetId == null || startGlobal == null || anchorOffset == null) {
      return null;
    }
    return (
      sheetId: sheetId,
      startGlobal: startGlobal,
      anchorOffset: anchorOffset,
    );
  }

  void _onSheetLongPressStart(
    DrawingSheet sheet,
    LongPressStartDetails details,
  ) {
    final bloc = context.read<SheetSelectorBloc>();
    _dismissContextMenu();
    bloc
      ..add(SheetSelectorEvent.setHighlightedSheet(sheet.id))
      ..add(
        SheetSelectorEvent.sheetLongPressPending(
          sheetId: sheet.id,
          anchorOffset: details.localPosition,
          startGlobal: details.globalPosition,
        ),
      );
  }

  void _onPendingLongPressPointerMove(Offset globalPosition) {
    final selectorState = context.read<SheetSelectorBloc>().state;
    if (selectorState.contextMenuDismissedByDrag ||
        selectorState.dragSourceSheetId != null) {
      _handleDragPointerMove(globalPosition);
      return;
    }

    final pending = _resolvePendingDragSession(selectorState);
    if (pending == null) {
      return;
    }

    final distance = (globalPosition - pending.startGlobal).distance;
    if (distance < DashboardSheetDragUtils.dragStartThreshold) {
      return;
    }

    final sheet = widget.sheets
        .where((entry) => entry.id == pending.sheetId)
        .firstOrNull;
    if (sheet == null) {
      return;
    }

    _startSheetDrag(
      sheet: sheet,
      globalPosition: globalPosition,
      anchorOffset: pending.anchorOffset,
    );
  }

  void _onDragDialogPointerUp(PointerUpEvent event) {
    final selectorState = context.read<SheetSelectorBloc>().state;
    if (selectorState.contextMenuDismissedByDrag ||
        selectorState.dragSourceSheetId != null) {
      _handleDragPointerUp(event);
      return;
    }
    _onPendingLongPressPointerUp();
  }

  void _handleSheetSelected(DrawingSheet sheet) {
    if (context.read<SheetSelectorBloc>().state.contextMenuSheetId != null) {
      _dismissContextMenu();
      return;
    }
    widget.onSheetSelected?.call(sheet);
  }

  void _onPendingLongPressPointerUp() {
    if (context.read<SheetSelectorBloc>().state.contextMenuDismissedByDrag) {
      return;
    }
    _clearPendingDragSession();
  }

  void _onPendingLongPressPointerCancel(PointerCancelEvent event) {
    final selectorState = context.read<SheetSelectorBloc>().state;
    if (_shouldIgnorePointerCancelDuringMenuHandoff(selectorState)) {
      return;
    }
    if (selectorState.contextMenuDismissedByDrag ||
        selectorState.dragSourceSheetId != null) {
      _handleDragPointerCancel();
      return;
    }
    _clearPendingDragSession(clearHighlight: true);
    _dismissContextMenu();
  }

  void _onSheetLongPressCancel(DrawingSheet sheet) {
    final selectorState = context.read<SheetSelectorBloc>().state;
    if (selectorState.contextMenuSheetId != null ||
        selectorState.pendingLongPressSheetId != null ||
        selectorState.contextMenuDismissedByDrag) {
      return;
    }
    context.read<SheetSelectorBloc>().add(
      const SheetSelectorEvent.setHighlightedSheet(null),
    );
  }

  void _handleDragPointerMove(Offset globalPosition) {
    _maybeAutoScroll(globalPosition);
    _maybeExpandFolderOnDrag(globalPosition);
    _withLocalPosition(globalPosition, (local) {
      context.read<SheetSelectorBloc>().add(
        SheetSelectorEvent.sheetDragPointerMoved(
          localPosition: local,
          globalPosition: globalPosition,
          folders: widget.folders,
        ),
      );
    });
  }

  void _finishDragSession() {
    final fromDrag = context
        .read<SheetSelectorBloc>()
        .state
        .contextMenuDismissedByDrag;
    _dismissContextMenu(fromDrag: fromDrag);
    _lastDragLocalPosition = null;
  }

  void _handleDragPointerUp(PointerUpEvent event) {
    _stopAutoScroll();
    _withLocalPosition(event.position, (local) {
      context.read<SheetSelectorBloc>().add(
        SheetSelectorEvent.sheetDragDropped(
          localPosition: local,
          globalPosition: event.position,
          folders: widget.folders,
        ),
      );
    });
    _finishDragSession();
  }

  void _handleDragPointerCancel() {
    _stopAutoScroll();
    context.read<SheetSelectorBloc>().add(
      const SheetSelectorEvent.sheetDragEnded(),
    );
    _finishDragSession();
  }

  void _startSheetDrag({
    required DrawingSheet sheet,
    required Offset globalPosition,
    required Offset anchorOffset,
  }) {
    context.read<SheetSelectorBloc>().add(
      const SheetSelectorEvent.sheetContextMenuDragHandoff(),
    );

    _withLocalPosition(globalPosition, (local) {
      context.read<SheetSelectorBloc>()
        ..add(
          SheetSelectorEvent.sheetDragStarted(
            sheetId: sheet.id,
            localPosition: local,
            anchorOffset: anchorOffset,
          ),
        )
        ..add(
          SheetSelectorEvent.sheetDragPointerMoved(
            localPosition: local,
            globalPosition: globalPosition,
            folders: widget.folders,
          ),
        );
    });
  }

  void _withLocalPosition(
    Offset globalPosition,
    void Function(Offset localPosition) onLocal,
  ) {
    final local = DashboardWidgetLayoutUtils.globalToLocalInBox(
      box: _scrollContentKey.currentContext?.findRenderObject() as RenderBox?,
      globalPosition: globalPosition,
    );
    if (local == null) {
      if (_lastDragLocalPosition != null) {
        onLocal(_lastDragLocalPosition!);
      }
      return;
    }
    _lastDragLocalPosition = local;
    onLocal(local);
  }

  void _maybeAutoScroll(Offset globalPosition) {
    final viewportBox =
        _scrollViewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewportBox == null) return;
    final local = viewportBox.globalToLocal(globalPosition);
    _autoScrollDelta = DashboardSheetDragUtils.resolveAutoScrollDelta(
      localYInViewport: local.dy,
      viewportHeight: viewportBox.size.height,
    );
    if (_autoScrollDelta == 0) {
      _stopAutoScroll();
      return;
    }
    _autoScrollTimer ??= Timer.periodic(const Duration(milliseconds: 16), (_) {
      DashboardSheetDragUtils.applyAutoScrollStep(
        controller: _scrollController,
        delta: _autoScrollDelta,
      );
    });
  }

  void _stopAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    _autoScrollDelta = 0;
  }

  void _maybeExpandFolderOnDrag(Offset globalPosition) {
    final folderId = DashboardSheetDragUtils.hitCollapsedFolderExpandTrigger(
      globalPosition: globalPosition,
      folders: widget.folders,
      expandTriggerKeys: DashboardSheetUtils.folderExpandTriggerKeys,
    );
    if (folderId == null) return;
    final folder = widget.folders
        .where((entry) => entry.id == folderId)
        .firstOrNull;
    if (folder == null || folder.isExpanded) return;
    widget.onToggleFolderExpanded?.call(folder);
  }

  bool _shouldShowContextMenuDismissBarrier(SheetSelectorState dragState) {
    return dragState.contextMenuSheetId != null &&
        !dragState.hideContextMenuPanel &&
        !dragState.contextMenuDismissedByDrag;
  }

  @override
  Widget build(BuildContext context) {
    final isSearching = widget.searchQuery.trim().isNotEmpty;
    final searchResults = isSearching
        ? DashboardSheetUtils.filterSheets(widget.sheets, widget.searchQuery)
        : const <DrawingSheet>[];
    final screenSize = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.viewPaddingOf(context).top;
    final maxHeight =
        screenSize.height * DashboardConstants.sheetSelectorOverlayMaxHeightFactor;

    return BlocBuilder<SheetSelectorBloc, SheetSelectorState>(
        buildWhen: (previous, current) =>
            previous.dragSourceSheetId != current.dragSourceSheetId ||
            previous.dragLocalPosition != current.dragLocalPosition ||
            previous.dragAnchorOffset != current.dragAnchorOffset ||
            previous.hoverDropFolderId != current.hoverDropFolderId ||
            previous.hoverDropInsertIndex != current.hoverDropInsertIndex ||
            previous.isDropGapEngaged != current.isDropGapEngaged ||
            previous.highlightedSheetId != current.highlightedSheetId ||
            previous.contextMenuSheetId != current.contextMenuSheetId ||
            previous.contextMenuDismissedByDrag !=
                current.contextMenuDismissedByDrag ||
            previous.hideContextMenuPanel != current.hideContextMenuPanel ||
            previous.suppressContextMenuDismiss !=
                current.suppressContextMenuDismiss,
        builder: (context, dragState) {
          final isTrackingDrag =
              dragState.dragSourceSheetId != null ||
              dragState.suppressContextMenuDismiss;

          return Container(
            width: screenSize.width,
            height: maxHeight,
            padding: EdgeInsets.fromLTRB(16, 16 + topInset, 16, 16),
            decoration: const BoxDecoration(
              color: mainWhite,
              border: Border(bottom: BorderSide(color: mainMid)),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListenableBuilder(
                      listenable: _scrollController,
                      builder: (context, _) {
                        return SheetSelectorHeader(
                          onClose: widget.onClose,
                          allSheets: widget.sheets,
                          searchController: _searchController,
                          onCreateSheet: () => widget.onCreateSheet?.call(null),
                          onCreateFolder: widget.onCreateFolder,
                          canScrollUp: _scrollController.canStepScrollUp,
                          onScrollUp: _scrollToTop,
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      key: _scrollViewportKey,
                      child: _buildSheetScrollArea(
                        isTrackingDrag: isTrackingDrag,
                        isSearching: isSearching,
                        searchResults: searchResults,
                        dragState: dragState,
                      ),
                    ),
                  ],
                ),
                if (dragState.contextMenuSheetId != null)
                  BlocSelector<SheetSelectorBloc, SheetSelectorState, bool>(
                    selector: (state) =>
                        state.hideContextMenuPanel ||
                        state.contextMenuDismissedByDrag,
                    builder: (context, hideMenuPanel) {
                      if (hideMenuPanel) {
                        return const SizedBox.shrink();
                      }
                      return SheetContextMenu(
                        anchorKey: DashboardSheetUtils.sheetCardKeyFor(
                          dragState.contextMenuSheetId!,
                          owner: widget.sheetCardKeySeed,
                        ),
                        showMoveOption: true,
                        showDeleteOption: widget.sheets.length > 1,
                        onActionSelected: (action) =>
                            _closeContextMenu(action: action),
                      );
                    },
                  ),
                Positioned.fill(
                  key: _layerKey,
                  child: IgnorePointer(
                    child: SheetSelectorDragGhost(
                      layerKey: _layerKey,
                      scrollContentKey: _scrollContentKey,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
    );
  }

  Widget _buildSheetScrollArea({
    required bool isTrackingDrag,
    required bool isSearching,
    required List<DrawingSheet> searchResults,
    required SheetSelectorState dragState,
  }) {
    return Stack(
      children: [
        CustomScrollView(
          key: _scrollContentKey,
          controller: _scrollController,
          physics: isTrackingDrag
              ? const NeverScrollableScrollPhysics()
              : const AlwaysScrollableScrollPhysics(),
          slivers: isSearching
              ? _buildSearchSlivers(context, searchResults, dragState)
              : _buildDefaultSlivers(context, widget.sheets, dragState),
        ),
        if (_shouldShowContextMenuDismissBarrier(dragState))
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _dismissContextMenu,
              child: const SizedBox.expand(),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildDefaultSlivers(
    BuildContext context,
    List<DrawingSheet> sheets,
    SheetSelectorState dragState,
  ) {
    final unassignedSheets = DashboardSheetUtils.sheetsInFolder(
      sheets,
      folderId: null,
    );
    return [
      SheetSelectorGridSliver(
        sheets: unassignedSheets,
        allSheets: widget.sheets,
        folderId: null,
        selectedSheetId: widget.selectedSheetId,
        highlightedSheetId: dragState.dragSourceSheetId != null
            ? null
            : dragState.highlightedSheetId,
        dragSourceSheetId: dragState.dragSourceSheetId,
        hoverDropFolderId: dragState.hoverDropFolderId,
        hoverDropInsertIndex: dragState.hoverDropInsertIndex,
        isDropGapEngaged: dragState.isDropGapEngaged,
        onSheetSelected: _handleSheetSelected,
        onCreateSheet: widget.onCreateSheet ?? (_) {},
        onSheetLongPressStart: _onSheetLongPressStart,
        onSheetLongPressCancel: _onSheetLongPressCancel,
        onSheetGesturePointerMove: _onPendingLongPressPointerMove,
        onSheetGesturePointerUp: _onDragDialogPointerUp,
        onSheetGesturePointerCancel: _onPendingLongPressPointerCancel,
        sheetCardKeySeed: widget.sheetCardKeySeed,
      ),
      SheetFolderSectionsSliver(
        folders: widget.folders,
        sheets: widget.sheets,
        selectedSheetId: widget.selectedSheetId,
        highlightedSheetId: dragState.dragSourceSheetId != null
            ? null
            : dragState.highlightedSheetId,
        dragSourceSheetId: dragState.dragSourceSheetId,
        hoverDropFolderId: dragState.hoverDropFolderId,
        hoverDropInsertIndex: dragState.hoverDropInsertIndex,
        isDropGapEngaged: dragState.isDropGapEngaged,
        onSheetSelected: _handleSheetSelected,
        onCreateSheet: widget.onCreateSheet ?? (_) {},
        onSheetLongPressStart: _onSheetLongPressStart,
        onSheetLongPressCancel: _onSheetLongPressCancel,
        onSheetGesturePointerMove: _onPendingLongPressPointerMove,
        onSheetGesturePointerUp: _onDragDialogPointerUp,
        onSheetGesturePointerCancel: _onPendingLongPressPointerCancel,
        onToggleFolderExpanded: widget.onToggleFolderExpanded ?? (_) {},
        onFolderMenuTap: widget.onFolderMenuTap ?? (_) {},
        sheetCardKeySeed: widget.sheetCardKeySeed,
      ),
    ];
  }

  List<Widget> _buildSearchSlivers(
    BuildContext context,
    List<DrawingSheet> searchResults,
    SheetSelectorState dragState,
  ) {
    if (searchResults.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Text(
              context.l10n.sheetSearchEmpty,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: context.appThemeExt.textSecondary,
              ),
            ),
          ),
        ),
      ];
    }

    return [
      SheetSelectorGridSliver(
        sheets: searchResults,
        allSheets: widget.sheets,
        folderId: null,
        selectedSheetId: widget.selectedSheetId,
        highlightedSheetId: dragState.dragSourceSheetId != null
            ? null
            : dragState.highlightedSheetId,
        enableDrag: false,
        onSheetSelected: _handleSheetSelected,
        onCreateSheet: widget.onCreateSheet ?? (_) {},
        onSheetLongPressStart: _onSheetLongPressStart,
        onSheetLongPressCancel: _onSheetLongPressCancel,
        sheetCardKeySeed: widget.sheetCardKeySeed,
      ),
    ];
  }
}
