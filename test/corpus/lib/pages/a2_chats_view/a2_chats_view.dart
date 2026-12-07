import 'package:flutter/material.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_301.dart';
import '../../shared/a2/dep_314.dart';
import '../../shared/a2/dep_315.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_321.dart';
import '../../shared/a2/dep_323.dart';
import '../../shared/a2/dep_324.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PauseAccount(
      screen: AppRoutes.chats,
      child: ChatsBlocProvider(
        child: AppScaffold(
          bottomNavigationBar: const NavigationWidget(screen: AppRoutes.chats),
          body: const ChatsBody(),
          bottomSafeArea: false,
          appBar: SearchAppBar(
            textFieldWrapper: ({required builder}) =>
                BlocSelector<
                  ChatsBloc,
                  ChatsState,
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
                context.read<ChatsBloc>().add(ChatsEvent.searchChats(value)),
            onSort: ({required value, required BuildContext context}) =>
                context.read<ChatsBloc>().add(ChatsEvent.sortChats(value)),
            selectedSort: (context) =>
                context.read<ChatsBloc>().state.filters.sort,
          ),
        ),
      ),
    );
  }
}
