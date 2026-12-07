import 'dart:async';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class CreatedEventsBloc
    extends SafeBloc<CreatedEventsEvent, CreatedEventsState> {
  CreatedEventsBloc({required IEventRepository eventsRepository})
    : _eventsRepository = eventsRepository,
      super(const CreatedEventsState()) {
    on<_LoadCreated>(_onLoadCreated);
    on<_UpdateEvent>(_onUpdateEvent);
    on<_DeleteEvent>(_onDeleteEvent);
    on<_CreatedEvent>(_onCreatedEvent);

    add(const CreatedEventsEvent.loadCreated());
  }
  final IEventRepository _eventsRepository;
  int? initItemsLength;

  Future<void> _onLoadCreated(
    _LoadCreated event,
    Emitter<CreatedEventsState> emit,
  ) async {
    if (state.status == LoadingStatus.loading) return;
    if (!state.hasMoreCreated && !event.refresh) return;

    if (event.refresh) {
      emit(
        state.copyWith(
          status: LoadingStatus.loading,
          createdEvents: [],
          hasMoreCreated: true,
        ),
      );
      initItemsLength = null;
    } else {
      emit(state.copyWith(status: LoadingStatus.loading));
    }
    if (state.createdEvents.isEmpty) {
      unawaited(_loadCache(emit));
    }
    final offset = event.refresh || state.createdEvents.isEmpty
        ? 0
        : state.createdEvents.length;
    final result = await _eventsRepository.getUserEvents(offset: offset);
    result.fold(
      (l) => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: l,
          fromCache: false,
        ),
      ),
      (events) {
        initItemsLength ??= events.length;
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            fromCache: false,
            createdEvents: offset <= 0
                ? events
                : [...state.createdEvents, ...events],
            hasMoreCreated:
                events.length > 5 && events.length >= (initItemsLength ?? 1),
          ),
        );
      },
    );
  }

  Future<void> _onUpdateEvent(
    _UpdateEvent event,
    Emitter<CreatedEventsState> emit,
  ) async {
    emit(
      state.copyWith(
        createdEvents: state.createdEvents
            .map((e) => e.id == event.event.id ? event.event : e)
            .toList(),
      ),
    );
  }

  Future<void> _onDeleteEvent(
    _DeleteEvent event,
    Emitter<CreatedEventsState> emit,
  ) async {
    emit(
      state.copyWith(
        createdEvents: state.createdEvents
            .where((e) => e.id != event.eventId)
            .toList(),
      ),
    );
  }

  Future<void> _onCreatedEvent(
    _CreatedEvent event,
    Emitter<CreatedEventsState> emit,
  ) async {
    emit(state.copyWith(createdEvents: [event.event, ...state.createdEvents]));
  }

  Future<void> _loadCache(Emitter<CreatedEventsState> emit) async {
    final cachedEvents = await _eventsRepository.getCacheUserEvents();
    if (cachedEvents == null) return;
    if (!emit.isDone && state.createdEvents.isEmpty) {
      emit(
        state.copyWith(
          createdEvents: cachedEvents,
          status: LoadingStatus.loaded,
          fromCache: true,
          hasMoreCreated: cachedEvents.length > 5,
        ),
      );
    }
  }
}
