import 'package:flutter/widgets.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class AuthenticationServiceHelperWidget extends StatelessWidget {
  const AuthenticationServiceHelperWidget({
    required this.waitText,
    required this.builder,
    super.key,
  });
  final Widget Function({required bool loading}) builder;
  final String waitText;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<
      AuthenticationServicesCubit,
      AuthenticationServicesState
    >(
      listener: (context, state) =>
          context.dialog.showAuthenticationServiceDialog(
            state.status,
            failure: state.failure,
            waitText: waitText,
          ),
      builder: (context, state) => builder(loading: state.status.isLoading),
    );
  }
}
