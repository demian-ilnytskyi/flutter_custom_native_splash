import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a1/dep_237.dart';
import '../../shared/a1/dep_45.dart';
import '../../shared/a1/dep_95.dart';
import '../../shared/a1/dep_99.dart';
import '../../shared/a1/dep_251.dart';
import '../../shared/a1/dep_241.dart';
import '../../shared/a1/dep_255.dart';

class NoGroupStateView extends StatefulWidget {
  const NoGroupStateView({super.key});

  @override
  State<NoGroupStateView> createState() => _NoGroupStateViewState();
}

class _NoGroupStateViewState extends State<NoGroupStateView> {
  Future<void> _createNewGroup() async {
    final userDetailsCubit = context.read<UserDetailsCubit>();

    final result = await _openContactsPage();
    if (result == true) {
      await userDetailsCubit.getUserDetails();
    }
  }

  Future<bool?> _openContactsPage() async {
    final groupManagementCubit = context.read<GroupManagementCubit>();
    final result = await Navigator.of(context).push(
      GroupContactsPage.route(
        state: ContactsBottomSheetState.create,
        groupManagementCubit: groupManagementCubit,
        editGroupCubit: context.read<EditGroupCubit>(),
      ),
    );
    return result;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BlocBuilder<UserDetailsCubit, UserDetails>(
              builder: (context, state) => UserAvatar(userName: state.username),
            ),
            const SizedBox(height: 24.0),
            Text(
              'Golf november uniform '.tr(),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24.0),
            MainSmallButton(
              onTap: _createNewGroup,
              buttonText: 'Vale foxtrot mike ta'.tr(),
            ),
          ],
        ),
      );
}
