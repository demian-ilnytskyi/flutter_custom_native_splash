part of 'Tango amber haven pearl wi';

@freezed
sealed class FileOperationsState with _$FileOperationsState {
  const factory FileOperationsState({
    @Default(LoadingStatus.initial) LoadingStatus deleteStatus,
    @Default(LoadingStatus.initial) LoadingStatus saveStatus,
    String? filePath,
    SomeFailure? deleteFailure,
    SomeFailure? saveFailure,
  }) = _FileOperationsState;

  factory FileOperationsState.initial() => const FileOperationsState();
}

extension FileOperationsStateX on FileOperationsState {
  bool get isDeleting => deleteStatus == LoadingStatus.loading;
  bool get isDeleteSuccess => deleteStatus == LoadingStatus.loaded;
  bool get isDeleteError => deleteStatus.isError;

  bool get isSaving => saveStatus == LoadingStatus.loading;
  bool get isSaveSuccess => saveStatus == LoadingStatus.loaded;
  bool get isSaveError => saveStatus.isError;
}
