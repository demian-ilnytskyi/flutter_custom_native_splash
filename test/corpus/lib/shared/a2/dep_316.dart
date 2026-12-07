import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ChatsBlocListener extends StatelessWidget {
  const ChatsBlocListener({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ChatViewerCubit, ChatViewerState>(
          listener: (context, state) => context.read<ChatsBloc>().add(
                ChatsEvent.onUnreadMessageUpdated(newMessage: state.newMessage),
              ),
          listenWhen: (previous, current) =>
              previous.newMessage != current.newMessage,
        ),
        BlocListener<ChatsBloc, ChatsState>(
          listener: (context, state) {
            context.dialog.showErrorDialog(error: state.actionFailure);
          },
          listenWhen: (previous, current) =>
              previous.actionFailure != current.actionFailure,
        ),
        BlocListener<MatchesViewerCubit, MatchesViewerState>(
          listener: (context, state) {
            if (state.unreadCount > 0) {
              context.read<ChatsBloc>().add(
                    const ChatsEvent.onLoadNewChatsMatches(),
                  );
            }
          },
          listenWhen: (previous, current) =>
              previous.unreadCount < current.unreadCount,
        ),
      ],
      child: child,
    );
  }
}
