import 'dart:async';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class ReceivedEventsBloc
    extends SafeBloc<ReceivedEventsEvent, ReceivedEventsState> {
  ReceivedEventsBloc({
    required IEventRepository eventsRepository,
    required IChatsRepository chatsRepository,
    required UserRepository userRepository,
  }) : _eventsRepository = eventsRepository,
       _chatsRepository = chatsRepository,
       _userRepository = userRepository,
       super(const ReceivedEventsState()) {
    on<_LoadReceived>(_onLoadReceived);
    on<_UpdateEvent>(_onUpdateEvent);
    on<_DeleteEvent>(_onDeleteEvent);
    on<_CreatedEvent>(_onCreatedEvent);
    on<_ChangeFilter>(_onChangeFilter);
    on<_ReplyToReceivedEvent>(_onReplyToReceivedEvent);

    add(const ReceivedEventsEvent.loadReceived());
  }

  void _onChangeFilter(_ChangeFilter event, Emitter<ReceivedEventsState> emit) {
    if (state.status == LoadingStatus.loading) return;
    emit(state.copyWith(filter: event.filter));
    add(const ReceivedEventsEvent.loadReceived(refresh: true));
  }

  final IEventRepository _eventsRepository;
  final IChatsRepository _chatsRepository;
  final UserRepository _userRepository;
  int? initItemsLength;

  Future<void> _onLoadReceived(
    _LoadReceived event,
    Emitter<ReceivedEventsState> emit,
  ) async {
    if (state.status == LoadingStatus.loading) return;
    if (!state.hasMoreReceived && !event.refresh) return;

    if (event.refresh) {
      emit(
        state.copyWith(
          status: LoadingStatus.loading,
          receivedEvents: [],
          hasMoreReceived: true,
        ),
      );
      initItemsLength = null;
    } else {
      emit(state.copyWith(status: LoadingStatus.loading));
    }
    if (state.receivedEvents.isEmpty) {
      unawaited(_loadCache(emit));
    }
    final offset = event.refresh || state.receivedEvents.isEmpty
        ? 0
        : state.receivedEvents.length;
    final result = await _eventsRepository.getSharedUserEvents(
      filter: SharedUserEventFilter.received,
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
            receivedEvents: offset <= 0
                ? events
                : [...state.receivedEvents, ...events],
            hasMoreReceived:
                events.length > 5 && events.length >= (initItemsLength ?? 1),
          ),
        );
      },
    );
  }

  Future<void> _onUpdateEvent(
    _UpdateEvent event,
    Emitter<ReceivedEventsState> emit,
  ) async {
    emit(
      state.copyWith(
        receivedEvents: state.receivedEvents
            .map((e) => e.id == event.event.id ? event.event : e)
            .toList(),
      ),
    );
  }

  Future<void> _onDeleteEvent(
    _DeleteEvent event,
    Emitter<ReceivedEventsState> emit,
  ) async {
    emit(
      state.copyWith(
        receivedEvents: state.receivedEvents
            .where((e) => e.id != event.eventId)
            .toList(),
      ),
    );
  }

  Future<void> _onCreatedEvent(
    _CreatedEvent event,
    Emitter<ReceivedEventsState> emit,
  ) async {
    emit(
      state.copyWith(receivedEvents: [event.event, ...state.receivedEvents]),
    );
  }

  Future<void> _onReplyToReceivedEvent(
    _ReplyToReceivedEvent event,
    Emitter<ReceivedEventsState> emit,
  ) async {
    final originalEvents = state.receivedEvents;
    final eventModel = originalEvents.firstWhereOrNull(
      (e) => e.id == event.eventId,
    );
    if (eventModel == null) return;

    final updatedEvents = originalEvents.map((e) {
      if (e.id == event.eventId) {
        return e.copyWith(shareStatus: event.status);
      }
      return e;
    }).toList();

    emit(state.copyWith(receivedEvents: updatedEvents));

    // Send chat message logic similar to ChatMessagesBloc
    final chatId = eventModel.chatId;
    if (chatId != null) {
      final chatResult = await _chatsRepository.getChat(chatId: chatId);
      await chatResult.fold((l) async => null, (chat) async {
        if (chat != null) {
          final message = MessageModel(
            id: ExtendedDateTime.id,
            chatId: chatId,
            senderId: _userRepository.currentUser.id,
            text: '',
            eventId: event.eventId,
            toUserIds: chat.membersIds,
            eventAgree: event.status == ShareEventStatus.accepted,
            updatedAt: DateTime.now(),
            sentAt: DateTime.now(),
            sendStatus: SendStatus.loading,
          );
          await _chatsRepository.sendMessage(message);
        }
      });
    }

    final result = await _eventsRepository.updateShareEventStatus(
      eventId: event.eventId,
      status: event.status,
    );

    result.fold((failure) {
      if (failure == SomeFailure.eventExpired) {
        final updatedEvents = originalEvents.map((e) {
          if (e.id == event.eventId) {
            return e.copyWith(shareStatus: ShareEventStatus.noLongerAvailable);
          }
          return e;
        }).toList();
        emit(
          state.copyWith(receivedEvents: updatedEvents, actionFailure: failure),
        );
      } else {
        emit(
          state.copyWith(
            receivedEvents: originalEvents,
            actionFailure: failure,
          ),
        );
      }
    }, (_) {});
  }

  Future<void> _loadCache(Emitter<ReceivedEventsState> emit) async {
    final cachedEvents = await _eventsRepository.getCacheSharedUserEvents(
      filter: SharedUserEventFilter.received,
      timeFilter: state.filter,
    );
    if (cachedEvents == null) return;
    if (!emit.isDone && state.receivedEvents.isEmpty) {
      emit(
        state.copyWith(
          receivedEvents: cachedEvents,
          status: LoadingStatus.loaded,
          fromCache: true,
          hasMoreReceived: cachedEvents.length > 5,
        ),
      );
    }
  }
}
