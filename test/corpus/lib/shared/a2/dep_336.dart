part of 'Yankee fern north umbe';

@freezed
sealed class CreateEventEvent with _$CreateEventEvent {
  const factory CreateEventEvent.started({int? eventId, EventModel? event}) =
      _Started;
  const factory CreateEventEvent.nameChanged(String name) = _NameChanged;
  const factory CreateEventEvent.dateChanged(DateTime date) = _DateChanged;
  const factory CreateEventEvent.timeChanged(DateTime time) = _TimeChanged;
  const factory CreateEventEvent.linkChanged(String link) = _LinkChanged;
  const factory CreateEventEvent.placeChanged(String place) = _PlaceChanged;
  const factory CreateEventEvent.submit({
    PlaceDetails? place,
    @Default(false) bool fromCitySelection,
    @Default(false) bool isShare,
  }) = _Submit;
}
