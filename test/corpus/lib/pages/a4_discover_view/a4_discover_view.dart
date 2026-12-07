import '../../shared/a4/dep_552.dart';
import '../../shared/a4/dep_554.dart';
import '../../shared/a4/dep_557.dart';
import '../../shared/a4/dep_558.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:go_router/go_router.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DiscoverBlocProvider(
      child: BlocConsumer<DiscoverBloc, DiscoverState>(
        listener: (context, state) {
          if (state is DiscoverFailure) {
            context.dialog.showErrorDialog(error: state.failure);
          }
        },
        builder: (context, state) {
          return AppScaffold(
            appBar: CustomAppBar(
              pathName: null,
              title: context.l10n.discover,
            ),
            body: const DiscoverBody(),
            bottomNavigationBar: BottomNavigationWidget(
              screenName: KRoute.discover.name,
            ),
            floatingActionButton: AppFloatingButton(
              onPressed: () {
                context.goNamed(KRoute.createDeck.name);
              },
            ),
          );
        },
      ),
    );
  }
}
