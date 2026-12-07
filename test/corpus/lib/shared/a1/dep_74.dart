import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class FlushbarWrapper extends StatelessWidget {
  const FlushbarWrapper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<FlushbarCubit, FlushbarState?>(
        listener: (_, state) {
          Future.microtask(() {
            if (context.mounted) {
              if (state != null) {
                switch (state.type) {
                  case FlushbarType.success:
                    CustomMessenger().success(
                      context,
                      state: state,
                    );
                    break;
                  case FlushbarType.error:
                    CustomMessenger().error(
                      context,
                      state: state,
                    );
                    break;
                  case FlushbarType.info:
                    CustomMessenger().info(
                      context,
                      state: state,
                      buttonOnPressed: state.buttonOnPressed,
                      buttonText: state.buttonText,
                    );
                    break;
                  default:
                    break;
                }
              }
            }
          });
        },
        child: child,
      );
}
