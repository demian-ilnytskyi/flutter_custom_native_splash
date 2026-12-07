import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NetworkBannerWidget extends StatelessWidget {
  const NetworkBannerWidget({
    required this.child,
    super.key,
    this.alignment = AlignmentGeometry.topRight,
  });
  final Widget? child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NetworkCubit, NetworkStatus>(
      builder: (context, state) {
        if (state.isOffline) {
          final icon = Icon(
            Icons.wifi_off,
            color: context.customTheme.semanticError300,
          );
          if (child == null) {
            return Align(alignment: alignment, child: icon);
          } else {
            return Stack(
              alignment: alignment,
              children: [if (child != null) child!, icon],
            );
          }
        } else {
          return child ?? const SizedBox.shrink();
        }
      },
    );
  }
}
