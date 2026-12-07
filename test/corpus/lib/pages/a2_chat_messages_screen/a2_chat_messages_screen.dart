import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_294.dart';
import '../../shared/a2/dep_297.dart';
import '../../shared/a2/dep_303.dart';
import '../../shared/a2/dep_301.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class ChatMessagesScreen extends StatelessWidget {
  const ChatMessagesScreen({
    required this.chatId,
    required this.chatsBloc,
    required this.userId,
    required this.isSendEnable,
    super.key,
  });
  final int? chatId;
  final ChatsBloc? chatsBloc;
  final String? userId;
  final bool isSendEnable;

  @override
  Widget build(BuildContext context) {
    if (chatId == null && userId == null) {
      return AppScaffold(
        appBar: CustomAppBar(path: AppRoutes.chats, title: context.l10n.chat),
        body: Center(child: Text(context.l10n.chatNotFound)),
      );
    }
    return ChatMessagesBlocProvider(
      chatId: chatId,
      userId: userId,
      isSendEnable: isSendEnable,
      child: AppScaffold(
        appBar: MessagesAppBar(userId: userId),
        bottomSafeArea: false,
        body: ChatMessagesBody(chatsBloc: chatsBloc, userId: userId),
      ),
    );
  }
}
