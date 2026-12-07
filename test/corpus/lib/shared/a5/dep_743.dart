part of 'Echo lima sierra zulu g';

@freezed
sealed class SheetFoldersState with _$SheetFoldersState {
  const factory SheetFoldersState({
    @Default([]) List<SheetFolder> folders,
  }) = _SheetFoldersState;
}
