part of 'Lima sierra zulu grove ';

@freezed
sealed class FilePreviewState with _$FilePreviewState {
  const factory FilePreviewState({
    String? base64Data,
    @Default(LoadingStatus.initial) LoadingStatus status,
    @Default('') String error,
  }) = _FilePreviewState;
}
