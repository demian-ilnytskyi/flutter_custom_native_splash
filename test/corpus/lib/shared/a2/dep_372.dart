import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';
import 'dep_373.dart';

class EventsDialogBlocProvider extends StatelessWidget {
  const EventsDialogBlocProvider({
    required this.child,
    this.toUserId,
    this.chatId,
    super.key,
  });
  final Widget child;
  final String? toUserId;
  final int? chatId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.I.get<EventDialogBloc>(param1: toUserId, param2: chatId),
      child: child,
    );
  }
}
