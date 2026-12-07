import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthenticationFailureListener
    extends BlocListenerBase<AuthenticationBloc, AuthenticationState> {
  const AuthenticationFailureListener({super.key, super.child})
      : super(
          listener: listenerMethod,
          bloc: null,
          listenWhen: listenWhenMethod,
        );

  static void listenerMethod(BuildContext context, AuthenticationState state) =>
      state.deleting
          ? context.dialog.showSnackBarTextDialog(
              context.l10n.userDeletedSuccessfuly,
            )
          : context.dialog.showErrorDialog(error: state.failure);

  static bool listenWhenMethod(
    AuthenticationState previous,
    AuthenticationState current,
  ) =>
      previous.failure != current.failure ||
      previous.deleting != current.deleting;
}
