import 'dart:async';

import 'package:flutter/material.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_673.dart';
import '../../shared/a5/dep_675.dart';
import '../../shared/a5/dep_741.dart';
import '../../shared/a5/dep_744.dart';
import '../../shared/a5/dep_755.dart';
import '../../shared/a5/dep_763.dart';
import '../../shared/a5/dep_764.dart';
import '../../shared/a5/dep_770.dart';
import '../../shared/a5/dep_728.dart';
import '../../shared/a5/dep_729.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    this.startWithWidgetsSidebarClosed = false,
    this.sheetCardKeySeed,
    super.key,
  });

  final bool startWithWidgetsSidebarClosed;

  /// Distinguishes this screen's sheet-card GlobalKeys from another
  /// simultaneously-mounted [DashboardScreen] (e.g. the tutorial overlay's
  /// underlying dashboard during the route cross-fade when finishing the
  /// tutorial), so they never collide on the same key.
  final Object? sheetCardKeySeed;

  @override
  Widget build(BuildContext context) => AppScaffold(
        useSafeArea: false,
        resizeToAvoidBottomInset: false,
        body: DashboardBlocProvider(
          startWithWidgetsSidebarClosed: startWithWidgetsSidebarClosed,
          child: Stack(
            children: [
              Positioned.fill(
                child: BlocSelector<CanvasBloc, CanvasState, double>(
                  selector: (state) => state.scale,
                  builder: (context, scale) =>
                      DashboardDottedBackground(scale: scale),
                ),
              ),
              Row(
                children: [
                  const NavigationWidget(screen: AppRoutes.dashboard),
                  Expanded(
                    child: AnimatedPadding(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: const DashboardBody(),
                    ),
                  ),
                ],
              ),
              _SheetOverlay(sheetCardKeySeed: sheetCardKeySeed),
              const WidgetSelectionOverlay(),
            ],
          ),
        ),
      );
}

class _SheetOverlay extends StatefulWidget {
  const _SheetOverlay({this.sheetCardKeySeed});

  final Object? sheetCardKeySeed;

  @override
  State<_SheetOverlay> createState() => _SheetOverlayState();
}

class _SheetOverlayState extends State<_SheetOverlay> {
  Timer? _resetExpansionTimer;

  @override
  void dispose() {
    _resetExpansionTimer?.cancel();
    super.dispose();
  }

  void _resetExpansionForActiveSheet(String? activeSheetFolderId) {
    context.read<SheetFoldersBloc>().add(
          SheetFoldersEvent.resetExpansionForActiveSheet(activeSheetFolderId),
        );
  }

  void _handleOverlayVisibilityChanged(SheetSelectorState state) {
    final activeSheetFolderId = state.sheets
        .where((sheet) => sheet.id == state.selectedSheetId)
        .firstOrNull
        ?.folderId;

    _resetExpansionTimer?.cancel();
    if (state.isOverlayVisible) {
      _resetExpansionForActiveSheet(activeSheetFolderId);
      return;
    }

    _resetExpansionTimer = Timer(
      DashboardConstants.sheetSelectorOverlayCloseDuration,
      () {
        if (!mounted) return;
        if (context.read<SheetSelectorBloc>().state.isOverlayVisible) return;
        _resetExpansionForActiveSheet(activeSheetFolderId);
      },
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<SheetSelectorBloc, SheetSelectorState>(
        listenWhen: (previous, current) =>
            previous.isOverlayVisible != current.isOverlayVisible,
        listener: (context, state) => _handleOverlayVisibilityChanged(state),
        buildWhen: (previous, current) =>
            previous.sheets != current.sheets ||
            previous.isOverlayVisible != current.isOverlayVisible ||
            previous.selectedSheetId != current.selectedSheetId ||
            previous.highlightedSheetId != current.highlightedSheetId ||
            previous.searchQuery != current.searchQuery,
        builder: (context, sheetState) {
          if (sheetState.sheets.isEmpty) return const SizedBox.shrink();

          final screenHeight = MediaQuery.sizeOf(context).height;
          final hiddenTop = -screenHeight;

          return BlocSelector<SheetFoldersBloc, SheetFoldersState,
              List<SheetFolder>>(
            selector: (state) => state.folders,
            builder: (context, folders) => IgnorePointer(
              ignoring: !sheetState.isOverlayVisible,
              child: Stack(
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 350),
                    opacity: sheetState.isOverlayVisible ? 1.0 : 0.0,
                    child: GestureDetector(
                      onTap: () => context.read<SheetSelectorBloc>().add(
                            const SheetSelectorEvent.toggleOverlay(),
                          ),
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: black.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration:
                        DashboardConstants.sheetSelectorOverlayCloseDuration,
                    curve: sheetState.isOverlayVisible
                        ? Curves.easeOutCubic
                        : Curves.easeInCubic,
                    top: sheetState.isOverlayVisible ? 0 : hiddenTop,
                    left: 0,
                    right: 0,
                    child: SheetSelectorOverlay(
                      sheetCardKeySeed: widget.sheetCardKeySeed,
                      isVisible: sheetState.isOverlayVisible,
                      sheets: sheetState.sheets,
                      folders: folders,
                      searchQuery: sheetState.searchQuery,
                      selectedSheetId: sheetState.selectedSheetId,
                      highlightedSheetId: sheetState.highlightedSheetId,
                      onSheetSelected: (sheet) => context
                          .read<SheetSelectorBloc>()
                          .add(SheetSelectorEvent.selectSheet(sheet)),
                      onCreateSheet: (folderId) =>
                          DashboardBody.handleCreateSheet(
                        context,
                        sheetState.sheets,
                        folderId: folderId,
                      ),
                      onCreateFolder: () =>
                          DashboardBody.handleCreateFolder(context),
                      onToggleFolderExpanded: (folder) => context
                          .read<SheetFoldersBloc>()
                          .add(
                            SheetFoldersEvent.toggleFolderExpanded(folder.id),
                          ),
                      onFolderMenuTap: (folder) =>
                          DashboardBody.handleFolderMenuTap(context, folder),
                      onClose: () => context.read<SheetSelectorBloc>().add(
                            const SheetSelectorEvent.toggleOverlay(),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
}
