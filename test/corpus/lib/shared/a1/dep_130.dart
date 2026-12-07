import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class MapOutOfResortGuard extends StatelessWidget {
  const MapOutOfResortGuard({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PermissionHandlerCubit, PermissionHandlerState>(
        builder: (context, permissionState) =>
            BlocBuilder<OpenSnowMapCubit, OpenSnowMapState>(
          builder: (context, snowMapState) {
            if (!permissionState.locationAccessStatus.isAllow) {
              return const SizedBox.shrink();
            }
            if (snowMapState.status.isFailure) {
              return const OutOfResortMapScreen(inProgress: false);
            }
            return const SizedBox.shrink();
          },
        ),
      );
}
