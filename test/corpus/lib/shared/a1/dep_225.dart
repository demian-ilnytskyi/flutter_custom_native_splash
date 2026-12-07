import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class NoGroupStateView extends StatefulWidget {
  const NoGroupStateView({super.key});

  @override
  State<NoGroupStateView> createState() => _NoGroupStateViewState();
}

class _NoGroupStateViewState extends State<NoGroupStateView> {
  bool _isDialogVisible = false;

  Future<void> _createNewGroup() async {
    final userDetailsCubit = context.read<UserDetailsCubit>();

    final result = await _openContactsPage(context);
    if (result == true) {
      await userDetailsCubit.getUserDetails();
    }
  }

  Future<bool?> _openContactsPage(BuildContext context) async {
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

  Future<void> _showInvitationDialog(GroupInvitationModel invitation) async {
    final groupManagementCubit = context.read<GroupManagementCubit>();
    final userDetailsCubit = context.read<UserDetailsCubit>();
    final editGroupCubit = context.read<EditGroupCubit>();
    context.read<DialogCubit>().showDialog(
          BlocProvider<EditGroupCubit>.value(
            value: editGroupCubit,
            child: GroupInviteDialog(
              groupManagementCubit: groupManagementCubit,
              userDetailsCubit: userDetailsCubit,
              invitation: invitation,
            ),
          ),
        );
  }

  void _handlePendingInvitations(List<GroupInvitationModel> invitations) {
    if (_isDialogVisible || invitations.isEmpty) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _isDialogVisible = true;
      _showInvitationDialog(invitations.first);
    });
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<GroupManagementCubit, GroupManagementState>(
        listenWhen: (previous, current) =>
            previous.pendingInvitations != current.pendingInvitations &&
            current.pendingInvitations.isNotEmpty,
        listener: (context, state) =>
            _handlePendingInvitations(state.pendingInvitations),
        child: Padding(
          padding: EdgeInsets.only(bottom: 88.h),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/a1_profile_page_61.svg',
                  width: 44.w,
                  height: 44.h,
                  colorFilter: const ColorFilter.mode(
                      AppColors.textPrimary, BlendMode.srcIn),
                ),
                SizedBox(
                  height: 8.h,
                ),
                Text(
                  'Haven pearl willow gol'.tr(),
                  style: AppTextStyles.bodyLMedium,
                  textAlign: TextAlign.center,
                ),
                Text(
                  'Foxtrot mike tango amber hav'.tr(),
                  style: AppTextStyles.bodySMedium
                      .copyWith(color: AppColors.textTertiary),
                  textAlign: TextAlign.center,
                ),
                SizedBox(
                  height: 32.h,
                ),
                PrimaryButton(
                  onTap: _createNewGroup,
                  buttonText: 'Delta kilo romeo yankee fern'.tr(),
                ),
                //   onTap: _createNewGroup,
              ],
            ),
          ),
        ),
      );
}
