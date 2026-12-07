import 'package:flutter/material.dart';
import 'empty_stub.dart';

class NetworkBannerWidget extends StatelessWidget {
  const NetworkBannerWidget({
    required this.child,
    super.key,
    this.alignment = AlignmentGeometry.topRight,
    this.padding,
  });
  final Widget? child;
  final AlignmentGeometry alignment;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NetworkCubit, NetworkState>(
      builder: (context, state) {
        if (state.status.isOffline) {
          final icon = Padding(
            padding: padding ?? EdgeInsets.only(right: 8.h),
            child: Icon(Icons.wifi_off, color: Colors.red.shade300),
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
