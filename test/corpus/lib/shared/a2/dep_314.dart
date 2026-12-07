import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';
import 'dep_301.dart';

class ChatsBlocProvider extends StatelessWidget {
  const ChatsBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.I.get<ChatsBloc>()..add(const ChatsEvent.load(refresh: true)),
      lazy: false,
      child: child,
    );
  }
}
