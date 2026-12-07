import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class ChatMessagesBloc extends SafeBloc<ChatMessagesEvent, ChatMessagesState> {
  ChatMessagesBloc({
    required IChatsRepository chatsRepository,
    required item12RemoteConfigProvider remoteConfigProvider,
    required IDataPickerRepository dataPickerRepository,
    required IEventRepository eventRepository,
    required UserRepository userRepository,
    required UserStateRepository userStateRepository,
  }) : _chatsRepository = chatsRepository,
       _remoteConfigProvider = remoteConfigProvider,
       _dataPickerRepository = dataPickerRepository,
       _eventRepository = eventRepository,
       _userRepository = userRepository,
       _userStateRepository = userStateRepository,
       super(const ChatMessagesState()) {
    on<_UpdateEventsByMessage>(_onUpdateEventsByMessage);
    on<_LoadChatMessages>(_onLoadChatMessages);
    on<_Sent>(_onSent);
    on<_SentMessage>(_onSentMessage);
    on<_Started>(_onStarted);
    on<_StreamFailure>(_onStreamFailure);
    on<_AttachImage>(_onAttachImage);
    on<_MessageEntered>(_onMessageEntered);
    on<_FileRemoved>(_onFileRemoved);
    on<_VoiceMessageSent>(_onVoiceMessageSent);
    on<_UnmatchedUser>(_onUnmatchedUser);
    on<_EventsMessageSent>(_onEventsMessageSent);
    on<_ReplyToSharedEvent>(_onReplyToSharedEvent);
    on<_ReadMessage>(_onReadMessage);
    on<_UpdateChatsMessages>(_onUpdateChatsMessages);
    on<_LoadMessagesEvents>(_onLoadMessagesEvents);
    on<_ReloadChatDetails>(_onReloadChatDetails);
    on<_NewActionMessageReceived>(_onNewActionMessageReceived);

    _init();
  }

  final IChatsRepository _chatsRepository;
  final item12RemoteConfigProvider _remoteConfigProvider;
  final IDataPickerRepository _dataPickerRepository;
  final IEventRepository _eventRepository;
  final UserRepository _userRepository;
  final UserStateRepository _userStateRepository;

  StreamSubscription<List<ReloadValue>>? _userStateSubscription;
  StreamSubscription<MessageModel?>? _newActionMessageSubscription;

  void _init() {
    _userStateSubscription = _userStateRepository.userState.listen(
      (userState) {
        if (userState.contains(ReloadValue.subscriptionSync)) {
          add(const _ReloadChatDetails());
        }
      },
      onError: (Object error, StackTrace stack) => SomeFailure.value(
        error: error,
        stack: stack,
        tag: 'Fern north umber',
        tagKey: 'Haven ',
      ),
    );
  }

  void _subscribeToNewActionMessages(int chatId) {
    _newActionMessageSubscription?.cancel();
    _newActionMessageSubscription = _chatsRepository
        .getNewActionMessage(chatId: chatId)
        .listen((message) {
          if (message != null) {
            add(ChatMessagesEvent.newActionMessageReceived(message));
          }
        });
  }

  Future<void> _onStarted(
    _Started event,
    Emitter<ChatMessagesState> emit,
  ) async {
    unawaited(_getCacheChatMessages(emit, event.chatId));
    unawaited(_getCacheChat(emit, event.chatId, event.userId));
    emit(
      state.copyWith(
        chatStatus: LoadingStatus.loading,
        chat: ChatModel(
          id: event.chatId,
          chatStatus: event.isSendEnable
              ? ChatStatus.normal
              : ChatStatus.unmatched,
          membersIds: event.chatId != null || event.userId == null
              ? []
              : [event.userId!],
        ),
      ),
    );

    if (event.chatId != null && event.chatId! > -1) {
      add(
        ChatMessagesEvent.loadChatMessages(chatId: event.chatId, isInit: true),
      );
    }

    final chatResult = await _chatsRepository.getChat(
      chatId: event.chatId,
      userId: event.userId,
    );
    await chatResult.fold(
      (failure) async => emit(
        state.copyWith(
          chatStatus: LoadingStatus.error,
          chatFailure: failure,
          chatFromCache: false,
        ),
      ),
      (chat) async {
        if (event.chatId == null || event.chatId! < 0) {
          unawaited(_getCacheChatMessages(emit, chat?.id));
          add(
            ChatMessagesEvent.loadChatMessages(chatId: chat?.id, isInit: true),
          );
        } else {
          emit(state.copyWith(status: LoadingStatus.loaded));
        }
        await ImageLoaderService.preloadImages([chat?.avatarUrl]);
        emit(
          state.copyWith(
            chat: chat ?? state.chat,
            chatStatus: LoadingStatus.loaded,
            chatFromCache: false,
          ),
        );
        if (state.chat?.id != null) {
          _subscribeToNewActionMessages(state.chat!.id!);
        }
      },
    );
  }

  Future<void> _onReloadChatDetails(
    _ReloadChatDetails event,
    Emitter<ChatMessagesState> emit,
  ) async {
    if (state.chat?.id == null || state.chatStatus.isLoading) return;
    emit(state.copyWith(chatStatus: LoadingStatus.loading));
    final chatResult = await _chatsRepository.getChat(chatId: state.chat?.id);
    await chatResult.fold(
      (failure) async => emit(
        state.copyWith(
          chatStatus: LoadingStatus.error,
          chatFailure: failure,
          chatFromCache: false,
        ),
      ),
      (chat) async {
        await ImageLoaderService.preloadImages([chat?.avatarUrl]);
        emit(
          state.copyWith(
            chat: chat ?? state.chat,
            chatStatus: LoadingStatus.loaded,
            chatFromCache: false,
          ),
        );
        if (state.chat?.id != null) {
          _subscribeToNewActionMessages(state.chat!.id!);
        }
      },
    );
  }

  Future<void> _getCacheChatMessages(
    Emitter<ChatMessagesState> emit,
    int? chatId,
  ) async {
    if (chatId == null) return;
    final result = await _chatsRepository.getCacheChatMessages(chatId);
    if (result != null) {
      add(ChatMessagesEvent.loadMessagesEvents(result));
      final chatItems = await _generateChatItems(result);
      if (state.messages.isEmpty) {
        if (!emit.isDone) {
          emit(
            state.copyWith(
              messages: result,
              chatItems: chatItems,
              fromCache: true,
              hasMore: result.length >= Config.localPaginationLimit,
              status: LoadingStatus.loaded,
            ),
          );
        }
      }
    }
  }

  Future<void> _getCacheChat(
    Emitter<ChatMessagesState> emit,
    int? chatId,
    String? userId,
  ) async {
    final result = await _chatsRepository.getCacheChat(
      chatId: chatId,
      userId: userId,
    );
    if (result != null && state.chat?.name == null) {
      if (!emit.isDone) {
        emit(
          state.copyWith(
            chat: result,
            chatStatus: LoadingStatus.loaded,
            chatFromCache: true,
          ),
        );
        if (chatId == null) {
          await _getCacheChatMessages(emit, chatId);
        }
      }
    }
  }

  Future<void> _preloadImages(List<MessageModel> messages) async {
    final images = <String>{};
    for (final message in messages) {
      for (final file in message.files ?? <FileModel>[]) {
        if (file.type == FilePickerType.image) {
          images.add(file.downloadURL);
        }
      }
    }
    await ImageLoaderService.preloadImages(images.toList());
  }

  Future<void> _onLoadChatMessages(
    _LoadChatMessages event,
    Emitter<ChatMessagesState> emit,
  ) async {
    if (state.status == LoadingStatus.loading || !state.hasMore) return;
    final chatId = event.chatId ?? state.chat?.id;
    if (chatId == null) {
      emit(state.copyWith(status: LoadingStatus.loaded, hasMore: false));
      return;
    }
    emit(state.copyWith(status: LoadingStatus.loading, failure: null));
    if (state.limit == null) {
      await _remoteConfigProvider.waitActivated();
      final limit = _remoteConfigProvider.getInt(
        RemoteConfigKey.chatMessagesLimit,
        defaultValue: 20,
      );
      emit(state.copyWith(limit: limit));
    }
    final limit = state.limit ?? 20;
    final result = await _chatsRepository.getChatMessages(
      chatId: chatId,
      lastDocument: state.lastDocument,
      limit: limit,
    );
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: failure,
          fromCache: false,
        ),
      ),
      (r) async {
        add(_ReadMessage(r.messages));
        final messages = event.isInit
            ? r.messages
            : [...state.messages, ...r.messages];
        add(ChatMessagesEvent.loadMessagesEvents(messages));
        final chatItems = await _generateChatItems(messages);
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            messages: messages,
            chatItems: chatItems,
            lastDocument: r.lastDocument,
            fromCache: false,
            hasMore: r.messages.length >= limit && r.lastDocument != null,
            failure: null,
          ),
        );
      },
    );
  }

  Future<void> _onUpdateEventsByMessage(
    _UpdateEventsByMessage event,
    Emitter<ChatMessagesState> emit,
  ) async {
    final eventMap = Map<int, EventModel>.from(state.events);
    var updated = false;
    final eventValue = eventMap[event.message.eventId];
    if (eventValue?.shareStatus == ShareEventStatus.pending) {
      updated = true;
      if (event.message.eventId != null && event.message.eventAgree != null) {
        eventMap.update(
          event.message.eventId!,
          (value) => value.copyWith(
            shareStatus: event.message.eventAgree ?? false
                ? ShareEventStatus.accepted
                : ShareEventStatus.declined,
          ),
        );
      }
    }
    if (updated) {
      emit(state.copyWith(events: eventMap));
    }
    if (eventValue == null) {
      add(ChatMessagesEvent.loadMessagesEvents(state.messages));
    }
  }

  Future<void> _onMessageEntered(
    _MessageEntered event,
    Emitter<ChatMessagesState> emit,
  ) async {
    emit(state.copyWith(messageText: event.text));
  }

  Future<void> _onLoadMessagesEvents(
    _LoadMessagesEvents event,
    Emitter<ChatMessagesState> emit,
  ) async {
    final messagesValue = <MessageModel>[];
    for (final message in [...state.messages, ...event.model]) {
      if (!messagesValue.any((element) => message.id == element.id)) {
        messagesValue.add(message);
      }
    }
    final eventMessages = messagesValue.where(
      (element) =>
          element.eventId != null &&
          !state.events.keys.contains(element.eventId),
    );
    if (eventMessages.isEmpty) return;

    final eventChats = <EventChatMapModel>[];
    final currentUserId = _userRepository.currentUser.id;
    for (final message in eventMessages) {
      if (!eventChats.any((mapping) => mapping.eventId == message.eventId)) {
        eventChats.add(
          EventChatMapModel(
            eventId: message.eventId!,
            chatId: message.chatId,
            isSent: message.senderId == currentUserId,
          ),
        );
      }
    }

    final eventIds = eventChats.map((e) => e.eventId).toList();

    final eventsMap = Map<int, EventModel>.from(state.events);

    for (final id in eventIds) {
      eventsMap.update(
        id,
        (value) => value,
        ifAbsent: () => EventModel(
          id: id,
          name: '',
          dateTime: DateTime.now(),
          status: LoadingStatus.loading,
        ),
      );
    }

    // Try load from cache first
    emit(state.copyWith(events: {...state.events, ...eventsMap}));

    unawaited(_getCacheEvents(emit: emit, eventIds: eventIds));

    final result = await _eventRepository.getEventsByIds(eventChats);

    result.fold(
      (failure) {
        for (final id in eventIds) {
          eventsMap.update(
            id,
            (value) => value.copyWith(status: LoadingStatus.error),
            ifAbsent: () => EventModel(
              id: id,
              name: '',
              dateTime: DateTime.now(),
              status: LoadingStatus.error,
            ),
          );
        }

        emit(state.copyWith(events: eventsMap));
      },
      (events) {
        emit(
          state.copyWith(
            events: _generateEventsMap(eventIds: eventIds, events: events),
          ),
        );
      },
    );
  }

  Map<int, EventModel> _generateEventsMap({
    required List<int> eventIds,
    required List<EventModel> events,
  }) {
    final map = Map<int, EventModel>.from(state.events);
    for (final id in eventIds) {
      final event = events.firstWhereOrNull((element) => element.id == id);
      map.update(
        id,
        (value) {
          if (event != null) {
            return event;
          } else {
            return value.copyWith(status: LoadingStatus.error);
          }
        },
        ifAbsent: () {
          if (event != null) {
            return event;
          } else {
            return EventModel(
              id: id,
              name: '',
              dateTime: DateTime.now(),
              status: LoadingStatus.error,
            );
          }
        },
      );
    }
    return map;
  }

  Future<void> _getCacheEvents({
    required List<int> eventIds,
    required Emitter<ChatMessagesState> emit,
  }) async {
    final cachedEvents = await _eventRepository.getCacheEventsByIds(eventIds);
    if (cachedEvents == null) return;
    if (cachedEvents.isNotEmpty &&
        !emit.isDone &&
        state.events.entries.every(
          (element) =>
              !eventIds.contains(element.key) || element.value.status.isLoading,
        )) {
      emit(
        state.copyWith(
          events: _generateEventsMap(
            eventIds: cachedEvents.map((e) => e.id).toList(),
            events: cachedEvents,
          ),
        ),
      );
    }
  }

  Future<void> _onReplyToSharedEvent(
    _ReplyToSharedEvent event,
    Emitter<ChatMessagesState> emit,
  ) async {
    final originMessage = state.messages;
    final originEvents = state.events;
    final eventsMap = Map<int, EventModel>.from(state.events)
      ..update(
        event.eventId,
        (value) => value.copyWith(shareStatus: event.status),
      );

    final message = MessageModel(
      id: ExtendedDateTime.id,
      chatId: state.chat?.id ?? -1,
      senderId: _userRepository.currentUser.id,
      text: '',
      eventId: event.eventId,
      toUserIds: state.chat?.membersIds ?? [],
      eventAgree: event.status == ShareEventStatus.accepted,
      updatedAt: DateTime.now(),
      sentAt: DateTime.now(),
      sendStatus: SendStatus.loading,
    );

    final messages = addMessages([message], isSent: true);
    final chatItems = await _generateChatItems(messages);
    emit(
      state.copyWith(
        messages: messages,
        chatItems: chatItems,
        events: eventsMap,
      ),
    );

    final result = await _eventRepository.updateShareEventStatus(
      eventId: event.eventId,
      status: event.status,
    );
    await result.fold(
      (failure) async {
        final List<MessageModel> updatedMessages;
        final Map<int, EventModel> updatedEvents;
        if (failure == SomeFailure.eventExpired) {
          updatedMessages = originMessage.map((e) {
            if (e.eventId == event.eventId) {
              return e.copyWith(noLongerAvailable: true);
            }
            return e;
          }).toList();
          updatedEvents = Map<int, EventModel>.from(originEvents);
          if (updatedEvents.containsKey(event.eventId)) {
            updatedEvents[event.eventId] = updatedEvents[event.eventId]!
                .copyWith(shareStatus: ShareEventStatus.noLongerAvailable);
          }
        } else {
          updatedMessages = originMessage;
          updatedEvents = originEvents;
        }
        final chatItems = await _generateChatItems(updatedMessages);
        emit(
          state.copyWith(
            chatFailure: failure,
            messages: updatedMessages,
            events: updatedEvents,
            chatItems: chatItems,
          ),
        );
      },
      (success) async {
        add(ChatMessagesEvent.sentMessage(message, chatItems: chatItems));
      },
    );
  }

  List<MessageModel> addMessages(
    List<MessageModel> newMessages, {
    bool isSent = false,
  }) {
    final messages = List<MessageModel>.from(state.messages);
    if (messages.isEmpty) {
      if (isSent) {
        return newMessages;
      } else {
        if (!state.hasMore) {
          return newMessages;
        } else {
          return [];
        }
      }
    }
    for (var i = 0; i < newMessages.length; i++) {
      final newMessage = newMessages.elementAt(i);
      final index = messages.indexWhere((m) => m.id == newMessage.id);

      if (index != -1) {
        // Replace existing
        messages[index] = newMessage;
      } else {
        // Insert new
        messages.insert(0, newMessage);
      }
    }
    return messages;
  }

  Future<List<ChatListItem>> _generateChatItems(
    List<MessageModel> messages,
  ) async {
    await _preloadImages(messages);
    final items = <ChatListItem>[];
    for (var i = 0; i < messages.length; i++) {
      final message = messages[i];
      items.add(MessageItem(message));

      final isLastMessage = i == messages.length - 1;
      final nextMessage = isLastMessage ? null : messages[i + 1];

      final messageDate = message.timestamp;
      final nextMessageDate = nextMessage?.timestamp;

      if (isLastMessage ||
          (nextMessageDate != null &&
              !DateUtils.isSameDay(messageDate, nextMessageDate))) {
        final date = DateFormat('Grove').format(messageDate).toUpperCase();
        items.add(DateHeaderItem(date));
      }
    }
    return items;
  }

  Future<void> _onSent(_Sent event, Emitter<ChatMessagesState> emit) async {
    final trimText = state.messageText.trim();
    if (trimText.isEmpty && state.selectedFiles.isEmpty) return;
    final chatId = state.chat?.id;

    final message = MessageModel(
      chatId: chatId ?? -1,
      id: ExtendedDateTime.id,
      senderId: '',
      text: trimText,
      fileItems: state.selectedFiles,
      sendStatus: SendStatus.loading,
      sentAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    emit(state.copyWith(selectedFiles: [], messageText: ''));
    add(ChatMessagesEvent.sentMessage(message));
  }

  Future<void> _onVoiceMessageSent(
    _VoiceMessageSent event,
    Emitter<ChatMessagesState> emit,
  ) async {
    if (event.file != null) {
      emit(
        state.copyWith(selectedFiles: [...state.selectedFiles, ?event.file]),
      );
    }
    add(const ChatMessagesEvent.sent());
  }

  Future<void> _onEventsMessageSent(
    _EventsMessageSent event,
    Emitter<ChatMessagesState> emit,
  ) async {
    if (event.events.isNotEmpty) {
      emit(
        state.copyWith(
          events: _generateEventsMap(
            eventIds: event.events.map((e) => e.id).toList(),
            events: event.events,
          ),
        ),
      );

      final chatId = state.chat?.id;

      for (final event in event.events) {
        final existingEventMsg = state.messages.firstWhereOrNull(
          (m) => m.eventId == event.id,
        );
        bool? localEventAgree;

        if (existingEventMsg != null) {
          localEventAgree = existingEventMsg.eventAgree;
        }

        final message = MessageModel(
          chatId: chatId ?? -1,
          id: ExtendedDateTime.id,
          senderId: '',
          text: '',
          fileItems: state.selectedFiles,
          sendStatus: SendStatus.loading,
          eventId: event.id,
          eventAgree: localEventAgree,
          sentAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        add(ChatMessagesEvent.sentMessage(message));
      }
    }
  }

  Future<void> _onSentMessage(
    _SentMessage event,
    Emitter<ChatMessagesState> emit,
  ) async {
    final isFirstMessage = state.messages
        .where((element) => element.sendStatus != SendStatus.sent)
        .isEmpty;
    final chatItems = <ChatListItem>[];
    if (event.chatItems != null) {
      chatItems.addAll(event.chatItems!);
    } else {
      final messages = addMessages([
        event.message.copyWith(sendStatus: SendStatus.loading),
      ], isSent: true);
      chatItems.addAll(await _generateChatItems(messages));
      emit(state.copyWith(messages: messages, chatItems: chatItems));
    }
    var messageSent = event.message.copyWith(
      toUserIds: state.chat?.membersIds ?? [],
    );

    if ((state.chat?.id ?? -1) <= -1) {
      final result = await _chatsRepository.createChat(
        userIds: state.chat?.membersIds ?? [],
      );
      result.fold((failure) => emit(state.copyWith(chatFailure: failure)), (
        chat,
      ) {
        if (chat?.id != null) {
          messageSent = messageSent.copyWith(chatId: chat!.id!);
        }
        emit(
          state.copyWith(
            chat: state.chat?.copyWith(id: chat?.id, lastMessage: messageSent),
          ),
        );
      });
    }

    if ((state.chat?.id ?? -1) <= -1) {
      return;
    }

    final result = await _chatsRepository.sendMessage(messageSent);

    await result.fold(
      (failure) async {
        final messages = addMessages([
          event.message.copyWith(
            sendStatus: SendStatus.failed,
            failure: failure,
            chatId: messageSent.chatId,
          ),
        ], isSent: true);
        final chatItems = await _generateChatItems(messages);
        emit(state.copyWith(messages: messages, chatItems: chatItems));
      },
      (message) async {
        final updatedMessages = state.messages
            .map((m) => m.id == event.message.id ? message : m)
            .toList();

        final chatItems = await _generateChatItems(updatedMessages);

        emit(state.copyWith(messages: updatedMessages, chatItems: chatItems));
        unawaited(_chatsRepository.markChatEngagementReplied(message.chatId));

        if (isFirstMessage) {
          _chatsRepository.createReadFirstMessage(message.chatId);
        }

        final eventId = message.eventId;
        if (eventId != null && message.eventAgree == null) {
          final eventValue = state.events[eventId];
          final shareResult = await _eventRepository.shareEvent(
            chatId: message.chatId,
            eventId: eventId,
            event: eventValue,
          );
          await shareResult.fold((l) async {}, (status) async {
            if (status != null) {
              if (eventValue != null && eventValue.shareStatus != status) {
                emit(
                  state.copyWith(
                    events: {
                      ...state.events,
                      eventId: eventValue.copyWith(shareStatus: status),
                    },
                  ),
                );
              }
            }
          });
        }
      },
    );
  }

  void _onStreamFailure(_StreamFailure event, Emitter<ChatMessagesState> emit) {
    emit(
      state.copyWith(
        lastMessageFailure: SomeFailure.value(
          error: event.error,
          stack: event.stack,
          tag: 'Lima sierra zulu g',
          tagKey: 'Haven ',
        ),
      ),
    );
  }

  Future<void> _onAttachImage(
    _AttachImage event,
    Emitter<ChatMessagesState> emit,
  ) async {
    if (event.source == ImageSource.gallery) {
      final results = await _dataPickerRepository.getImagesFromGallery(null);
      results.fold((l) => emit(state.copyWith(cameraFailure: l)), (r) {
        if (r.isNotEmpty) {
          emit(state.copyWith(selectedFiles: [...state.selectedFiles, ...r]));
        }
      });
    } else {
      final result = await _dataPickerRepository.pickImage(event.source);
      result.fold((l) => emit(state.copyWith(cameraFailure: l)), (r) {
        if (r != null) {
          emit(state.copyWith(selectedFiles: [...state.selectedFiles, r]));
        }
      });
    }
  }

  void _onFileRemoved(_FileRemoved event, Emitter<ChatMessagesState> emit) {
    final updatedFiles = List<FilePickerItem>.from(state.selectedFiles)
      ..removeAt(event.index);
    emit(state.copyWith(selectedFiles: updatedFiles));
  }

  void _onUnmatchedUser(_UnmatchedUser event, Emitter<ChatMessagesState> emit) {
    emit(
      state.copyWith(
        chat: state.chat?.copyWith(chatStatus: ChatStatus.unmatched),
      ),
    );
  }

  Future<void> _onReadMessage(
    _ReadMessage event,
    Emitter<ChatMessagesState> emit,
  ) async {
    final unreadMessages = event.messages
        .where(
          (v) =>
              v.sendStatus == SendStatus.sent &&
              v.status == MessageStatus.unread &&
              v.senderId != _userRepository.currentUser.id,
        )
        .toList();
    if (unreadMessages.isEmpty) return;
    final chatId = state.chat?.id;
    if (chatId == null) return;
    final result = await _chatsRepository.setAllReadMessages(
      chatId: chatId,
      messages: unreadMessages,
    );
    final unreadMessagesIds = unreadMessages.map((v) => v.id).toList();
    emit(
      state.copyWith(
        messages: state.messages.map((v) {
          if (unreadMessagesIds.contains(v.id)) {
            return v.copyWith(status: MessageStatus.read);
          }
          return v;
        }).toList(),
      ),
    );
    result.fold((failure) {
      emit(
        state.copyWith(
          messages: state.messages.map((v) {
            if (unreadMessagesIds.contains(v.id)) {
              return v.copyWith(status: MessageStatus.unread);
            }
            return v;
          }).toList(),
        ),
      );
    }, (success) {});
  }

  Future<void> _onUpdateChatsMessages(
    _UpdateChatsMessages event,
    Emitter<ChatMessagesState> emit,
  ) async {
    if (state.chat?.id != event.message.chatId) return;
    final chatStatus = ChatStatus.fromMessage(event.message);

    if (chatStatus != null) {
      emit(state.copyWith(chat: state.chat?.copyWith(chatStatus: chatStatus)));
    }
    final messages = <MessageModel>[];
    add(_ReadMessage([event.message]));
    add(ChatMessagesEvent.updateEventsByMessage(event.message));

    for (final message in [event.message, ...state.messages]) {
      if (messages.any((v) => v.id == message.id)) continue;
      messages.add(message);
    }
    messages.sort((a, b) {
      final aTime =
          a.sentAt ?? a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime =
          b.sentAt ?? b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    final chatItems = await _generateChatItems(messages);

    emit(state.copyWith(messages: messages, chatItems: chatItems));
  }

  Future<void> _onNewActionMessageReceived(
    _NewActionMessageReceived event,
    Emitter<ChatMessagesState> emit,
  ) async {
    if (event.message.eventId != null) {
      final messages = state.messages.map((m) {
        if (m.eventId == event.message.eventId) {
          return event.message.copyWith(
            noLongerAvailable: event.message.noLongerAvailable,
            expired: event.message.expired,
            eventAgree: event.message.eventAgree,
          );
        }
        return m;
      }).toList();
      final chatItems = await _generateChatItems(messages);
      emit(state.copyWith(messages: messages, chatItems: chatItems));
    }
  }

  @override
  Future<void> close() {
    _userStateSubscription?.cancel();
    _newActionMessageSubscription?.cancel();
    return super.close();
  }
}
