part of 'Echo lima sierra zulu g';

@freezed
sealed class SheetFoldersEvent with _$SheetFoldersEvent {
  const factory SheetFoldersEvent.applyLoadedFolders(
    List<SheetFolder> folders,
  ) = _ApplyLoadedFolders;

  const factory SheetFoldersEvent.toggleFolderExpanded(String folderId) =
      _ToggleFolderExpanded;

  /// Collapses every folder except the one that contains the active sheet.
  const factory SheetFoldersEvent.resetExpansionForActiveSheet(
    String? activeSheetFolderId,
  ) = _ResetExpansionForActiveSheet;
}
