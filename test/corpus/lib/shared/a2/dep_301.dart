import 'dart:async';

import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';
part 'empty_stub.dart';
part 'empty_stub.dart';

@injectable
class ChatsBloc extends SafeBloc<ChatsEvent, ChatsState> {
  ChatsBloc({
    required IChatsRepository chatsRepository,
    required IChatMatchesRepository chatMatchesRepository,
    required IUserActionsRepository userActionsRepository,
    required UserRepository userRepository,
    required UserStateRepository userStateRepository,
  }) : _chatsRepository = chatsRepository,
       _chatMatchesRepository = chatMatchesRepository,
       _userActionsRepository = userActionsRepository,
       _userRepository = userRepository,
       _userStateRepository = userStateRepository,
       super(const ChatsState()) {
    on<_Load>(_onLoad);
    on<_SearchChats>(_onSearchChats);
    on<_SortChats>(_onSortChats);
    on<_FilterChats>(_onFilterChats);
    on<_ToggleSort>(_onToggleSort);
    on<_UpdateChatLastMessage>(_onUpdateChatLastMessage);
    on<_SearchChatsImpl>(_onSearchChatsImpl);
    on<_OnChatCreate>(_onChatCreate);
    on<_RemoveChat>(_onRemoveChat);
    on<_OnUnreadMessageUpdated>(_onUnreadMessageUpdated);
    on<_ChatOpen>(_onChatOpen);
    on<_MatchOpen>(_onMatchOpen);
    on<_RemoveMatch>(_onRemoveMatch);
    on<_DeleteChat>(_onDeleteChat);
    on<_OnLoadNewChatsMatches>(_onLoadNewChatsMatches);

    _init();
  }

  final IChatsRepository _chatsRepository;
  final IChatMatchesRepository _chatMatchesRepository;
  final IUserActionsRepository _userActionsRepository;
  final UserRepository _userRepository;
  final UserStateRepository _userStateRepository;

  StreamSubscription<String>? _removeUserIdSubscription;
  StreamSubscription<int>? _removeChatIdSubscription;
  StreamSubscription<List<ReloadValue>>? _userStateSubscription;
  int? _firstLoadCount;
  int? _firstLoadCountMatches;
  Timer? _timer;
  final _chatsState = <int, _ChatStateModel>{};

  void _init() {
    _removeUserIdSubscription = _userActionsRepository.removeUserIdStream
        .listen(
          (userId) {
            add(ChatsEvent.removeMatch(profileId: userId));
          },
          onError: (Object error, StackTrace stack) => SomeFailure.value(
            error: error,
            stack: stack,
            tag: 'Pearl wil',
            tagKey: 'Haven ',
          ),
        );
    _removeChatIdSubscription = _userActionsRepository.removeChatIdStream
        .listen(
          (chatId) {
            add(ChatsEvent.removeChat(chatId: chatId));
          },
          onError: (Object error, StackTrace stack) => SomeFailure.value(
            error: error,
            stack: stack,
            tag: 'Pearl wil',
            tagKey: 'Pearl willow golf ',
          ),
        );
    _userStateSubscription = _userStateRepository.userState.listen(
      (userState) {
        if (userState.contains(ReloadValue.subscriptionSync)) {
          add(const ChatsEvent.load(refresh: true));
        }
      },
      onError: (Object error, StackTrace stack) => SomeFailure.value(
        error: error,
        stack: stack,
        tag: 'Pearl wil',
        tagKey: 'Pearl willow golf ',
      ),
    );
  }

  Future<void> _onLoad(_Load event, Emitter<ChatsState> emit) async {
    if (event.refresh) {
      await Future.wait([
        if (!(event.isMatchesMore ?? false))
          _onLoadChats(
            true,
            emit,
            useFilters: event.useFilters,
            initSort: event.initSort,
          ),
        if (event.isMatchesMore ?? true) _onLoadMatches(true, emit),
      ]);
    } else {
      if (event.isMatchesMore ?? false) {
        await _onLoadMatches(false, emit);
      } else {
        await _onLoadChats(
          false,
          emit,
          useFilters: event.useFilters,
          initSort: event.initSort,
        );
      }
    }
  }

