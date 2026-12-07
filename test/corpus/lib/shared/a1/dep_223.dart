import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_189.dart';
import 'dep_95.dart';
import 'dep_99.dart';
import 'dep_224.dart';
import 'dep_225.dart';

class ProfileGroupView extends StatefulWidget {
  const ProfileGroupView({super.key});

  @override
  State<ProfileGroupView> createState() => _ProfileGroupViewState();
}

class _ProfileGroupViewState extends State<ProfileGroupView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final hasGroup =
            context.read<UserDetailsCubit>().state.currentGroup.isNotEmpty;
        context.read<AnalyticsCubit>().groupTabViewed(hasGroup: hasGroup);
      }
    });
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<UserDetailsCubit, UserDetails>(
        listenWhen: (previous, current) =>
            previous.currentGroup != current.currentGroup,
        listener: (context, state) {},
        builder: (context, state) {
          switch (state.groupView) {
            case ProfileGroupViewState.noGroup:
              return Padding(
                padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
                child: const NoGroupStateView(),
              );
            case ProfileGroupViewState.group:
              return GroupStateView(groupUuid: state.currentGroup);
          }
        },
      );
}
