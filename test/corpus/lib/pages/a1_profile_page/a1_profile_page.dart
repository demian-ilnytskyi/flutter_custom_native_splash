import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a1/dep_94.dart';
import '../../shared/a1/dep_95.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_223.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.profileTabController,
  });

  final TabController profileTabController;

  static MaterialPageRoute<void> route({
    required TabController profileTabController,
  }) =>
      MaterialPageRoute(
        builder: (_) => ProfilePage(profileTabController: profileTabController),
      );

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider<UserDetailsCubit>.value(
            value: getIt<UserDetailsCubit>()..getUserDetails(),
          ),
          BlocProvider<EditProfileCubit>(
            create: (context) => EditProfileCubit(),
          ),
        ],
        child: _ProfilePageView(
          profileTabController: profileTabController,
        ),
      );
}

class _ProfilePageView extends StatelessWidget {
  const _ProfilePageView({
    required this.profileTabController,
  });

  final TabController profileTabController;

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: SafeArea(
          child: DefaultTabController(
            length: 4,
            child: Column(
              children: [
                Expanded(
                  child: ProfileGroupView(),
                ),
              ],
            ),
          ),
        ),
      );
}
