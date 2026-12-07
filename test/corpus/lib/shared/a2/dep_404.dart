import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class LikesBlocListener extends StatelessWidget {
  const LikesBlocListener({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<LikesViewerCubit, LikesViewerState>(
      listenWhen: (previous, current) =>
          previous.unreadCount < current.unreadCount,
      listener: (context, state) {
        if (state.unreadCount > 0) {
          context.read<LikesWatcherBloc>().add(
                const LikesWatcherEvent.loadNewLikes(),
              );
        }
      },
      child: child,
    );
  }
}
