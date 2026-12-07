import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class FlutterMapNavigationStepLayer extends StatelessWidget {
  const FlutterMapNavigationStepLayer({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FlutterMapManagementCubit, FlutterMapManagementState>(
        builder: (context, state) {
          if (state.bottomSheetHandler == MapBottomSheetsHandler.navigation) {
            return BlocBuilder<HomeNavigationCubit, HomeNavigationEnum>(
              builder: (context, state) {
                switch (state) {
                  case HomeNavigationEnum.directions:
                    return const DirectionView();
                  case HomeNavigationEnum.map:
                    return const MapNavigationNextStepTile();
                  case HomeNavigationEnum.industry:
                  case HomeNavigationEnum.resort:
                    return const SizedBox.shrink();
                }
              },
            );
          }
          return const SizedBox.shrink();
        },
      );
}
