import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EvetsBlocListener extends StatelessWidget {
  const EvetsBlocListener({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReceivedEventsBloc, ReceivedEventsState>(
      listener: (context, state) {
        context.dialog.showErrorDialog(error: state.actionFailure);
      },
      listenWhen: (previous, current) =>
          previous.actionFailure != current.actionFailure,
      child: child,
    );
  }
}
