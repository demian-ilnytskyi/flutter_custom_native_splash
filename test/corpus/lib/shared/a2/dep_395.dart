import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class HomeBlocListener extends StatelessWidget {
  const HomeBlocListener({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final createAt = DateTime.now();
    return MultiBlocListener(
      listeners: [
        BlocListener<AppVersionCubit, AppVersionState>(
          listenWhen: (previous, current) =>
              !previous.mobHasNewBuild && current.mobHasNewBuild,
          listener: (context, state) {
            context.dialog.showMobUpdateAppDialog(
              hasNewVersion: state.mobHasNewBuild,
            );
          },
        ),
        BlocAccountListener(context: context),
        BlocListener<HomeWatcherBloc, HomeWatcherState>(
          listenWhen: (previous, current) =>
              previous.actionFailure != current.actionFailure,
          listener: (context, state) {
            context.dialog.showErrorDialog(error: state.actionFailure);
          },
        ),
        BlocListener<NetworkCubit, NetworkState>(
          listener: (context, state) {
            if (!state.status.isOffline) {
              if (state.inited) {
                if (DateTime.now().difference(createAt).inSeconds > 2) {
                  context.read<HomeWatcherBloc>().add(
                        const HomeWatcherEvent.reset(),
                      );
                }
              }
            } else {
              if (state.inited) {
                Future.delayed(const Duration(milliseconds: 200), () {
                  if (context.mounted) {
                    if (context.read<NetworkCubit>().state.status.isOffline) {
                      context.dialog.showNoInternetDialog();
                    }
                  }
                });
              }
            }
          },
        ),
        BlocListener<PermissionsWatcherBloc, PermissionsWatcherState>(
          listenWhen: (previous, current) =>
              !previous.locationPermission.isAllow &&
              current.locationPermission.isAllow,
          listener: (context, state) {
            context.read<HomeWatcherBloc>().add(
                  const HomeWatcherEvent.loadMore(
                    isTopPage: true,
                    reload: true,
                  ),
                );
          },
        ),
        const AuthenticationFailureListener(),
        const NotificationsListener(),
        const AttendanceVerificationListener(),
      ],
      child: child,
    );
  }
}
