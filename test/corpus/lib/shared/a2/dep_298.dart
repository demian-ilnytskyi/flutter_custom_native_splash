import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ChatMessagesBlocListener extends StatelessWidget {
  const ChatMessagesBlocListener({
    required this.child,
    required this.userId,
    super.key,
    this.chatsBloc,
  });
  final Widget child;
  final ChatsBloc? chatsBloc;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<UrlCubit, UrlState>(
          listener: (context, state) {
            if (state.status == UrlEnum.copy) {
              context.dialog.showSnackBarTextDialog(
                context.l10n.chatMessageCopied,
              );
            } else if (state.status == UrlEnum.copyError) {
              context.dialog.showErrorDialog(error: state.failure);
            }
          },
        ),
        BlocListener<VoiceBloc, VoiceState>(
          listener: (context, state) {
            if (state.failure == SomeFailure.microphonePermissionDenied) {
              context.dialog.microphoneOpenSettingsDialog();
            } else {
              context.dialog.showErrorDialog(error: state.failure);
            }
          },
          listenWhen: (previous, current) =>
              previous.failure != current.failure,
        ),
        BlocListener<VoiceBloc, VoiceState>(
          listener: (context, state) {
            if (state.playerState == VoicePlayerState.stopped) {
              context.read<ChatMessagesBloc>().add(
                    ChatMessagesEvent.voiceMessageSent(state.file),
                  );
            }
          },
          listenWhen: (previous, current) =>
              previous.playerState != current.playerState,
        ),
        BlocListener<ChatMessagesBloc, ChatMessagesState>(
          listener: (context, state) {
            context.dialog.showErrorDialog(error: state.chatFailure);
          },
          listenWhen: (previous, current) =>
              previous.chatFailure != current.chatFailure,
        ),
        BlocListener<ChatMessagesBloc, ChatMessagesState>(
          listener: (context, state) {
            if (state.cameraFailure == SomeFailure.cameraPermissionDenied) {
              context.dialog.cameraOpenSettingsDialog();
            } else {
              context.dialog.showErrorDialog(error: state.cameraFailure);
            }
          },
          listenWhen: (previous, current) =>
              previous.cameraFailure != current.cameraFailure,
        ),
        BlocListener<ChatMessagesBloc, ChatMessagesState>(
          listener: (context, state) {
            context.dialog.showErrorDialog(error: state.failure);
          },
          listenWhen: (previous, current) =>
              previous.lastMessageFailure != current.lastMessageFailure,
        ),
        BlocListener<ChatViewerCubit, ChatViewerState>(
          listenWhen: (previous, current) =>
              previous.newMessage != current.newMessage,
          listener: (context, state) {
            if (state.newMessage != null) {
              final messageBloc = context.read<ChatMessagesBloc>();
              final chatId = messageBloc.state.chat?.id;
              if (chatId == state.newMessage?.chatId) {
                messageBloc.add(
                  ChatMessagesEvent.updateChatsMessages(state.newMessage!),
                );
                if (chatsBloc != null) {
                  if (chatId != null) {
                    chatsBloc?.add(ChatsEvent.chatOpen(chatId));
                  }
                }
              }
            }
          },
        ),
        if (chatsBloc != null) ...[
          BlocListener<ChatMessagesBloc, ChatMessagesState>(
            listener: (context, state) {
              final chat = state.chat;
              if (chat?.id != null) {
                chatsBloc?.add(
                  ChatsEvent.updateChatLastMessage(
                    chatsState: {
                      chat!.id!: state.messages.firstOrNull?.copyWith(
                        status: MessageStatus.read,
                      ),
                    },
                    fromChat: true,
                  ),
                );
              }
            },
            listenWhen: (previous, current) =>
                previous.messages.firstOrNull?.id !=
                    current.messages.firstOrNull?.id &&
                previous.messages.isNotEmpty,
          ),
          BlocListener<ChatMessagesBloc, ChatMessagesState>(
            listener: (context, state) {
              final chat = state.chat;
              if (userId != null && chat?.id != null && !state.chatFromCache) {
                chatsBloc?.add(
                  ChatsEvent.onChatCreate(
                    chat: chat!.copyWith(
                      messageStatus: LoadingStatus.loaded,
                      lastMessage: state.messages.firstOrNull?.copyWith(
                        status: MessageStatus.read,
                      ),
                    ),
                    userId: userId,
                  ),
                );
              }
            },
            listenWhen: (previous, current) =>
                previous.chatStatus != current.chatStatus ||
                previous.chat?.id != current.chat?.id,
          ),
        ],
      ],
      child: child,
    );
  }
}
