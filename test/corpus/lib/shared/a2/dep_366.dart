import 'dart:async';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class SentEventsBloc extends SafeBloc<SentEventsEvent, SentEventsState> {
  SentEventsBloc({required IEventRepository eventsRepository})
    : _eventsRepository = eventsRepository,
      super(const SentEventsState()) {
    on<_LoadSent>(_onLoadSent);
    on<_UpdateEvent>(_onUpdateEvent);
    on<_DeleteEvent>(_onDeleteEvent);
    on<_CreatedEvent>(_onCreatedEvent);
    on<_ChangeFilter>(_onChangeFilter);

    add(const SentEventsEvent.loadSent());
  }

  void _onChangeFilter(_ChangeFilter event, Emitter<SentEventsState> emit) {
    if (state.status == LoadingStatus.loading) return;
    emit(state.copyWith(filter: event.filter));
    add(const SentEventsEvent.loadSent(refresh: true));
  }

  final IEventRepository _eventsRepository;
  int? initItemsLength;

  Future<void> _onLoadSent(
    _LoadSent event,
    Emitter<SentEventsState> emit,
  ) async {
    if (state.status == LoadingStatus.loading) return;
    if (!state.hasMoreSent && !event.refresh) return;

    if (event.refresh) {
      emit(
        state.copyWith(
          status: LoadingStatus.loading,
          sentEvents: [],
          hasMoreSent: true,
        ),
      );
      initItemsLength = null;
    } else {
      emit(state.copyWith(status: LoadingStatus.loading));
    }
    if (state.sentEvents.isEmpty) {
      unawaited(_loadCache(emit));
    }
    final offset = event.refresh || state.sentEvents.isEmpty
        ? 0
        : state.sentEvents.length;
    final result = await _eventsRepository.getSharedUserEvents(
      filter: SharedUserEventFilter.sent,
      timeFilter: state.filter,
      offset: offset,
    );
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
            sentEvents: offset <= 0 ? events : [...state.sentEvents, ...events],
            hasMoreSent:
                events.length > 5 && events.length >= (initItemsLength ?? 1),
          ),
        );
      },
    );
  }

  Future<void> _onUpdateEvent(
    _UpdateEvent event,
    Emitter<SentEventsState> emit,
  ) async {
    emit(
      state.copyWith(
        sentEvents: state.sentEvents
            .map((e) => e.id == event.event.id ? event.event : e)
            .toList(),
      ),
    );
  }

  Future<void> _onDeleteEvent(
    _DeleteEvent event,
    Emitter<SentEventsState> emit,
  ) async {
    emit(
      state.copyWith(
        sentEvents: state.sentEvents
            .where((e) => e.id != event.eventId)
            .toList(),
      ),
    );
  }

  Future<void> _onCreatedEvent(
    _CreatedEvent event,
    Emitter<SentEventsState> emit,
  ) async {
    emit(state.copyWith(sentEvents: [event.event, ...state.sentEvents]));
  }

  Future<void> _loadCache(Emitter<SentEventsState> emit) async {
    final cachedEvents = await _eventsRepository.getCacheSharedUserEvents(
      filter: SharedUserEventFilter.sent,
      timeFilter: state.filter,
    );
    if (cachedEvents == null) return;
    if (!emit.isDone && state.sentEvents.isEmpty) {
      emit(
        state.copyWith(
          sentEvents: cachedEvents,
          status: LoadingStatus.loaded,
          fromCache: true,
          hasMoreSent: cachedEvents.length > 5,
        ),
      );
    }
  }
}
