import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'dep_638.dart';

part 'sheet_folders_bloc.freezed.dart';
part 'dep_742.dart';
part 'dep_743.dart';

@injectable
class SheetFoldersBloc extends SafeBloc<SheetFoldersEvent, SheetFoldersState> {
  SheetFoldersBloc() : super(const SheetFoldersState()) {
    on<_ApplyLoadedFolders>(_onApplyLoadedFolders);
    on<_ToggleFolderExpanded>(_onToggleFolderExpanded);
    on<_ResetExpansionForActiveSheet>(_onResetExpansionForActiveSheet);
  }

  void _onApplyLoadedFolders(
    _ApplyLoadedFolders event,
    Emitter<SheetFoldersState> emit,
  ) {
    final previousFolderIds = state.folders.map((folder) => folder.id).toSet();
    final addedFolderIds = event.folders
        .where((folder) => !previousFolderIds.contains(folder.id))
        .map((folder) => folder.id)
        .toList();
    final expandNewFolderId =
        addedFolderIds.length == 1 &&
            event.folders.length == state.folders.length + 1
        ? addedFolderIds.first
        : null;
    final expandedById = {
      for (final folder in state.folders) folder.id: folder.isExpanded,
    };
    final folders =
        event.folders
            .map(
              (folder) => folder.copyWith(
                isExpanded:
                    folder.id == expandNewFolderId ||
                    (expandedById[folder.id] ?? folder.isExpanded),
              ),
            )
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));

    emit(state.copyWith(folders: folders));
  }

  void _onToggleFolderExpanded(
    _ToggleFolderExpanded event,
    Emitter<SheetFoldersState> emit,
  ) {
    final updatedFolders = state.folders
        .map(
          (folder) => folder.id == event.folderId
              ? folder.copyWith(isExpanded: !folder.isExpanded)
              : folder,
        )
        .toList();
    emit(state.copyWith(folders: updatedFolders));
  }

  void _onResetExpansionForActiveSheet(
    _ResetExpansionForActiveSheet event,
    Emitter<SheetFoldersState> emit,
  ) {
    final activeFolderId = event.activeSheetFolderId;
    final updatedFolders = state.folders
        .map(
          (folder) => folder.copyWith(
            isExpanded:
                activeFolderId != null && folder.id == activeFolderId,
          ),
        )
        .toList();
    emit(state.copyWith(folders: updatedFolders));
  }
}
