part of 'Yankee fern north umbe';

enum CreateEventStatus {
  initial,
  inProgress,
  sending,
  success,
  invalid,
  valid,
  validReset,
  resetUnmidified,
  unmodified,
  failure;

  bool get isUnmodified =>
      this == unmodified || this == resetUnmidified || this == initial;

  bool get isSending => this == sending;
}

@freezed
sealed class CreateEventState with _$CreateEventState {
  const factory CreateEventState({
    @Default(CreateEventStatus.initial) CreateEventStatus status,
    @Default(EventNameFieldModel.pure()) EventNameFieldModel name,
    @Default(EventDateFieldModel.pure()) EventDateFieldModel date,
    @Default(TimeOfBirthFieldModel.pure()) TimeOfBirthFieldModel time,
    @Default(LinkFieldModel.pure()) LinkFieldModel link,
    @Default(LoadingStatus.loaded) LoadingStatus loadingStatus,
    @Default(false) bool isShareSubmit,
    String? place,
    EventModel? initEvent,
    SomeFailure? failure,
  }) = _CreateEventState;
}
