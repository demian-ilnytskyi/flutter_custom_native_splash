import '../../shared/a4/dep_552.dart';
import '../../shared/a4/dep_554.dart';
import '../../shared/a4/dep_557.dart';
import '../../shared/a4/dep_614.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DiscoverSearchScreen extends StatelessWidget {
  const DiscoverSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DiscoverBlocProvider(
      showInitialLoading: false,
      child: BlocBuilder<DiscoverBloc, DiscoverState>(
        builder: (context, state) {
          return AppScaffold(
            appBar: CustomAppBar(
              pathName: null,
              title: context.l10n.searchScreenTitle,
            ),
            body: const DiscoverSearchBody(),
          );
        },
      ),
    );
  }
}
