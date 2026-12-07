import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class FlutterMapLoadingLayer extends StatefulWidget {
  const FlutterMapLoadingLayer({super.key});

  @override
  State<FlutterMapLoadingLayer> createState() => _FlutterMapLoadingLayerState();
}

class _FlutterMapLoadingLayerState extends State<FlutterMapLoadingLayer> {
  late double? blur;
  late bool show;
  @override
  void initState() {
    blur = 16;
    show = true;
    Future.delayed(
      const Duration(seconds: 3),
      () {
        if (!mounted) return;
        setState(() {
          show = false;
        });
      },
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) =>
      BlocSelector<FlutterMapManagementCubit, FlutterMapManagementState, bool>(
        selector: (state) =>
            state.mapConfigStatus.isInProgress ||
            state.routeBuilderStatus.isInProgress,
        builder: (context, showLoading) {
          if (show || showLoading) {
            final loadingWidget = MapLoadingLayer(
              blur: blur ?? 2,
            );
            if (blur != null) {
              return BackgroundWidget(child: loadingWidget);
            } else {
              return loadingWidget;
            }
          } else {
            blur = null;
            return const SizedBox.shrink();
          }
        },
      );
}
