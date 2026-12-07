import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_398.dart';
import '../../shared/a2/dep_402.dart';
import '../../shared/a2/dep_403.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_321.dart';
import '../../shared/a2/dep_323.dart';
import '../../shared/a2/dep_324.dart';

class LikesScreen extends StatelessWidget {
  const LikesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PauseAccount(
      screen: AppRoutes.likes,
      child: LikesBlocProvider(
        child: AppScaffold(
          bottomNavigationBar: const NavigationWidget(screen: AppRoutes.likes),
          bottomSafeArea: false,
          appBar: SearchAppBar(
            textFieldWrapper: ({required builder}) =>
                BlocSelector<
                  LikesWatcherBloc,
                  LikesWatcherState,
                  ({LoadingStatus status, LoadingStatus searchStatus})
                >(
                  selector: (state) =>
                      (searchStatus: state.searchStatus, status: state.status),
                  builder: (context, state) => builder(
                    status: state.status,
                    searchStatus: state.searchStatus,
                  ),
                ),
            onChanged: ({required value, required BuildContext context}) =>
                context.read<LikesWatcherBloc>().add(
                  LikesWatcherEvent.searchLikes(value),
                ),
            onSort: ({required value, required BuildContext context}) => context
                .read<LikesWatcherBloc>()
                .add(LikesWatcherEvent.sortLikes(value)),
            selectedSort: (context) =>
                context.read<LikesWatcherBloc>().state.filters.sort,
          ),
          body: const LikesBody(),
        ),
      ),
    );
  }
}
