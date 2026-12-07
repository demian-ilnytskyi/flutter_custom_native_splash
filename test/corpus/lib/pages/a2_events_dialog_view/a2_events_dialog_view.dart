import 'package:flutter/material.dart';
import '../../shared/a2/dep_372.dart';
import '../../shared/a2/dep_374.dart';

class EventsDialog extends StatelessWidget {
  const EventsDialog({required this.toUserId, this.chatId, super.key});
  final String? toUserId;
  final int? chatId;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xfffafafa),
      child: EventsDialogBlocProvider(
        toUserId: toUserId,
        chatId: chatId,
        child: const SafeArea(child: EventsDialogBody()),
      ),
    );
  }
}
