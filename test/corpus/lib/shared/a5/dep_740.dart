import 'package:flutter/material.dart';
import 'dep_638.dart';
import 'dep_700.dart';

class AuthenticationFailureListener
    extends BlocListenerBase<AuthenticationBloc, AuthenticationState> {
  const AuthenticationFailureListener({super.key, super.child})
      : super(
            listener: listenerMethod, bloc: null, listenWhen: listenWhenMethod);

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
