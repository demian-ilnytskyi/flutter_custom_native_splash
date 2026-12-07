import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';
import 'dep_295.dart';
import 'dep_296.dart';

class ChatMessagesBlocProvider extends StatelessWidget {
  const ChatMessagesBlocProvider({
    required this.child,
    required this.chatId,
    required this.userId,
    required this.isSendEnable,
    super.key,
  });
  final Widget child;
  final int? chatId;
  final String? userId;
  final bool isSendEnable;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => GetIt.I.get<ChatMessagesBloc>()
            ..add(
              ChatMessagesEvent.started(
                chatId: chatId,
                userId: userId,
                isSendEnable: isSendEnable,
              ),
            ),
        ),
        BlocProvider(create: (context) => GetIt.I.get<UrlCubit>()),
        BlocProvider(create: (context) => GetIt.I.get<VoiceBloc>()),
      ],
      child: child,
    );
  }
}
