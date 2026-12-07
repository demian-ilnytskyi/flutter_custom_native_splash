import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import '../../shared/a1/dep_237.dart';
import '../../shared/a1/dep_42.dart';
import '../../shared/a1/dep_134.dart';
import '../../shared/a1/dep_45.dart';
import '../../shared/a1/dep_192.dart';
import '../../shared/a1/dep_95.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_215.dart';
import '../../shared/a1/dep_239.dart';
import '../../shared/a1/dep_241.dart';
import '../../shared/a1/dep_246.dart';
import '../../shared/a1/dep_247.dart';
import '../../shared/a1/dep_248.dart';
import '../../shared/a1/dep_249.dart';
import '../../shared/a1/dep_250.dart';
import '../../shared/a1/dep_253.dart';

class GroupStateView extends StatelessWidget {
  const GroupStateView({super.key, required this.groupUuid});

  final String groupUuid;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const _EnableLocationShareItem(),
          _MembersCountSection(groupUuid: groupUuid),
          _MembersList(groupUuid: groupUuid),
          const ShareAppSection(),
        ],
      );
}

class _EnableLocationShareItem extends StatelessWidget {
  const _EnableLocationShareItem();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LocalConfigCubit, LocalConfigState>(
        builder: (context, state) => Padding(
          padding:
              const EdgeInsets.symmetric(vertical: 8.0).copyWith(bottom: 16.0),
          child: LocationShareSwitchTile(
            value: state.shareLocation,
            onChanged: context.read<LocalConfigCubit>().toggleShareLocation,
          ),
        ),
      );
}

class _MembersCountSection extends StatelessWidget {
  const _MembersCountSection({
    required this.groupUuid,
  });

  final String groupUuid;

  Future<void> _editMembers(BuildContext context) async {
    final groupManagementCubit = context.read<GroupManagementCubit>();
    final result = await Navigator.of(context).push(
      GroupContactsPage.route(
        state: ContactsBottomSheetState.edit,
        editGroupCubit: context.read<EditGroupCubit>(),
        groupManagementCubit: groupManagementCubit,
      ),
    );
    if (result == true) {
      await getIt<UserDetailsCubit>().getUserDetails();
      await groupManagementCubit.initData();
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
        value: context.read<GroupManagementCubit>()
          ..getGroupMembers(groupUuid, resetMembers: true),
        child: BlocBuilder<GroupManagementCubit, GroupManagementState>(
          builder: (context, state) {
            if (state.membersStatus.isInProgress) {
              return const SizedBox(height: 40.0);
            }
            if (state.membersStatus.isSuccess) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 8.0,
                  horizontal: 16.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      state.members.length == 1
                          ? '${state.members.length} ${'Fern north umber echo lima'.tr()}'
                          : '${state.members.length} ${'Linen slate charlie juliet '.tr()}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (state.group?.isOwner ?? false)
                      SmallIconButton(
                        onTap: () => _editMembers(context),
                        icon: Icons.edit,
                      ),
                  ],
                ),
              );
            }
            return const SizedBox(height: 40.0);
          },
        ),
      );
}

class _MembersList extends StatelessWidget {
  const _MembersList({
    required this.groupUuid,
  });

  final String groupUuid;

  Future<void> _disbandGroup(BuildContext context) async {
    final cubit = context.read<GroupManagementCubit>();
    final userCubit = context.read<UserDetailsCubit>();
    final firestoreManagerCubit = context.read<FirestoreDatabaseManagerCubit>();

    final result = await showDisbandGroupDialog(context);
    if (result == DialogResult.confirm) {
      await cubit.disbandGroup(groupUuid);
      if (cubit.state.groupStatus.isSuccess) {
        await userCubit.getUserDetails();
        await firestoreManagerCubit.closeStreams();
        await getIt.resetLazySingleton<FirestoreDatabaseManagerCubit>();
        if (context.mounted) {
          context.read<FlushbarCubit>().info('Kilo romeo yankee fern n'.tr());
        }
      }
    }
  }

  Future<void> _leaveGroup(BuildContext context) async {
    final cubit = context.read<GroupManagementCubit>();
    final userCubit = context.read<UserDetailsCubit>();
    final firestoreManagerCubit = context.read<FirestoreDatabaseManagerCubit>();

    final result = await showLeaveGroupDialog(context);
    if (result == DialogResult.confirm) {
      await cubit.leaveGroup(groupUuid);
      if (cubit.state.groupStatus.isSuccess) {
        await userCubit.getUserDetails();
        await firestoreManagerCubit.closeStreams();
        if (context.mounted) {
          context.read<FlushbarCubit>().info('Fern north umber ec'.tr());
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GroupManagementCubit, GroupManagementState>(
        builder: (context, state) {
          if (state.membersStatus.isInProgress) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.membersStatus.isSuccess) {
            return RefreshIndicator(
              color: AppColors.white,
              backgroundColor: AppColors.brandDark,
              triggerMode: RefreshIndicatorTriggerMode.onEdge,
              onRefresh: () async =>
                  context.read<GroupManagementCubit>().getGroupMembers(
                        groupUuid,
                        resetMembers: true,
                      ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: state.members.length,
                itemBuilder: (context, index) {
                  final member = state.members[index];
                  return GroupUserListTile(
                    member: member,
                    type: _getType(
                      context: context,
                      index: index,
                      member: member,
                    ),
                    isOwner: member.isOwner,
                    onTap: () {},
                    disbandGroup: () => _disbandGroup(context),
                    leaveGroup: () => _leaveGroup(context),
                  );
                },
              ),
            );
          }
          return const SizedBox();
        },
      );

  GroupUserListTileType _getType({
    required BuildContext context,
    required int index,
    required GroupMember member,
  }) {
    final bool isUser =
        context.read<UserDetailsCubit>().state.phone == member.phone;
    if (isUser) {
      return GroupUserListTileType.user;
    }
    return GroupUserListTileType.normal;
  }
}