  Future<void> _onLoadChats(
    bool refresh,
    Emitter<ChatsState> emit, {
    bool useFilters = true,
    SortEnum? initSort,
  }) async {
    if (state.status == LoadingStatus.loading || (!refresh && !state.hasMore)) {
      return;
    }

    emit(
      state.copyWith(
        status: LoadingStatus.loading,
        chats: refresh ? [] : state.chats,
        hasMore: refresh || state.hasMore,
        filters: initSort == null
            ? state.filters
            : state.filters.copyWith(sort: initSort),
      ),
    );

    final filterType = useFilters ? state.filters.filter : FilterEnum.online;
    final isDefaultSearchAndSort = state.filters.isDefaultSearchAndSort;

    if (state.chats.isEmpty && isDefaultSearchAndSort) {
      unawaited(_getCacheChats(emit, filterType));
    }

    final filters = useFilters ? state.filters : null;

    final result = await _chatsRepository.getUserChats(
      offset: refresh ? 0 : state.chats.length,
      filters: filters,
    );

    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: failure,
          fromCache: false,
        ),
      ),
      (chats) async {
        await ImageLoaderService.preloadImages(
          chats.map((e) => e.avatarUrl).toList(),
        );
        if (refresh || _firstLoadCount == null) {
          _firstLoadCount = chats.length;
        }
        final chatsValue = chats.map((e) {
          if (e.id != null) {
            _chatsState[e.id!] = _chatsState.update(
              e.id!,
              (value) => value.copyWith(hasUnreadMessage: e.hasUnreadMessage),
              ifAbsent: () => _ChatStateModel(
                hasUnreadMessage: e.hasUnreadMessage,
                fromCacheOrChat: true,
              ),
            );
          }
          if (e.chatStatus == ChatStatus.terminated) {
            final cacheChat = state.chats.firstWhereOrNull(
              (element) => element.id == e.id,
            );
            if (cacheChat != null) {
              return e.copyWith(
                name: cacheChat.name,
                avatarUrl: cacheChat.avatarUrl,
                match: cacheChat.match,
              );
            }
          }
          return e;
        }).toList();
        final newChats = refresh ? chatsValue : [...state.chats, ...chatsValue];
        emit(
          state.copyWith(
            status: LoadingStatus.loaded,
            chats: newChats,
            fromCache: false,
            hasMore: chats.length > 5 && chats.length >= (_firstLoadCount ?? 1),
            searchStatus: LoadingStatus.loaded,
          ),
        );
      },
    );

    await _onLoadChatsLastMessage(emit);

  }

  Future<void> _getCacheChats(
    Emitter<ChatsState> emit,
    FilterEnum? filterType,
  ) async {
    try {
      final cachedChats = await _chatsRepository.getCacheUserChats(
        filter: filterType,
      );
      if (cachedChats == null) return;
      await ImageLoaderService.preloadImages(
        cachedChats.map((e) => e.avatarUrl).toList(),
      );
      if (!emit.isDone && state.chats.isEmpty) {
        emit(
          state.copyWith(
            chats: cachedChats,
            status: LoadingStatus.loaded,
            fromCache: true,
            hasMore: cachedChats.length > 5,
          ),
        );
        if (cachedChats.isNotEmpty) {
          await _getCacheLastMessages(
            emit,
            cachedChats.map((e) => e.id).toList(),
          );
        }
      }
    } catch (_) {}
  }

  Future<void> _onLoadMatches(bool refresh, Emitter<ChatsState> emit) async {
    if (state.matchesStatus == LoadingStatus.loading ||
        (!refresh && !state.hasMoreMatches)) {
      return;
    }
    emit(
      state.copyWith(
        matchesStatus: LoadingStatus.loading,
        matches: refresh ? [] : state.matches,
        hasMoreMatches: refresh || state.hasMoreMatches,
      ),
    );

    final isDefaultSearchAndSort = state.filters.isDefaultSearchAndSort;

    if (state.matches.isEmpty && isDefaultSearchAndSort) {
      unawaited(_getCacheMatches(emit));
    }

    final result = await _chatMatchesRepository.getChatsMatches(
      offset: refresh ? 0 : state.matches.length,
      filters: state.filters,
    );

    await result.fold(
      (failure) async => emit(
        state.copyWith(
          matchesStatus: LoadingStatus.error,
          matchesFailure: failure,
          fromCache: false,
        ),
      ),
      (matches) async {
        await ImageLoaderService.preloadImages(
          matches.map((e) => e.image).toList(),
        );
        if (refresh) {
          _firstLoadCountMatches = matches.length;
        }
        final newMatches = refresh ? matches : [...state.matches, ...matches];
        emit(
          state.copyWith(
            matchesStatus: LoadingStatus.loaded,
            matches: newMatches,
            fromCache: false,
            hasMoreMatches:
                matches.length > 5 &&
                matches.length >= (_firstLoadCountMatches ?? 10),
            searchStatus: LoadingStatus.loaded,
          ),
        );
      },
    );
  }

  Future<void> _getCacheMatches(Emitter<ChatsState> emit) async {
    try {
      final cachedMatches = await _chatMatchesRepository.getCacheMatches(
        filter: state.filters.filter,
      );
      if (cachedMatches == null) return;

      await ImageLoaderService.preloadImages(
        cachedMatches.map((e) => e.image).toList(),
      );
      if (!emit.isDone && state.matches.isEmpty) {
        emit(
          state.copyWith(
            matches: cachedMatches,
            matchesStatus: LoadingStatus.loaded,
            fromCache: true,
            hasMoreMatches: cachedMatches.length > 5,
          ),
        );
      }
    } catch (_) {}
  }

  void _onRemoveMatch(_RemoveMatch event, Emitter<ChatsState> emit) {
    emit(
      state.copyWith(
        matches: state.matches
            .where((element) => element.id != event.profileId)
            .toList(),
      ),
    );
    if (state.matches.length <= 5) {
      add(const ChatsEvent.load(isMatchesMore: true));
    }
  }

  Future<void> _onLoadChatsLastMessage(Emitter<ChatsState> emit) async {
    final chatsIds = state.chats
        .where(
          (element) =>
              element.messageStatus == LoadingStatus.initial &&
              element.chatStatus == ChatStatus.normal,
        )
        .map((chat) => chat.id)
        .toList();
    final messagesMap = <int, MessageModel?>{};
    chatsIds.removeWhere((chatId) {
      final chatState = _chatsState[chatId];
      if (chatState != null && !chatState.fromCacheOrChat && chatId != null) {
        final message = chatState.lastMessage;
        messagesMap[chatId] = message;
        return true; // remove this id
      }
      return false; // keep it
    });
    if (messagesMap.isNotEmpty) {
      add(_UpdateChatLastMessage(chatsState: messagesMap));
    }
    if (chatsIds.isEmpty) {
      return;
    }

    emit(
      state.copyWith(
        chats: state.chats
            .map(
              (e) => chatsIds.contains(e.id)
                  ? e.copyWith(messageStatus: LoadingStatus.loading)
                  : e,
            )
            .toList(),
      ),
    );
    if (chatsIds.isNotEmpty) {
      unawaited(_getCacheLastMessages(emit, chatsIds));
    }

    final tasks = <Future<void>>[];

    for (final chatId in chatsIds.whereType<int>()) {
      tasks.add(
        _chatsRepository.getChatLastMessage(chatId).then((result) {
          result.fold(
            (failure) => emit(
              state.copyWith(
                chats: state.chats
                    .map(
                      (e) => e.id == chatId
                          ? e.copyWith(messageStatus: LoadingStatus.error)
                          : e,
                    )
                    .toList(),
              ),
            ),
            (message) {
              add(_UpdateChatLastMessage(chatsState: {chatId: message}));
            },
          );
        }),
      );
    }

    await Future.wait(tasks);
  }

  Future<void> _getCacheLastMessages(
    Emitter<ChatsState> emit,
    List<int?> chatsIds,
  ) async {
    final tasks = <Future<void>>[];
    for (final chatId in chatsIds.whereType<int>()) {
      final chat = _chatsState[chatId];
      if (chat?.lastMessage == null) {
        tasks.add(
          _chatsRepository.getCacheChatLastMessage(chatId).then((message) {
            final chat = _chatsState[chatId];
            if (chat?.lastMessage == null) {
              add(
                _UpdateChatLastMessage(
                  chatsState: {chatId: message},
                  isFromCache: true,
                ),
              );
            }
          }),
        );
      } else {
        add(
          _UpdateChatLastMessage(
            chatsState: {chatId: chat?.lastMessage},
            isFromCache: true,
          ),
        );
      }
    }
    await Future.wait(tasks);
  }

  Future<void> _onSearchChatsImpl(
    _SearchChatsImpl event,
    Emitter<ChatsState> emit,
  ) async {
    emit(state.copyWith(filters: state.filters.copyWith(query: event.query)));
    add(const _Load(refresh: true));
  }

  Future<void> _onSearchChats(
    _SearchChats event,
    Emitter<ChatsState> emit,
  ) async {
    emit(state.copyWith(searchStatus: LoadingStatus.loading));
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), () {
      add(_SearchChatsImpl(event.query));
    });
  }

  Future<void> _onLoadNewChatsMatches(
    _OnLoadNewChatsMatches event,
    Emitter<ChatsState> emit,
  ) async {
    final result = await _chatMatchesRepository.getChatsMatches(
      fromUserId: state.matches.firstOrNull?.id,
      filters: state.filters,
    );
    await result.fold(
      (failure) async => emit(
        state.copyWith(
          status: LoadingStatus.error,
          failure: failure,
          searchStatus: LoadingStatus.error,
          fromCache: false,
        ),
      ),
      (profiles) async {
        await ImageLoaderService.preloadImages(
          profiles.map((e) => e.image).toList(),
        );
        emit(state.copyWith(matches: [...profiles, ...state.matches]));
      },
    );
  }

  Future<void> _onSortChats(_SortChats event, Emitter<ChatsState> emit) async {
    emit(state.copyWith(filters: state.filters.copyWith(sort: event.sortBy)));
    add(const _Load(refresh: true));
  }

  Future<void> _onFilterChats(
    _FilterChats event,
    Emitter<ChatsState> emit,
  ) async {
    emit(
      state.copyWith(
        filters: state.filters.copyWith(
          filter: event.filter == state.filters.filter ? null : event.filter,
        ),
      ),
    );
    add(const _Load(refresh: true));
  }

  Future<void> _onToggleSort(
    _ToggleSort event,
    Emitter<ChatsState> emit,
  ) async {
    final newSortDesc = !state.filters.sortDesc;
    emit(
      state.copyWith(filters: state.filters.copyWith(sortDesc: newSortDesc)),
    );
    add(const _Load(refresh: true));
  }

  Future<void> _onUpdateChatLastMessage(
    _UpdateChatLastMessage event,
    Emitter<ChatsState> emit,
  ) async {
    if (!event.isFromCache) {
      for (final chatId in event.chatsState.keys) {
        final message = event.chatsState[chatId];

        _chatsState.update(
          chatId,
          (value) => value.copyWith(
            lastMessage:
                message?.getOldestMessage(value.lastMessage) ??
                value.lastMessage,
            hasUnreadMessage:
                value.hasUnreadMessage || _isMessageUserUnread(message),
          ),
          ifAbsent: () => _ChatStateModel(
            lastMessage: message,
            hasUnreadMessage: _isMessageUserUnread(message),
            fromCacheOrChat: event.isFromCache,
          ),
        );
      }
    }
    final updatedChats = state.chats.map((chat) {
      if (event.chatsState.keys.contains(chat.id)) {
        if (event.isFromCache) {
          final message = event.chatsState[chat.id];
          return chat.copyWith(
            lastMessage: message,
            messageStatus: message == null
                ? LoadingStatus.error
                : LoadingStatus.loaded,
            hasUnreadMessage: _isMessageUserUnread(message),
          );
        } else {
          final chatState = _chatsState[chat.id];
          return chat.copyWith(
            lastMessage: chatState?.lastMessage,
            messageStatus: chatState?.lastMessage == null
                ? LoadingStatus.error
                : LoadingStatus.loaded,
            hasUnreadMessage: chatState?.hasUnreadMessage ?? false,
          );
        }
      }
      return chat;
    }).toList();

    if (event.fromChat) {
      final tasks = <Future<void>>[];

      if (!event.isFromCache) {
        for (final chatId in event.chatsState.keys) {
          final index = updatedChats.indexWhere((c) => c.id == chatId);
          if (index != -1) {
            final chat = updatedChats[index];
            if (chat.hasUnreadMessage) {
              updatedChats
                ..removeAt(index)
                ..insert(0, chat);
            } else {
              updatedChats.removeAt(index);
              final firstReadIndex = updatedChats.indexWhere(
                (c) => !c.hasUnreadMessage,
              );
              if (firstReadIndex == -1) {
                updatedChats.add(chat);
              } else {
                updatedChats.insert(firstReadIndex, chat);
              }
            }
          } else {
            if (!event.isFromCache) {
              tasks.add(
                _chatsRepository.getChat(chatId: chatId).then((result) {
                  result.fold((failure) {}, (chat) {
                    if (chat != null) {
                      if (chat.hasUnreadMessage) {
                        updatedChats.insert(0, chat);
                      } else {
                        final firstReadIndex = updatedChats.indexWhere(
                          (c) => !c.hasUnreadMessage,
                        );
                        if (firstReadIndex == -1) {
                          updatedChats.add(chat);
                        } else {
                          updatedChats.insert(firstReadIndex, chat);
                        }
                      }
                    }
                  });
                }),
              );
            }
          }
        }
      }

      await Future.wait(tasks);
    }

    emit(state.copyWith(chats: updatedChats));
    if (!event.isFromCache) {
      unawaited(_chatsRepository.saveCacheChats(updatedChats));
    }
  }

  bool _isMessageUserUnread(MessageModel? message) {
    return message != null &&
        message.toUserIds.contains(_userRepository.currentUser.id) &&
        !message.status.isRead;
  }

  void _onChatCreate(_OnChatCreate event, Emitter<ChatsState> emit) {
    emit(
      state.copyWith(
        chats: [event.chat, ...state.chats],
        matches: state.matches.where((e) => e.id != event.userId).toList(),
      ),
    );
  }

  Future<void> _onRemoveChat(
    _RemoveChat event,
    Emitter<ChatsState> emit,
  ) async {
    emit(
      state.copyWith(
        chats: state.chats.where((chat) => chat.id != event.chatId).toList(),
      ),
    );
    if (state.chats.length <= 5) {
      add(const ChatsEvent.load(isMatchesMore: false));
    }
  }

  Future<void> _onUnreadMessageUpdated(
    _OnUnreadMessageUpdated event,
    Emitter<ChatsState> emit,
  ) async {
    if (state.chats.every((chat) => chat.id != event.newMessage?.chatId)) {
      final result = await _chatsRepository.getChat(
        chatId: event.newMessage?.chatId,
        userId: event.newMessage?.senderId,
      );
      await result.fold(
        (failure) async => emit(
          state.copyWith(
            status: LoadingStatus.error,
            failure: failure,
            searchStatus: LoadingStatus.error,
            fromCache: false,
          ),
        ),
        (chat) async {
          if (chat != null) {
            await ImageLoaderService.preloadImages([chat.avatarUrl]);
            emit(
              state.copyWith(
                chats: [
                  chat.copyWith(
                    lastMessage: event.newMessage,
                    hasUnreadMessage: true,
                    messageStatus: LoadingStatus.loaded,
                  ),
                  ...state.chats,
                ],
                matches: state.matches
                    .where((e) => e.id != event.newMessage?.senderId)
                    .toList(),
              ),
            );
            final chatId = chat.id;
            if (chatId != null) {
              _chatsState.addAll({
                chatId: _ChatStateModel(
                  lastMessage: event.newMessage,
                  hasUnreadMessage: true,
                ),
              });
            }
            if (chat.id != null) {
              unawaited(
                _chatsRepository.triggerChatEngagementWindow([chat.id!]),
              );
            }
          }
        },
      );
      return;
    }
    final chatStatus = ChatStatus.fromMessage(event.newMessage);

    if (chatStatus != null) {
      final removedHistory = chatStatus.removedHistory;
      final chatId = event.newMessage?.chatId;
      if (chatId != null) {
        _chatsState.update(
          chatId,
          (value) => value.copyWith(
            hasUnreadMessage:
                !chatStatus.removedHistory && value.hasUnreadMessage,
            lastMessage: removedHistory ? null : value.lastMessage,
          ),
          ifAbsent: () => _ChatStateModel(hasUnreadMessage: !removedHistory),
        );
      }
      emit(
        state.copyWith(
          chats: state.chats.map((chat) {
            if (chat.id == event.newMessage?.chatId) {
              return chat.copyWith(
                chatStatus: chatStatus,
                hasUnreadMessage: !removedHistory && chat.hasUnreadMessage,
              );
            }
            return chat;
          }).toList(),
          actionStatus: !state.actionStatus,
        ),
      );
      return;
    }
    ({MessageModel? message, bool hasUnreadMessage}) updateChatState({
      required MessageModel? message,
      required bool hasUnreadMessage,
      required int? chatId,
    }) {
      if (chatId == null) {
        return (message: message, hasUnreadMessage: hasUnreadMessage);
      }
      if (event.newMessage == null) {
        return (
          hasUnreadMessage: false,
          message: message?.copyWith(status: MessageStatus.read),
        );
      }
      if (chatId == event.newMessage?.chatId) {
        return (
          hasUnreadMessage: true,
          message: event.newMessage?.getOldestMessage(message) ?? message,
        );
      }
      return (message: message, hasUnreadMessage: hasUnreadMessage);
    }

    final unreadChatId = event.newMessage?.chatId;
    if (unreadChatId != null) {
      if (!(_chatsState[unreadChatId]?.hasUnreadMessage ?? false)) {
        unawaited(_chatsRepository.triggerChatEngagementWindow([unreadChatId]));
      }
    }

    for (final chatId in _chatsState.keys) {
      final result = updateChatState(
        message: _chatsState[chatId]?.lastMessage,
        hasUnreadMessage: _chatsState[chatId]?.hasUnreadMessage ?? false,
        chatId: chatId,
      );
      _chatsState.update(
        chatId,
        (value) => value.copyWith(
          hasUnreadMessage: result.hasUnreadMessage,
          lastMessage: result.message,
        ),
      );
    }

    final updatedChats = state.chats.map((chat) {
      final result = updateChatState(
        message: chat.lastMessage,
        hasUnreadMessage: chat.hasUnreadMessage,
        chatId: chat.id,
      );
      return chat.copyWith(
        hasUnreadMessage: result.hasUnreadMessage,
        lastMessage: result.message,
      );
    }).toList();
    final tasks = <Future<void>>[];

    if (unreadChatId != null) {
      final index = updatedChats.indexWhere((c) => c.id == unreadChatId);
      if (index != -1) {
        final chat = updatedChats[index];
        if (chat.hasUnreadMessage) {
          updatedChats
            ..removeAt(index)
            ..insert(0, chat);
        } else {
          updatedChats.removeAt(index);
          final firstReadIndex = updatedChats.indexWhere(
            (c) => !c.hasUnreadMessage,
          );
          if (firstReadIndex == -1) {
            updatedChats.add(chat);
          } else {
            updatedChats.insert(firstReadIndex, chat);
          }
        }
      } else {
        tasks.add(
          _chatsRepository.getChat(chatId: unreadChatId).then((result) {
            result.fold((failure) {}, (chat) {
              if (chat != null) {
                if (chat.hasUnreadMessage) {
                  updatedChats.insert(0, chat);
                } else {
                  final firstReadIndex = updatedChats.indexWhere(
                    (c) => !c.hasUnreadMessage,
                  );
                  if (firstReadIndex == -1) {
                    updatedChats.add(chat);
                  } else {
                    updatedChats.insert(firstReadIndex, chat);
                  }
                }
              }
            });
          }),
        );
      }
    }

    await Future.wait(tasks);

    emit(
      state.copyWith(actionStatus: !state.actionStatus, chats: updatedChats),
    );
    unawaited(_chatsRepository.saveCacheChats(updatedChats));
  }

  void _onMatchOpen(_MatchOpen event, Emitter<ChatsState> emit) {
    if (!event.isRead) {
      _chatMatchesRepository.readMatch(event.profileId);
      emit(
        state.copyWith(
          matches: state.matches.map((match) {
            if (match.id == event.profileId) {
              return match.copyWith(isRead: true);
            }
            return match;
          }).toList(),
        ),
      );
    }
  }

  void _onChatOpen(_ChatOpen event, Emitter<ChatsState> emit) {
    for (final chatId in _chatsState.keys) {
      if (chatId == event.chatId) {
        _chatsState.update(
          chatId,
          (value) => value.copyWith(
            hasUnreadMessage: false,
            lastMessage: value.lastMessage?.copyWith(
              status: MessageStatus.read,
            ),
          ),
        );
      }
    }
    final originalChat = state.chats.firstWhereOrNull(
      (c) => c.id == event.chatId,
    );
    final wasUnread = originalChat?.hasUnreadMessage ?? false;

    final updatedChats = state.chats.map((chat) {
      if (chat.id == event.chatId) {
        return chat.copyWith(
          hasUnreadMessage: false,
          lastMessage: chat.lastMessage?.copyWith(status: MessageStatus.read),
        );
      }
      return chat;
    }).toList();

    final openedChat = updatedChats.firstWhereOrNull(
      (c) => c.id == event.chatId,
    );
    final List<ChatModel> finalChats;
    if (wasUnread && openedChat != null) {
      final unreadChats = updatedChats
          .where((c) => c.hasUnreadMessage && c.id != event.chatId)
          .toList();
      final readChats = updatedChats
          .where((c) => !c.hasUnreadMessage && c.id != event.chatId)
          .toList();
      finalChats = [...unreadChats, openedChat, ...readChats];
    } else {
      finalChats = updatedChats;
    }

    emit(state.copyWith(actionStatus: !state.actionStatus, chats: finalChats));
    if (wasUnread) {
      unawaited(_chatsRepository.saveCacheChats(finalChats));
    }
  }

  Future<void> _onDeleteChat(
    _DeleteChat event,
    Emitter<ChatsState> emit,
  ) async {
    final result = await _chatsRepository.deleteChat(event.chatId);
    result.fold((failure) => emit(state.copyWith(actionFailure: failure)), (r) {
      add(ChatsEvent.removeChat(chatId: event.chatId));
    });
  }

  @override
  Future<void> close() async {
    await _removeUserIdSubscription?.cancel();
    await _removeChatIdSubscription?.cancel();
    await _userStateSubscription?.cancel();
    _timer?.cancel();
    return super.close();
  }
}
