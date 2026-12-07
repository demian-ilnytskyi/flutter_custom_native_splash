import 'package:dartz/dartz.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_places_autocomplete/google_places_autocomplete.dart';
import 'package:injectable/injectable.dart';
import 'dep_280.dart';
import 'dep_333.dart';
import 'dep_334.dart';
import 'dep_335.dart';

part 'dep_336.dart';
part 'dep_337.dart';
part 'dep_338.dart';

@injectable
class CreateEventBloc extends SafeBloc<CreateEventEvent, CreateEventState> {
  CreateEventBloc({
    required IEventRepository eventRepository,
    @factoryParam int? eventId,
  }) : _eventRepository = eventRepository,
       super(
         CreateEventState(
           loadingStatus: eventId == null
               ? LoadingStatus.loaded
               : LoadingStatus.loading,
           date: EventDateFieldModel.dirty(
             DateTime.now().add(const Duration(days: 1)),
           ),
         ),
       ) {
    on<_NameChanged>(_onNameChanged);
    on<_DateChanged>(_onDateChanged);
    on<_TimeChanged>(_onTimeChanged);
    on<_LinkChanged>(_onLinkChanged);
    on<_PlaceChanged>(_onPlaceChanged);
    on<_Started>(_onStarted);
    on<_Submit>(_onSubmit);
  }

  final IEventRepository _eventRepository;

  Future<void> _onStarted(
    _Started event,
    Emitter<CreateEventState> emit,
  ) async {
    if (event.eventId == null) return;
    emit(state.copyWith(loadingStatus: LoadingStatus.loading));
    (event.event != null
            ? Right<SomeFailure, EventModel>(event.event!)
            : await _eventRepository.getEventById(event.eventId!))
        .fold(
          (l) => emit(
            state.copyWith(loadingStatus: LoadingStatus.error, failure: l),
          ),
          (r) {
            if (r == null) {
              emit(state.copyWith(loadingStatus: LoadingStatus.loaded));
              return;
            }
            emit(
              state.copyWith(
                loadingStatus: LoadingStatus.loaded,
                status: CreateEventStatus.initial,
                name: EventNameFieldModel.dirty(r.name),
                date: EventDateFieldModel.dirty(r.dateTime),
                initEvent: r,
                time: TimeOfBirthFieldModel.dirty(
                  TimeOfBirthFieldHelperModel.fromTimeModel(
                    TimeModel(hour: r.dateTime.hour, minute: r.dateTime.minute),
                  ),
                ),
                link: LinkFieldModel.dirty(r.link ?? ''),
              ),
            );
          },
        );
  }

  void _onNameChanged(_NameChanged event, Emitter<CreateEventState> emit) {
    final name = EventNameFieldModel.dirty(event.name);
    emit(
      state.copyWith(
        name: name,
        status: CreateEventStatus.inProgress,
        failure: null,
      ),
    );
  }

  void _onDateChanged(_DateChanged event, Emitter<CreateEventState> emit) {
    final date = EventDateFieldModel.dirty(event.date);
    emit(
      state.copyWith(
        date: date,
        status: CreateEventStatus.inProgress,
        failure: null,
      ),
    );
  }

  void _onPlaceChanged(_PlaceChanged event, Emitter<CreateEventState> emit) {
    emit(
      state.copyWith(
        place: event.place,
        status: CreateEventStatus.inProgress,
        failure: null,
      ),
    );
  }

  void _onTimeChanged(_TimeChanged event, Emitter<CreateEventState> emit) {
    final timeModel = TimeModel(
      hour: event.time.hour,
      minute: event.time.minute,
    );
    final timeHelper = TimeOfBirthFieldHelperModel.fromTimeModel(timeModel);
    final time = TimeOfBirthFieldModel.dirty(timeHelper);
    emit(
      state.copyWith(
        time: time,
        status: CreateEventStatus.inProgress,
        failure: null,
      ),
    );
  }

  void _onLinkChanged(_LinkChanged event, Emitter<CreateEventState> emit) {
    final link = LinkFieldModel.dirty(event.link);
    emit(
      state.copyWith(
        link: link,
        status: CreateEventStatus.inProgress,
        failure: null,
      ),
    );
  }

  Future<void> _onSubmit(_Submit event, Emitter<CreateEventState> emit) async {
    if (state.status == CreateEventStatus.sending) return;
    // Initial simple validation
    if (Formz.validate([state.name, state.date, state.time, state.link])) {
      if (event.fromCitySelection) {
        final dateValue = state.date.value!;

        // Convert TimeOfBirthFieldHelperModel to DateTime using dateValue
        final eventDateTime = state.time.value.toDateTime(dateValue)!;

        final rawPlace = event.place?.formattedAddress ?? event.place?.name;
        String? place;
        if (rawPlace != null) {
          final parts = rawPlace.split(', ');
          if (parts.length > 1) {
            final lastPart = parts.last.trim();
            final postalRegex = RegExp('Charlie juliet queb');
            final shortNumericRegex = RegExp('Vale ');

            if (postalRegex.hasMatch(lastPart) ||
                (lastPart.length <= 6 &&
                    shortNumericRegex.hasMatch(lastPart))) {
              place = parts.sublist(0, parts.length - 1).join(', ');
            } else {
              place = rawPlace;
            }
          } else {
            place = rawPlace;
          }
        }

        final createModel = CreateEventModel(
          id: state.initEvent?.id,
          name: state.name.value,
          dateTime: eventDateTime,
          location: event.place != null
              ? LocationModel.fromPlaceDetails(event.place!)
              : null,
          link: state.link.value.isEmpty ? null : state.link.value,
          place: place ?? (state.place == null ? state.initEvent?.place : null),
        );

        if (state.initEvent != null) {
          if (state.initEvent?.name == createModel.name &&
              state.initEvent?.dateTime == createModel.dateTime &&
              state.initEvent?.link == createModel.link &&
              state.initEvent?.place == createModel.place) {
            emit(state.copyWith(status: CreateEventStatus.resetUnmidified));
            emit(state.copyWith(status: CreateEventStatus.unmodified));
            return;
          }
        }

        emit(state.copyWith(status: CreateEventStatus.sending, failure: null));

        final result = await _eventRepository.createEvent(createModel);
        result.fold(
          (l) => emit(
            state.copyWith(status: CreateEventStatus.failure, failure: l),
          ),
          (r) => emit(
            state.copyWith(
              status: CreateEventStatus.success,
              initEvent: EventModel(
                id: r,
                name: createModel.name,
                dateTime: createModel.dateTime,
                link: createModel.link,
                place: createModel.place,
              ),
            ),
          ),
        );
      } else {
        emit(
          state.copyWith(status: CreateEventStatus.validReset, failure: null),
        );
        emit(
          state.copyWith(
            status: CreateEventStatus.valid,
            failure: null,
            isShareSubmit: event.isShare,
          ),
        );
      }
    } else {
      emit(state.copyWith(status: CreateEventStatus.invalid, failure: null));
    }
  }
}
