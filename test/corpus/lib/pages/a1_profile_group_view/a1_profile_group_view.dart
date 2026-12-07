import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a1/dep_95.dart';
import '../../shared/a1/dep_99.dart';
import '../../shared/a1/dep_224.dart';
import '../../shared/a1/dep_225.dart';

class ProfileGroupView extends StatefulWidget {
  const ProfileGroupView({super.key});

  @override
  State<ProfileGroupView> createState() => _ProfileGroupViewState();
}

class _ProfileGroupViewState extends State<ProfileGroupView> {
  @override
  Widget build(BuildContext context) =>
      BlocConsumer<UserDetailsCubit, UserDetails>(
        listenWhen: (previous, current) =>
            previous.currentGroup != current.currentGroup,
        listener: (context, state) {},
        builder: (context, state) {
          switch (state.groupView) {
            case ProfileGroupViewState.noGroup:
              return const NoGroupStateView();
            case ProfileGroupViewState.group:
              return GroupStateView(groupUuid: state.currentGroup);
          }
        },
      );
}
