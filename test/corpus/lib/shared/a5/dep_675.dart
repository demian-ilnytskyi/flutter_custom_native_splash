import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:uuid/uuid.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class SheetSelectorBloc
    extends SafeBloc<SheetSelectorEvent, SheetSelectorState> {
  SheetSelectorBloc({required IDashboardRepository dashboardRepository})
    : _dashboardRepository = dashboardRepository,
      super(
        const SheetSelectorState(
          sheets: [],
          selectedSheetId: null,
          isOverlayVisible: false,
        ),
      ) {
    _syncRunner = DebouncedLatestTaskRunner(
      debounceDuration: DashboardConstants.syncDebounceDuration,
      task: _performSync,
    );
    _itemMutationRunner = DebouncedLatestTaskRunner(
      debounceDuration: DashboardConstants.syncDebounceDuration,
      task: _performItemMutationSync,
    );
    on<_InitializeSheets>(_onInitializeSheets);
    on<_LoadDashboard>(_onLoadDashboard);
    on<_ToggleOverlay>(_onToggleOverlay);
    on<_Search>(_onSearch);
    on<_SelectSheet>(_onSelectSheet);
    on<_CreateSheet>(_onCreateSheet);
    on<_RenameSheet>(_onRenameSheet);
    on<_MoveSheetToFolder>(_onMoveSheetToFolder);
    on<_SheetDragStarted>(_onSheetDragStarted);
    on<_SheetDragPointerMoved>(_onSheetDragPointerMoved);
    on<_SheetDragDropped>(_onSheetDragDropped);
    on<_SheetDragEnded>(_onSheetDragEnded);
    on<_SheetLongPressPending>(_onSheetLongPressPending);
    on<_SheetLongPressPendingCleared>(_onSheetLongPressPendingCleared);
    on<_SheetContextMenuDragHandoff>(_onSheetContextMenuDragHandoff);
    on<_SheetContextMenuDismissed>(_onSheetContextMenuDismissed);
    on<_DeleteSheet>(_onDeleteSheet);
    on<_CreateFolder>(_onCreateFolder);
    on<_RenameFolder>(_onRenameFolder);
    on<_DeleteFolder>(_onDeleteFolder);
    on<_SetHighlightedSheet>(_onSetHighlightedSheet);
    on<_UpdateItems>(_onUpdateItems);
    on<_RequestVisibleWindow>(_onRequestVisibleWindow);
    on<_UpdatePalettes>(_onUpdatePalettes);
    on<_RequestSheetPreviewUpdate>(_onRequestSheetPreviewUpdate);
    on<_ApplySheetPreviewUpdate>(_onApplySheetPreviewUpdate);
    on<_RegenerateSheetPreview>(_onRegenerateSheetPreview);
    on<_AfterCustomStickerDeleted>(_onAfterCustomStickerDeleted);
  }

  final IDashboardRepository _dashboardRepository;
  final uuid = const Uuid();
  final _lastPreviewHashBySheet = <String, String>{};
  late final DebouncedLatestTaskRunner<
    DashboardSyncPayload,
    Either<SomeFailure, bool>
  >
  _syncRunner;
  final _previewRunners =
      <String, DebouncedLatestTaskRunner<SheetPreviewPayload, SheetPreviewResult>>{};
  late final DebouncedLatestTaskRunner<int, Either<SomeFailure, bool>>
  _itemMutationRunner;
  final _pendingItemUpsertsBySheet = <String, Map<String, CanvasItem>>{};
  final _pendingDeletedItemIdsBySheet = <String, Set<String>>{};
  int _itemMutationRevision = 0;
  Timer? _searchDebounce;
  Completer<void>? _searchDebounceCompleter;

  Future<void> flushPendingSyncNow() async {
    if (isClosed) return;
    await _itemMutationRunner.flushNow();
    await Future.wait(_previewRunners.values.map((r) => r.flushNow()));
    await _syncRunner.flushNow();
  }

  @override
  Future<void> close() async {
    _cancelSearchDebounce();
    await _itemMutationRunner.flushNow();
    _itemMutationRunner.dispose();
    await Future.wait(_previewRunners.values.map((r) => r.flushNow()));
    for (final runner in _previewRunners.values) {
      runner.dispose();
    }
    await _syncRunner.flushNow();
    _syncRunner.dispose();
    return super.close();
  }

  void _onUpdatePalettes(
    _UpdatePalettes event,
    Emitter<SheetSelectorState> emit,
  ) {
    final resolvedActivePaletteId =
        event.activePaletteId ?? state.activePaletteId;
    emit(
      state.copyWith(
        palettes: event.palettes,
        activePaletteId: resolvedActivePaletteId,
        selectedPenColor: event.selectedPenColor ?? state.selectedPenColor,
        selectedPenColorIndex:
            event.selectedPenColorIndex ?? state.selectedPenColorIndex,
        selectedPenThickness:
            event.selectedPenThickness ?? state.selectedPenThickness,
        selectedPenFigure: event.selectedPenFigure ?? state.selectedPenFigure,
        selectedShapeFillColor:
            event.selectedShapeFillColor ?? state.selectedShapeFillColor,
        selectedShapeFillColorIndex:
            event.selectedShapeFillColorIndex ??
            state.selectedShapeFillColorIndex,
        selectedShapeBorderColor:
            event.selectedShapeBorderColor ?? state.selectedShapeBorderColor,
        selectedShapeBorderColorIndex:
            event.selectedShapeBorderColorIndex ??
            state.selectedShapeBorderColorIndex,
        selectedShapeType: event.selectedShapeType ?? state.selectedShapeType,
      ),
    );
    _sync(
      palettes: event.palettes,
      activePaletteId: resolvedActivePaletteId,
      selectedPenColor: event.selectedPenColor ?? state.selectedPenColor,
      selectedPenColorIndex:
          event.selectedPenColorIndex ?? state.selectedPenColorIndex,
      selectedPenThickness:
          event.selectedPenThickness ?? state.selectedPenThickness,
      selectedPenFigure: event.selectedPenFigure ?? state.selectedPenFigure,
      selectedShapeFillColor:
          event.selectedShapeFillColor ?? state.selectedShapeFillColor,
      selectedShapeFillColorIndex:
          event.selectedShapeFillColorIndex ??
          state.selectedShapeFillColorIndex,
      selectedShapeBorderColor:
          event.selectedShapeBorderColor ?? state.selectedShapeBorderColor,
      selectedShapeBorderColorIndex:
          event.selectedShapeBorderColorIndex ??
          state.selectedShapeBorderColorIndex,
      selectedShapeType: event.selectedShapeType ?? state.selectedShapeType,
      syncItems: false,
    );
  }

  void _onSetHighlightedSheet(
    _SetHighlightedSheet event,
    Emitter<SheetSelectorState> emit,
  ) {
    emit(state.copyWith(highlightedSheetId: event.sheetId));
  }

  Future<void> _onAfterCustomStickerDeleted(
    _AfterCustomStickerDeleted event,
    Emitter<SheetSelectorState> emit,
  ) async {
    var allCanvasItems = state.allCanvasItems;
    if (event.storagePath.isNotEmpty) {
      final purge = DashboardCanvasDataUtils.removeItemsByStickerStoragePath(
        allCanvasItems: allCanvasItems,
        itemChunkKeyBySheet: state.itemChunkKeyBySheet,
        storagePath: event.storagePath,
      );
      allCanvasItems = purge.allCanvasItems;
      if (purge.hasRemovals) {
        emit(
          state.copyWith(
            allCanvasItems: allCanvasItems,
            itemChunkKeyBySheet: purge.itemChunkKeyBySheet,
          ),
        );
        for (final entry in purge.deletesBySheet.entries) {
          _queueItemMutations(
            sheetId: entry.key,
            upserts: const [],
            deletedItemIds: entry.value,
          );
        }
      }
    }
    await _refreshPreviewsForSheets(
      emit,
      sheetIds: event.affectedSheetIds,
      allCanvasItems: allCanvasItems,
    );
  }

  void _onUpdateItems(_UpdateItems event, Emitter<SheetSelectorState> emit) {
    final sheetId = state.selectedSheetId;
    if (sheetId == null) return;

    final previousItemsForSheet = state.allCanvasItems
        .where((item) => item.sheetId == sheetId)
        .toList();
    final otherItems = state.allCanvasItems
        .where((item) => item.sheetId != sheetId)
        .toList();
    final updatedItems = [...otherItems, ...event.items];
    if (listEquals(state.allCanvasItems, updatedItems)) {
      return;
    }
    final isEdited = event.items.isNotEmpty;
    final updatedSheets = state.sheets.map((sheet) {
      if (sheet.id != sheetId || sheet.isEdited == isEdited) return sheet;
      return sheet.copyWith(isEdited: isEdited, updatedAt: DateTime.now());
    }).toList();

    final previousById = <String, CanvasItem>{
      for (final item in previousItemsForSheet) item.id: item,
    };
    final nextById = <String, CanvasItem>{
      for (final item in event.items) item.id: item,
    };
    final upserts = <CanvasItem>[];
    for (final entry in nextById.entries) {
      final previous = previousById[entry.key];
      if (previous != entry.value) upserts.add(entry.value);
    }
    final deletedItemIds = previousById.keys
        .where((itemId) => !nextById.containsKey(itemId))
        .toList();

    final sheetChunkMap = Map<String, String>.from(
      state.itemChunkKeyBySheet[sheetId] ?? const {},
    );
    for (final upsert in upserts) {
      sheetChunkMap[upsert.id] = DashboardCanvasDataUtils.chunkKeyForPosition(
        x: upsert.x,
        y: upsert.y,
      );
    }
    for (final deletedId in deletedItemIds) {
      sheetChunkMap.remove(deletedId);
    }
    final nextItemChunkKeyBySheet = Map<String, Map<String, String>>.from(
      state.itemChunkKeyBySheet,
    )..[sheetId] = sheetChunkMap;

    emit(
      state.copyWith(
        sheets: updatedSheets,
        allCanvasItems: updatedItems,
        itemChunkKeyBySheet: nextItemChunkKeyBySheet,
      ),
    );

    _queueItemMutations(
      sheetId: sheetId,
      upserts: upserts,
      deletedItemIds: deletedItemIds,
    );
    add(
      SheetSelectorEvent.requestSheetPreviewUpdate(
        sheetId: sheetId,
        items: event.items,
      ),
    );
    if (!listEquals(state.sheets, updatedSheets)) {
      _sync(sheets: updatedSheets, syncItems: false);
    }
  }

  Future<void> _onRequestVisibleWindow(
    _RequestVisibleWindow event,
    Emitter<SheetSelectorState> emit,
  ) async {
    final sheetId = event.sheetId;
    final visibleRect = event.visibleRect;
    const chunkSize = DashboardConstants.canvasChunkSize;
    const preloadRadius = DashboardConstants.canvasChunkPreloadRadius;
    const retainRadius = DashboardConstants.canvasChunkRetainRadius;
    final requiredChunkKeys = _requiredChunkKeysForRect(
      rect: visibleRect,
      chunkSize: chunkSize,
      preloadRadius: preloadRadius,
    );
    final loadedChunkKeys = Set<String>.from(
      state.loadedChunkKeysBySheet[sheetId] ?? const <String>{},
    );
    final missingChunkKeys = requiredChunkKeys.difference(loadedChunkKeys);

    var nextAllItems = List<CanvasItem>.from(state.allCanvasItems);
    final nextItemChunkMap = Map<String, String>.from(
      state.itemChunkKeyBySheet[sheetId] ?? const {},
    );
    final hadMissingChunkKeys = missingChunkKeys.isNotEmpty;

     if (missingChunkKeys.isNotEmpty) {
      final bounds = _boundsForChunkKeys(
        chunkKeys: missingChunkKeys,
        chunkSize: chunkSize,
      );
      final result = await _dashboardRepository.getDashboardItemsInBounds(
        sheetId: sheetId,
        bounds: bounds,
      );
      if (emit.isDone) return;
      final fetchedItemsOrNull = result.fold<List<CanvasItem>?>(
        (_) => null,
        (fetchedItems) => fetchedItems,
      );
      if (fetchedItemsOrNull == null) {
        // Keep current items/chunks untouched on transient fetch failures.
        return;
      }
      final fetchedItems = fetchedItemsOrNull;
      if (fetchedItems.isNotEmpty) {
        final currentById = <String, CanvasItem>{
          for (final item in nextAllItems) item.id: item,
        };
        for (final item in fetchedItems) {
          currentById[item.id] = item;
          nextItemChunkMap[item.id] =
              DashboardCanvasDataUtils.chunkKeyForPosition(
                x: item.x,
                y: item.y,
              );
        }
        nextAllItems = DashboardCanvasDataUtils.sortCanvasItemsByStackOrder(
          currentById.values.toList(),
        );
      }
      loadedChunkKeys.addAll(missingChunkKeys);
    }

    // Defer chunk eviction until the viewport is stable (no missing chunks).
    // This avoids brief unload/reload flashes during aggressive zoom jumps.
    if (!hadMissingChunkKeys) {
      final retainedChunkKeys = _requiredChunkKeysForRect(
        rect: visibleRect,
        chunkSize: chunkSize,
        preloadRadius: retainRadius,
      );
      final evictedChunkKeys = loadedChunkKeys.difference(retainedChunkKeys);
      if (evictedChunkKeys.isNotEmpty) {
        final pendingUpserts =
            _pendingItemUpsertsBySheet[sheetId] ?? const <String, CanvasItem>{};
        final protectedIds = pendingUpserts.keys.toSet();
        final evictedItemIds = nextItemChunkMap.entries
            .where(
              (entry) =>
                  evictedChunkKeys.contains(entry.value) &&
                  !protectedIds.contains(entry.key),
            )
            .map((entry) => entry.key)
            .toSet();
        if (evictedItemIds.isNotEmpty) {
          nextAllItems = nextAllItems
              .where((item) => !evictedItemIds.contains(item.id))
              .toList();
          nextItemChunkMap.removeWhere(
            (itemId, _) => evictedItemIds.contains(itemId),
          );
        }
        loadedChunkKeys.removeAll(evictedChunkKeys);
      }
    }

    final nextLoadedChunkKeysBySheet = Map<String, Set<String>>.from(
      state.loadedChunkKeysBySheet,
    )..[sheetId] = loadedChunkKeys;
    final nextItemChunkKeyBySheet = Map<String, Map<String, String>>.from(
      state.itemChunkKeyBySheet,
    )..[sheetId] = nextItemChunkMap;

    emit(
      state.copyWith(
        allCanvasItems: nextAllItems,
        loadedChunkKeysBySheet: nextLoadedChunkKeysBySheet,
        itemChunkKeyBySheet: nextItemChunkKeyBySheet,
      ),
    );
  }

  void _onInitializeSheets(
    _InitializeSheets event,
    Emitter<SheetSelectorState> emit,
  ) {
    emit(
      state.copyWith(
        sheets: event.initialSheets,
        selectedSheetId: event.initialSheets.isNotEmpty
            ? event.initialSheets.first.id
            : null,
      ),
    );
  }

  Future<void> _onLoadDashboard(
    _LoadDashboard event,
    Emitter<SheetSelectorState> emit,
  ) async {
    emit(state.copyWith(isLoadingDashboard: true));
    final result = await _dashboardRepository.getDashboardData(
      calendarDay: event.calendarDay,
      includeItems: false,
      includeSheets: !event.onlyPalettes,
    );
    if (emit.isDone) return;
    await result.fold(
      (failure) async {
        if (emit.isDone) return;
        emit(state.copyWith(isLoadingDashboard: false));
      },
      (data) async {
        final sheets = data.sheets;
        final items = data.items;
        final palettes = DashboardPaletteUtils.normalizeSystemPalettes(
          data.palettes,
        );
        final lastSelectedId = data.lastSelectedSheetId;
        final decodedPaletteState =
            DashboardPaletteUtils.decodeActivePaletteState(
              data.activePaletteId,
            );

        if (event.onlyPalettes) {
          if (emit.isDone) return;
          emit(
            state.copyWith(
              palettes: palettes,
              activePaletteId: decodedPaletteState.paletteId,
              selectedPenColor:
                  decodedPaletteState.selectedPenColor ??
                  state.selectedPenColor,
              selectedPenColorIndex: decodedPaletteState.selectedPenColorIndex,
              selectedPenThickness:
                  decodedPaletteState.selectedPenThickness ??
                  state.selectedPenThickness,
              selectedPenFigure:
                  decodedPaletteState.selectedPenFigure ??
                  state.selectedPenFigure,
              selectedShapeFillColor:
                  decodedPaletteState.selectedShapeFillColor ??
                  state.selectedShapeFillColor,
              selectedShapeFillColorIndex:
                  decodedPaletteState.selectedShapeFillColorIndex,
              selectedShapeBorderColor:
                  decodedPaletteState.selectedShapeBorderColor ??
                  state.selectedShapeBorderColor,
              selectedShapeBorderColorIndex:
                  decodedPaletteState.selectedShapeBorderColorIndex,
              selectedShapeType:
                  decodedPaletteState.selectedShapeType ??
                  state.selectedShapeType,
              isLoadingDashboard: false,
            ),
          );
          return;
        }

        if (sheets.isNotEmpty) {
          final effectiveSelectedId =
              (lastSelectedId != null &&
                  sheets.any((s) => s.id == lastSelectedId))
              ? lastSelectedId
              : sheets.first.id;

          if (emit.isDone) return;
          emit(
            state.copyWith(
              sheets: sheets,
              folders: data.folders,
              allCanvasItems:
                  DashboardCanvasDataUtils.sortCanvasItemsByStackOrder(items),
              palettes: palettes,
              loadedChunkKeysBySheet: const {},
              itemChunkKeyBySheet: const {},
              selectedSheetId: effectiveSelectedId,
              lastSelectedSheetId: effectiveSelectedId,
              activePaletteId: decodedPaletteState.paletteId,
              selectedPenColor:
                  decodedPaletteState.selectedPenColor ??
                  state.selectedPenColor,
              selectedPenColorIndex: decodedPaletteState.selectedPenColorIndex,
              selectedPenThickness:
                  decodedPaletteState.selectedPenThickness ??
                  state.selectedPenThickness,
              selectedPenFigure:
                  decodedPaletteState.selectedPenFigure ??
                  state.selectedPenFigure,
              selectedShapeFillColor:
                  decodedPaletteState.selectedShapeFillColor ??
                  state.selectedShapeFillColor,
              selectedShapeFillColorIndex:
                  decodedPaletteState.selectedShapeFillColorIndex,
              selectedShapeBorderColor:
                  decodedPaletteState.selectedShapeBorderColor ??
                  state.selectedShapeBorderColor,
              selectedShapeBorderColorIndex:
                  decodedPaletteState.selectedShapeBorderColorIndex,
              selectedShapeType:
                  decodedPaletteState.selectedShapeType ??
                  state.selectedShapeType,
              calendarDay: event.calendarDay,
              isLoadingDashboard: false,
            ),
          );
        } else {
          // Avoid calling add() from an async callback. When the user navigates
          // quickly (e.g. switching days fast), the bloc can be closed before
          // this request finishes, causing "Cannot add new events after close".
          if (emit.isDone) return;

          final newSheet = DrawingSheet(
            id: uuid.v4(),
            name: event.defaultSheetName ?? 'Dune linen sla',
            calendarDay: event.calendarDay,
            createdAt: DateTime.now(),
          );
          final updatedSheets = [newSheet];
          emit(
            state.copyWith(
              sheets: updatedSheets,
              folders: data.folders,
              selectedSheetId: newSheet.id,
              lastSelectedSheetId: newSheet.id,
              isOverlayVisible: false,
              allCanvasItems: const [],
              palettes: palettes,
              loadedChunkKeysBySheet: const {},
              itemChunkKeyBySheet: const {},
              activePaletteId: decodedPaletteState.paletteId,
              selectedPenColor:
                  decodedPaletteState.selectedPenColor ??
                  state.selectedPenColor,
              selectedPenColorIndex: decodedPaletteState.selectedPenColorIndex,
              selectedPenThickness:
                  decodedPaletteState.selectedPenThickness ??
                  state.selectedPenThickness,
              selectedPenFigure:
                  decodedPaletteState.selectedPenFigure ??
                  state.selectedPenFigure,
              selectedShapeFillColor:
                  decodedPaletteState.selectedShapeFillColor ??
                  state.selectedShapeFillColor,
              selectedShapeFillColorIndex:
                  decodedPaletteState.selectedShapeFillColorIndex,
              selectedShapeBorderColor:
                  decodedPaletteState.selectedShapeBorderColor ??
                  state.selectedShapeBorderColor,
              selectedShapeBorderColorIndex:
                  decodedPaletteState.selectedShapeBorderColorIndex,
              selectedShapeType:
                  decodedPaletteState.selectedShapeType ??
                  state.selectedShapeType,
              calendarDay: event.calendarDay,
              isLoadingDashboard: false,
            ),
          );
          await _sync(sheets: updatedSheets, syncItems: false);
        }
      },
    );
  }

  void _onToggleOverlay(
    _ToggleOverlay event,
    Emitter<SheetSelectorState> emit,
  ) {
    final isClosing = state.isOverlayVisible;
    emit(
      state.copyWith(
        isOverlayVisible: !state.isOverlayVisible,
        searchQuery: isClosing ? '' : state.searchQuery,
        contextMenuSheetId: isClosing ? null : state.contextMenuSheetId,
        highlightedSheetId: isClosing ? null : state.highlightedSheetId,
        suppressContextMenuDismiss:
            !isClosing && state.suppressContextMenuDismiss,
        hideContextMenuPanel: !isClosing && state.hideContextMenuPanel,
        contextMenuDismissedByDrag:
            !isClosing && state.contextMenuDismissedByDrag,
        pendingLongPressSheetId: isClosing
            ? null
            : state.pendingLongPressSheetId,
        pendingLongPressAnchorOffset: isClosing
            ? null
            : state.pendingLongPressAnchorOffset,
        pendingLongPressStartGlobal: isClosing
            ? null
            : state.pendingLongPressStartGlobal,
      ),
    );
    if (isClosing) {
      _cancelSearchDebounce();
    }
  }

  Future<void> _onSearch(
    _Search event,
    Emitter<SheetSelectorState> emit,
  ) async {
    _cancelSearchDebounce();

    if (event.query.isEmpty) {
      if (state.searchQuery.isNotEmpty) {
        emit(state.copyWith(searchQuery: ''));
      }
      return;
    }

    final completer = Completer<void>();
    _searchDebounceCompleter = completer;
    _searchDebounce = Timer(DashboardConstants.sheetSearchDebounce, () {
      if (!emit.isDone && !isClosed && state.searchQuery != event.query) {
        emit(state.copyWith(searchQuery: event.query));
      }
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    await completer.future;
  }

  void _safeCompleteSearchDebounceCompleter() {
    final completer = _searchDebounceCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  void _cancelSearchDebounce() {
    _searchDebounce?.cancel();
    _searchDebounce = null;
    _safeCompleteSearchDebounceCompleter();
    _searchDebounceCompleter = null;
  }

  Future<void> _onSelectSheet(
    _SelectSheet event,
    Emitter<SheetSelectorState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedSheetId: event.sheet.id,
        lastSelectedSheetId: event.sheet.id,
        isOverlayVisible: false,
        searchQuery: '',
      ),
    );
    _cancelSearchDebounce();
    await _sync(syncItems: false);
  }

  Future<void> _onCreateSheet(
    _CreateSheet event,
    Emitter<SheetSelectorState> emit,
  ) async {
    final sheetsInFolder = state.sheets
        .where((sheet) => sheet.folderId == event.folderId)
        .toList();
    final newSheet = DrawingSheet(
      id: uuid.v4(),
      name: event.name,
      calendarDay: state.calendarDay,
      folderId: event.folderId,
      sortOrder: sheetsInFolder.length,
      createdAt: DateTime.now(),
    );

    final updatedSheets = [...state.sheets, newSheet];
    emit(
      state.copyWith(
        sheets: updatedSheets,
        selectedSheetId: newSheet.id,
        lastSelectedSheetId: newSheet.id,
      ),
    );
    await _sync(sheets: updatedSheets, syncItems: false);
  }

  Future<void> _onCreateFolder(
    _CreateFolder event,
    Emitter<SheetSelectorState> emit,
  ) async {
    final newFolder = SheetFolder(
      id: uuid.v4(),
      name: event.name,
      sortOrder: state.folders.length,
      calendarDay: state.calendarDay,
    );
    final updatedFolders = [...state.folders, newFolder]
      ..sort((a, b) => a.name.compareTo(b.name));
    emit(state.copyWith(folders: updatedFolders));
    await _sync(folders: updatedFolders, syncItems: false);
  }

  Future<void> _onRenameFolder(
    _RenameFolder event,
    Emitter<SheetSelectorState> emit,
  ) async {
    final updatedFolders =
        state.folders
            .map(
              (folder) => folder.id == event.folderId
                  ? folder.copyWith(name: event.newName)
                  : folder,
            )
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    emit(state.copyWith(folders: updatedFolders));
    await _sync(folders: updatedFolders, syncItems: false);
  }

  Future<void> _onDeleteFolder(
    _DeleteFolder event,
    Emitter<SheetSelectorState> emit,
  ) async {
    final updatedFolders = state.folders
        .where((folder) => folder.id != event.folderId)
        .toList();
    final updatedSheets = state.sheets
        .map(
          (sheet) => sheet.folderId == event.folderId
              ? sheet.copyWith(folderId: null)
              : sheet,
        )
        .toList();
    emit(state.copyWith(folders: updatedFolders, sheets: updatedSheets));
    await _sync(
      folders: updatedFolders,
      sheets: updatedSheets,
      syncItems: false,
    );
  }

  Future<void> _onRenameSheet(
    _RenameSheet event,
    Emitter<SheetSelectorState> emit,
  ) async {
    final updatedSheets = state.sheets.map((sheet) {
      if (sheet.id == event.sheetId) {
        return sheet.copyWith(name: event.newName, updatedAt: DateTime.now());
      }
      return sheet;
    }).toList();

    emit(state.copyWith(sheets: updatedSheets));
    await _sync(sheets: updatedSheets, syncItems: false);
  }

  Future<void> _onDeleteSheet(
    _DeleteSheet event,
    Emitter<SheetSelectorState> emit,
  ) async {
    if (state.sheets.length <= 1) return;

    final updatedSheets = state.sheets
        .where((s) => s.id != event.sheetId)
        .toList();
    final newSelectedId =
        state.selectedSheetId == event.sheetId && updatedSheets.isNotEmpty
        ? updatedSheets.first.id
        : state.selectedSheetId;

    final updatedItems = state.allCanvasItems
        .where((item) => item.sheetId != event.sheetId)
        .toList();
    final updatedLoadedChunkKeys = Map<String, Set<String>>.from(
      state.loadedChunkKeysBySheet,
    )..remove(event.sheetId);
    final updatedItemChunkKeys = Map<String, Map<String, String>>.from(
      state.itemChunkKeyBySheet,
    )..remove(event.sheetId);
    _pendingItemUpsertsBySheet.remove(event.sheetId);
    _pendingDeletedItemIdsBySheet.remove(event.sheetId);
    _lastPreviewHashBySheet.remove(event.sheetId);
    _previewRunners.remove(event.sheetId)?.dispose();

    emit(
      state.copyWith(
        sheets: updatedSheets,
        allCanvasItems: updatedItems,
        loadedChunkKeysBySheet: updatedLoadedChunkKeys,
        itemChunkKeyBySheet: updatedItemChunkKeys,
        selectedSheetId: newSelectedId,
        lastSelectedSheetId: newSelectedId,
      ),
    );
    await _sync(sheets: updatedSheets, items: updatedItems, syncItems: false);
  }

  Future<void> _onMoveSheetToFolder(
    _MoveSheetToFolder event,
    Emitter<SheetSelectorState> emit,
  ) async {
    final updatedSheets = DashboardSheetDragUtils.applyMove(
      sheets: state.sheets,
      sheetId: event.sheetId,
      folderId: event.folderId,
      insertIndex: event.insertIndex,
    );
    emit(
      state.copyWith(
        sheets: updatedSheets,
        dragSourceSheetId: null,
        dragLocalPosition: null,
        dragAnchorOffset: null,
        hoverDropFolderId: null,
        hoverDropInsertIndex: null,
        isDropGapEngaged: false,
        highlightedSheetId: null,
      ),
    );
    await _sync(sheets: updatedSheets, syncItems: false);
  }

  void _onSheetDragStarted(
    _SheetDragStarted event,
    Emitter<SheetSelectorState> emit,
  ) {
    emit(
      state.copyWith(
        dragSourceSheetId: event.sheetId,
        dragLocalPosition: event.localPosition,
        dragAnchorOffset: event.anchorOffset,
        highlightedSheetId: null,
      ),
    );
  }

  void _onSheetLongPressPending(
    _SheetLongPressPending event,
    Emitter<SheetSelectorState> emit,
  ) {
    emit(
      state.copyWith(
        pendingLongPressSheetId: event.sheetId,
        pendingLongPressAnchorOffset: event.anchorOffset,
        pendingLongPressStartGlobal: event.startGlobal,
        contextMenuSheetId: event.sheetId,
        suppressContextMenuDismiss: false,
        hideContextMenuPanel: false,
        contextMenuDismissedByDrag: false,
      ),
    );
  }

  void _onSheetLongPressPendingCleared(
    _SheetLongPressPendingCleared event,
    Emitter<SheetSelectorState> emit,
  ) {
    emit(
      state.copyWith(
        pendingLongPressSheetId: null,
        pendingLongPressAnchorOffset: null,
        pendingLongPressStartGlobal: null,
      ),
    );
  }

  void _onSheetContextMenuDragHandoff(
    _SheetContextMenuDragHandoff event,
    Emitter<SheetSelectorState> emit,
  ) {
    emit(
      state.copyWith(
        pendingLongPressSheetId: null,
        pendingLongPressAnchorOffset: null,
        pendingLongPressStartGlobal: null,
        suppressContextMenuDismiss: true,
        hideContextMenuPanel: true,
        contextMenuDismissedByDrag: true,
      ),
    );
  }

  void _onSheetContextMenuDismissed(
    _SheetContextMenuDismissed event,
    Emitter<SheetSelectorState> emit,
  ) {
    emit(
      state.copyWith(
        suppressContextMenuDismiss: false,
        hideContextMenuPanel: false,
        contextMenuDismissedByDrag: false,
        contextMenuSheetId: null,
        pendingLongPressSheetId: null,
        pendingLongPressAnchorOffset: null,
        pendingLongPressStartGlobal: null,
      ),
    );
  }

  void _onSheetDragPointerMoved(
    _SheetDragPointerMoved event,
    Emitter<SheetSelectorState> emit,
  ) {
    if (state.dragSourceSheetId == null) return;

    final dropTarget = DashboardSheetDragUtils.resolveDropTargetAtGlobal(
      globalPosition: event.globalPosition,
      sheets: state.sheets,
      folders: event.folders,
      dragSourceSheetId: state.dragSourceSheetId,
      sheetCardKeys: DashboardSheetUtils.sheetCardKeys,
      emptySheetCardKeys: DashboardSheetUtils.emptySheetCardKeys,
      folderHeaderKeys: DashboardSheetUtils.folderHeaderKeys,
    );
    final currentTarget =
        state.hoverDropFolderId == null && state.hoverDropInsertIndex == null
        ? null
        : SheetDragDropTarget(
            folderId: state.hoverDropFolderId,
            insertIndex: state.hoverDropInsertIndex!,
          );
    final stabilizedTarget = DashboardSheetDragUtils.stabilizeHoverDropTarget(
      resolved: dropTarget,
      current: currentTarget,
    );

    final nextFolderId = stabilizedTarget?.folderId;
    final nextInsertIndex = stabilizedTarget?.insertIndex;
    final nextGapEngaged = DashboardSheetDragUtils.isGhostOverlappingDropGap(
      localPointerPosition: event.localPosition,
      pointerAnchorInSlot: state.dragAnchorOffset,
      scrollContentKey: DashboardSheetUtils.sheetSelectorScrollContentKey,
      dragGapKey: DashboardSheetUtils.dragGapKey,
    );

    emit(
      state.copyWith(
        dragLocalPosition: event.localPosition,
        hoverDropFolderId: nextFolderId,
        hoverDropInsertIndex: nextInsertIndex,
        isDropGapEngaged: nextGapEngaged,
      ),
    );
  }

  Future<void> _onSheetDragDropped(
    _SheetDragDropped event,
    Emitter<SheetSelectorState> emit,
  ) async {
    final sheetId = state.dragSourceSheetId;
    if (sheetId == null) return;

    final anchorOffset = state.dragAnchorOffset;
    final hoverTarget = state.hoverDropInsertIndex != null
        ? SheetDragDropTarget(
            folderId: state.hoverDropFolderId,
            insertIndex: state.hoverDropInsertIndex!,
          )
        : null;
    final resolvedAtPointer = DashboardSheetDragUtils.resolveDropTargetAtGlobal(
      globalPosition: event.globalPosition,
      sheets: state.sheets,
      folders: event.folders,
      dragSourceSheetId: sheetId,
      sheetCardKeys: DashboardSheetUtils.sheetCardKeys,
      emptySheetCardKeys: DashboardSheetUtils.emptySheetCardKeys,
      folderHeaderKeys: DashboardSheetUtils.folderHeaderKeys,
    );
    final dropTarget = DashboardSheetDragUtils.resolveDropTargetForRelease(
      resolvedAtPointer: resolvedAtPointer,
      hoverTarget: hoverTarget,
    );
    final isGapEngaged = DashboardSheetDragUtils.isGhostOverlappingDropGap(
      localPointerPosition: event.localPosition,
      pointerAnchorInSlot: anchorOffset,
      scrollContentKey: DashboardSheetUtils.sheetSelectorScrollContentKey,
      dragGapKey: DashboardSheetUtils.dragGapKey,
    );

    _emitSheetDragSessionCleared(emit);
    if (dropTarget == null || !isGapEngaged) {
      return;
    }

    add(
      SheetSelectorEvent.moveSheetToFolder(
        sheetId: sheetId,
        folderId: dropTarget.folderId,
        insertIndex: dropTarget.insertIndex,
      ),
    );
  }

  void _onSheetDragEnded(
    _SheetDragEnded event,
    Emitter<SheetSelectorState> emit,
  ) {
    if (state.dragSourceSheetId == null) return;
    _emitSheetDragSessionCleared(emit);
  }

  void _emitSheetDragSessionCleared(Emitter<SheetSelectorState> emit) {
    emit(
      state.copyWith(
        dragSourceSheetId: null,
        dragLocalPosition: null,
        dragAnchorOffset: null,
        hoverDropFolderId: null,
        hoverDropInsertIndex: null,
        isDropGapEngaged: false,
        highlightedSheetId: null,
      ),
    );
  }

  Future<void> _sync({
    List<SheetFolder>? folders,
    List<DrawingSheet>? sheets,
    List<CanvasItem>? items,
    List<ColorPalette>? palettes,
    String? activePaletteId,
    Color? selectedPenColor,
    int? selectedPenColorIndex,
    double? selectedPenThickness,
    Figures? selectedPenFigure,
    Color? selectedShapeFillColor,
    int? selectedShapeFillColorIndex,
    Color? selectedShapeBorderColor,
    int? selectedShapeBorderColorIndex,
    Shapes? selectedShapeType,
    bool syncItems = true,
  }) async {
    if (isClosed) return;

    final effectiveSheets = sheets ?? state.sheets;
    if (effectiveSheets.isEmpty) return;

    final effectiveItems = syncItems
        ? (items ?? state.allCanvasItems)
              .where((item) => effectiveSheets.any((s) => s.id == item.sheetId))
              .toList()
        : const <CanvasItem>[];

    final resolvedActivePaletteId = activePaletteId ?? state.activePaletteId;
    final encodedActivePaletteState = resolvedActivePaletteId == null
        ? null
        : DashboardPaletteUtils.encodeActivePaletteState(
            DrawingToolsData(
              paletteId: resolvedActivePaletteId,
              selectedPenColor: selectedPenColor ?? state.selectedPenColor,
              selectedPenColorIndex:
                  selectedPenColorIndex ?? state.selectedPenColorIndex,
              selectedPenThickness:
                  selectedPenThickness ?? state.selectedPenThickness,
              selectedPenFigure: selectedPenFigure ?? state.selectedPenFigure,
              selectedShapeFillColor:
                  selectedShapeFillColor ?? state.selectedShapeFillColor,
              selectedShapeFillColorIndex:
                  selectedShapeFillColorIndex ??
                  state.selectedShapeFillColorIndex,
              selectedShapeBorderColor:
                  selectedShapeBorderColor ?? state.selectedShapeBorderColor,
              selectedShapeBorderColorIndex:
                  selectedShapeBorderColorIndex ??
                  state.selectedShapeBorderColorIndex,
              selectedShapeType: selectedShapeType ?? state.selectedShapeType,
            ),
          );

    await _syncRunner.schedule(
      DashboardSyncPayload(
        folders: folders ?? state.folders,
        sheets: effectiveSheets,
        items: effectiveItems,
        palettes: palettes ?? state.palettes,
        lastSelectedSheetId: state.selectedSheetId,
        activePaletteId: encodedActivePaletteState,
        calendarDay: state.calendarDay,
        syncItems: syncItems,
      ),
    );
  }

  Future<Either<SomeFailure, bool>> _performSync(
    DashboardSyncPayload payload,
  ) async {
    final result = await _dashboardRepository.syncDashboardData(
      folders: payload.folders,
      sheets: payload.sheets,
      items: payload.items,
      palettes: payload.palettes,
      lastSelectedSheetId: payload.lastSelectedSheetId,
      activePaletteId: payload.activePaletteId,
      calendarDay: payload.calendarDay,
      syncItems: payload.syncItems,
    );
    return result;
  }

  void _queueItemMutations({
    required String sheetId,
    required List<CanvasItem> upserts,
    required List<String> deletedItemIds,
  }) {
    if (upserts.isEmpty && deletedItemIds.isEmpty) return;
    final pendingUpserts = _pendingItemUpsertsBySheet.putIfAbsent(
      sheetId,
      () => <String, CanvasItem>{},
    );
    final pendingDeletes = _pendingDeletedItemIdsBySheet.putIfAbsent(
      sheetId,
      () => <String>{},
    );

    for (final item in upserts) {
      pendingUpserts[item.id] = item;
      pendingDeletes.remove(item.id);
    }
    for (final itemId in deletedItemIds) {
      pendingUpserts.remove(itemId);
      pendingDeletes.add(itemId);
    }

    _itemMutationRevision += 1;
    _itemMutationRunner.schedule(_itemMutationRevision);
  }

  Future<Either<SomeFailure, bool>> _performItemMutationSync(
    int revision,
  ) async {
    if (revision < 0) {
      return const Right(true);
    }
    var hadFailure = false;
    final sheetIds = {
      ..._pendingItemUpsertsBySheet.keys,
      ..._pendingDeletedItemIdsBySheet.keys,
    };
    for (final sheetId in sheetIds) {
      final upsertsMap =
          _pendingItemUpsertsBySheet[sheetId] ?? const <String, CanvasItem>{};
      final deletesSet =
          _pendingDeletedItemIdsBySheet[sheetId] ?? const <String>{};
      final upserts = upsertsMap.values.toList();
      final deletedIds = deletesSet.toList();
      if (upserts.isEmpty && deletedIds.isEmpty) continue;

      final result = await _dashboardRepository.syncDashboardItemMutations(
        sheetId: sheetId,
        upserts: upserts,
        deletedItemIds: deletedIds,
      );
      result.fold((_) => hadFailure = true, (_) {
        final currentUpserts = _pendingItemUpsertsBySheet[sheetId];
        if (currentUpserts != null) {
          for (final item in upserts) {
            final latest = currentUpserts[item.id];
            if (latest == item) {
              currentUpserts.remove(item.id);
            }
          }
          if (currentUpserts.isEmpty) {
            _pendingItemUpsertsBySheet.remove(sheetId);
          }
        }
        final currentDeletes = _pendingDeletedItemIdsBySheet[sheetId];
        if (currentDeletes != null) {
          currentDeletes.removeAll(deletedIds);
          if (currentDeletes.isEmpty) {
            _pendingDeletedItemIdsBySheet.remove(sheetId);
          }
        }
      });
    }
    return hadFailure ? const Left(SomeFailure.serverError) : const Right(true);
  }

  static Set<String> _requiredChunkKeysForRect({
    required Rect rect,
    required double chunkSize,
    required int preloadRadius,
  }) {
    final minChunkX = (rect.left / chunkSize).floor() - preloadRadius;
    final maxChunkX = (rect.right / chunkSize).floor() + preloadRadius;
    final minChunkY = (rect.top / chunkSize).floor() - preloadRadius;
    final maxChunkY = (rect.bottom / chunkSize).floor() + preloadRadius;
    final chunkKeys = <String>{};
    for (var chunkX = minChunkX; chunkX <= maxChunkX; chunkX++) {
      for (var chunkY = minChunkY; chunkY <= maxChunkY; chunkY++) {
        chunkKeys.add('$chunkX:$chunkY');
      }
    }
    return chunkKeys;
  }

  static Rect _boundsForChunkKeys({
    required Set<String> chunkKeys,
    required double chunkSize,
  }) {
    var minChunkX = 0;
    var maxChunkX = 0;
    var minChunkY = 0;
    var maxChunkY = 0;
    var isFirst = true;

    for (final chunkKey in chunkKeys) {
      final parts = chunkKey.split(':');
      if (parts.length != 2) continue;
      final chunkX = int.tryParse(parts[0]);
      final chunkY = int.tryParse(parts[1]);
      if (chunkX == null || chunkY == null) continue;
      if (isFirst) {
        minChunkX = chunkX;
        maxChunkX = chunkX;
        minChunkY = chunkY;
        maxChunkY = chunkY;
        isFirst = false;
      } else {
        if (chunkX < minChunkX) minChunkX = chunkX;
        if (chunkX > maxChunkX) maxChunkX = chunkX;
        if (chunkY < minChunkY) minChunkY = chunkY;
        if (chunkY > maxChunkY) maxChunkY = chunkY;
      }
    }

    return Rect.fromLTRB(
      minChunkX * chunkSize,
      minChunkY * chunkSize,
      (maxChunkX + 1) * chunkSize,
      (maxChunkY + 1) * chunkSize,
    );
  }

  Future<void> _onRequestSheetPreviewUpdate(
    _RequestSheetPreviewUpdate event,
    Emitter<SheetSelectorState> emit,
  ) async {
    try {
      final result = await _previewRunnerForSheet(event.sheetId).schedule(
        _previewPayloadForSheet(sheetId: event.sheetId, items: event.items),
      );
      if (isClosed) return;
      _applySheetPreviewUpdateFromResult(
        emit,
        sheetId: event.sheetId,
        result: result,
      );
    } catch (_) {
      // Preview update is best-effort and should never block canvas sync.
    }
  }

  Future<void> _onRegenerateSheetPreview(
    _RegenerateSheetPreview event,
    Emitter<SheetSelectorState> emit,
  ) async {
    _lastPreviewHashBySheet.remove(event.sheetId);
    final items = state.allCanvasItems
        .where((item) => item.sheetId == event.sheetId)
        .toList(growable: false);
    try {
      final result = await _performPreviewUpdate(
        _previewPayloadForSheet(sheetId: event.sheetId, items: items),
      );
      if (isClosed) return;
      _applySheetPreviewUpdateFromResult(
        emit,
        sheetId: event.sheetId,
        result: result,
      );
    } catch (_) {
      // Preview regeneration is best-effort and should never block the UI.
    }
  }

  void _onApplySheetPreviewUpdate(
    _ApplySheetPreviewUpdate event,
    Emitter<SheetSelectorState> emit,
  ) {
    _applySheetPreviewUpdateFromResult(
      emit,
      sheetId: event.sheetId,
      result: SheetPreviewResult(
        sheetId: event.sheetId,
        thumbnailUrl: event.thumbnailUrl,
        previewHash: event.previewHash,
        unchanged: event.unchanged,
        cleared: event.cleared,
      ),
    );
  }

  void _applySheetPreviewUpdateFromResult(
    Emitter<SheetSelectorState> emit, {
    required String sheetId,
    required SheetPreviewResult result,
  }) {
    if (result.unchanged) {
      if (result.previewHash != null) {
        _lastPreviewHashBySheet[sheetId] = result.previewHash!;
      }
      return;
    }

    if (result.cleared) {
      _lastPreviewHashBySheet.remove(sheetId);
    } else if (result.previewHash != null) {
      _lastPreviewHashBySheet[sheetId] = result.previewHash!;
    }

    final updatedSheets = state.sheets.map((sheet) {
      if (sheet.id != sheetId) return sheet;
      return sheet.copyWith(thumbnailUrl: result.thumbnailUrl);
    }).toList();

    if (listEquals(state.sheets, updatedSheets)) return;
    emit(state.copyWith(sheets: updatedSheets));
    _sync(sheets: updatedSheets, syncItems: false);
  }

  Future<SheetPreviewResult> _performPreviewUpdate(
    SheetPreviewPayload payload,
  ) {
    return DashboardPreviewUtils.performSheetPreviewUpdate(
      repository: _dashboardRepository,
      payload: payload,
      lastPreviewHashBySheet: _lastPreviewHashBySheet,
    );
  }

  DebouncedLatestTaskRunner<SheetPreviewPayload, SheetPreviewResult>
  _previewRunnerForSheet(String sheetId) {
    return _previewRunners.putIfAbsent(
      sheetId,
      () => DebouncedLatestTaskRunner(
        debounceDuration: DashboardConstants.sheetPreviewDebounceDuration,
        task: _performPreviewUpdate,
        retryOnError: (_) => false,
      ),
    );
  }

  SheetPreviewPayload _previewPayloadForSheet({
    required String sheetId,
    required List<CanvasItem> items,
  }) {
    return SheetPreviewPayload(
      sheetId: sheetId,
      items: items,
      hadThumbnail: state.sheets.any(
        (s) => s.id == sheetId && s.thumbnailUrl != null,
      ),
    );
  }

  /// Sequential previews — [DebouncedLatestTaskRunner] shares one result
  /// across all pending tasks.
  Future<void> _refreshPreviewsForSheets(
    Emitter<SheetSelectorState> emit, {
    required List<String> sheetIds,
    required List<CanvasItem> allCanvasItems,
  }) async {
    for (final sheetId in sheetIds) {
      if (isClosed) return;
      _lastPreviewHashBySheet.remove(sheetId);
      try {
        final result = await _performPreviewUpdate(
          _previewPayloadForSheet(
            sheetId: sheetId,
            items: allCanvasItems
                .where((item) => item.sheetId == sheetId)
                .toList(growable: false),
          ),
        );
        if (isClosed) return;
        _applySheetPreviewUpdateFromResult(
          emit,
          sheetId: sheetId,
          result: result,
        );
      } catch (_) {
        // Preview update is best-effort and should never block canvas sync.
      }
    }
  }
}
