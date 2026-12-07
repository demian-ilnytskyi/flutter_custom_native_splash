import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class EventDialogBloc extends SafeBloc<EventDialogEvent, EventDialogState> {
  EventDialogBloc({
    required IEventRepository eventsRepository,
    @factoryParam String? toUserId,
    @factoryParam int? chatId,
  }) : _eventsRepository = eventsRepository,
       _toUserId = toUserId,
       _chatId = chatId,
       super(const EventDialogState()) {
    on<_LoadCreated>(_onLoadCreated);
    on<_LoadUpcomingCount>(_onLoadUpcomingCount);
    on<_DeleteEvent>(_onDeleteEvent);
    on<_CreatedEvent>(_onCreatedEvent);
    on<_ToggleEvent>(_onToggleEvent);
    on<_ShareSelectedEvents>(_onShareSelectedEvents);

    add(const EventDialogEvent.loadUpcomingCount());
    add(const EventDialogEvent.loadCreated());
  }
  final IEventRepository _eventsRepository;
  final String? _toUserId;
  final int? _chatId;
  int? _firstLoadCount;

  Future<void> _onLoadUpcomingCount(
    _LoadUpcomingCount event,
    Emitter<EventDialogState> emit,
  ) async {
    final result = await _eventsRepository.getUserEventsCount(
      onlyNew: true,
      toUserId: _toUserId,
      chatId: _chatId,
    );
    result.fold(
      (l) => emit(state.copyWith(countFailure: l, eventsCount: 0)),
      (count) => emit(state.copyWith(eventsCount: count)),
    );
  }

  Future<void> _onLoadCreated(
    _LoadCreated event,
    Emitter<EventDialogState> emit,
  ) async {
    if (state.status == LoadingStatus.loading) return;
    if (!state.hasMore && !event.refresh) return;

    if (event.refresh) {
      emit(
        state.copyWith(
          status: LoadingStatus.loading,
          events: [],
          hasMore: true,
        ),
      );
      _firstLoadCount = null;
    } else {
      emit(state.copyWith(status: LoadingStatus.loading));
    }
    final result = await _eventsRepository.getUserEvents(
      offset: state.events.length,
      onlyNew: true,
      toUserId: _toUserId,
      chatId: _chatId,
    );
    result.fold(
      (l) => emit(state.copyWith(status: LoadingStatus.error, failure: l)),
      (events) {
        if (event.refresh || _firstLoadCount == null) {
          _firstLoadCount = events.length;
        }
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            events: [...state.events, ...events],
            hasMore:
                events.length > 8 && events.length >= (_firstLoadCount ?? 1),
          ),
        );
      },
    );
  }

  Future<void> _onDeleteEvent(
    _DeleteEvent event,
    Emitter<EventDialogState> emit,
  ) async {
    emit(
      state.copyWith(
        events: state.events.where((e) => e.id != event.eventId).toList(),
      ),
    );
  }

  Future<void> _onCreatedEvent(
    _CreatedEvent event,
    Emitter<EventDialogState> emit,
  ) async {
    emit(
      state.copyWith(
        events: [event.event, ...state.events],
        eventsCount: (state.eventsCount ?? 0) + 1,
      ),
    );
  }

  Future<void> _onToggleEvent(
    _ToggleEvent event,
    Emitter<EventDialogState> emit,
  ) async {
    final selectedEventIds = List<int>.from(state.selectedEventIds);
    if (selectedEventIds.contains(event.eventId)) {
      selectedEventIds.remove(event.eventId);
    } else {
      selectedEventIds.add(event.eventId);
    }
    emit(
      state.copyWith(
        selectedEventIds: selectedEventIds,
        hasExpiredEvents: false,
      ),
    );
  }

  Future<void> _onShareSelectedEvents(
    _ShareSelectedEvents event,
    Emitter<EventDialogState> emit,
  ) async {
    if (state.selectedEventIds.isEmpty) return;

    emit(state.copyWith(status: LoadingStatus.loading));

    final result = await _eventsRepository.checkEventsAvailability(
      state.selectedEventIds,
    );

    await result.fold(
      (l) async {
        emit(state.copyWith(status: LoadingStatus.error));
      },
      (availableIds) async {
        if (availableIds.isEmpty) {
          // All selected events are no longer available.
          final updatedEvents = state.events
              .where((e) => !state.selectedEventIds.contains(e.id))
              .toList();

          emit(
            state.copyWith(
              status: LoadingStatus.loaded,
              hasExpiredEvents: true,
              selectedEventIds: [],
              events: updatedEvents,
            ),
          );
        } else if (availableIds.length != state.selectedEventIds.length) {
          // Some events were already accepted. Share available ones and show
          // snackbar.
          final eventsToReturn = state.events
              .where((e) => availableIds.contains(e.id))
              .toList();

          emit(
            state.copyWith(
              status: LoadingStatus.loaded,
              eventsToReturn: eventsToReturn,
              hasExpiredEvents: true,
            ),
          );
        } else {
          // All selected events are available
          final eventsToReturn = state.events
              .where((e) => availableIds.contains(e.id))
              .toList();

          emit(
            state.copyWith(
              status: LoadingStatus.loaded,
              eventsToReturn: eventsToReturn,
              hasExpiredEvents: false,
            ),
          );
        }
      },
    );
  }
}
