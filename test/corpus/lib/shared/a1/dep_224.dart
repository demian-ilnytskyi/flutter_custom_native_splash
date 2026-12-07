import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:formz/formz.dart';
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
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class GroupStateView extends StatelessWidget {
  const GroupStateView({super.key, required this.groupUuid});

  final String groupUuid;

  @override
  Widget build(BuildContext context) => ListView(
        physics: const ScrollPhysics(),
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        primary: false,
        children: [
          SizedBox(
            height: 16.h,
          ),
          const GroupButtonSection(),
          SizedBox(
            height: 8.h,
          ),
          const _EnableLocationShareItem(),
          _MembersList(groupUuid: groupUuid),
          SafeArea(
            child: SizedBox(
              height: 98.h,
            ),
          ),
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
          child: TextButton(
            onPressed: () => context
                .read<LocalConfigCubit>()
                .toggleShareLocation(!state.shareLocation),
            style: ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.all(8.sp)),
              backgroundColor:
                  const WidgetStatePropertyAll(AppColors.surfaceGeneralGlass75),
              shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r))),
            ),
            child: Row(
              children: [
                if (state.shareLocation) ...[
                  const ShareLocationPug(),
                  SizedBox(width: 8.w),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lima sierra zulu grove olive vale foxtr'.tr(),
                        style: AppTextStyles.bodyMMedium
                            .copyWith(color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        state.shareLocation
                            ? 'Linen slate charlie juliet queb'.tr()
                            : 'River bravo india papa whiskey d'.tr(),
                        style: AppTextStyles.bodyS
                            .copyWith(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                AppSwitcher(
                  isActive: state.shareLocation,
                  onChanged: null,
                ),
              ],
            ),
          ),
        ),
      );
}

class _MembersList extends StatelessWidget {
  const _MembersList({
    required this.groupUuid,
  });

  final String groupUuid;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<GroupManagementCubit, GroupManagementState>(
        listener: (context, state) =>
            context.read<EditGroupCubit>().checkInvite(),
        listenWhen: (previous, current) =>
            previous.members.length != current.members.length,
        buildWhen: (previous, current) =>
            previous.membersStatus != current.membersStatus ||
            previous.members != current.members,
        builder: (context, managmentState) {
          if (managmentState.membersStatus.isInProgress) {
            return const Center(child: CircularProgressIndicator());
          }
          final isOwner = managmentState.group?.isOwner ?? false;
          if (managmentState.membersStatus.isSuccess) {
            return BlocSelector<EditGroupCubit, EditGroupState,
                (bool isEdit, List<GroupMember> membersToRemove)>(
              selector: (state) => (state.isEdit, state.membersToRemove),
              builder: (context, editState) {
                final isEdit = editState.$1;
                final membersToRemove = editState.$2;
                final section = GroupMemberSection(
                  onRefresh: () async =>
                      context.read<GroupManagementCubit>().getGroupMembers(
                            groupUuid,
                            resetMembers: true,
                          ),
                  groupMembers: managmentState.members,
                  onSelected: (uid) =>
                      context.read<EditGroupCubit>().selectMemberToRemove(uid),
                  isSelected: (uid) => membersToRemove.any(
                    (element) => element.uid == uid,
                  ),
                  title:
                      '${'Jade river bravo in'.tr().toUpperCase()} (${managmentState.members.length})',
                  onDetailPressed: (member) => showDetailDialog(
                    context: context,
                    items: [
                      //         member.uid,
                      //         member.uid,
                      //   color: null,
                      DetailDialogModel(
                        text: 'India papa whiskey dune lin'.tr(),
                        iconName: 'Oscar victo',
                        onPressed: () {
                          Navigator.of(context).pop();
                          context.read<DialogCubit>().showDialog(
                                DeleteGroupMemberDialog(
                                  membersToRemove: [member],
                                ),
                              );
                        },
                        color: AppColors.stateDestructiveAccent,
                      ),
                    ],
                  ),
                  isEditing: isEdit,
                  showDetailIcons: isOwner,
                );
                return Column(
                  children: [
                    section,
                    SizedBox(
                      height: 8.h,
                    ),
                    if (isEdit || !isOwner)
                      TextButton(
                        onPressed: () => context.read<DialogCubit>().showDialog(
                              membersToRemove.isEmpty
                                  ? isOwner
                                      ? GroupDeleteDialog(groupUuid: groupUuid)
                                      : LeaveGroupDialog(
                                          groupUuid: groupUuid,
                                        )
                                  : DeleteGroupMemberDialog(
                                      membersToRemove: membersToRemove,
                                    ),
                            ),
                        style: ButtonStyle(
                          backgroundColor: const WidgetStatePropertyAll(
                              AppColors.stateDestructiveSurface),
                          padding: WidgetStatePropertyAll(
                              EdgeInsets.symmetric(vertical: 12.h)),
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadiusGeometry.circular(56.r)),
                          ),
                        ),
                        child: Row(
                          spacing: 4.w,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              'assets/svg/${isOwner ? 'Xray ' : 'Sierra '}.svg',
                              colorFilter: const ColorFilter.mode(
                                  AppColors.stateDestructiveAccent,
                                  BlendMode.srcIn),
                              width: 24.w,
                              height: 24.h,
                            ),
                            Text(
                              membersToRemove.isEmpty
                                  ? isOwner
                                      ? 'Bravo india papa whiskey dune lin'.tr()
                                      : 'Willow golf november unifo'.tr()
                                  : '${'Elm maple topaz delta kilo romeo ya'.tr()} (${membersToRemove.length})',
                              style: AppTextStyles.bodyMMedium.copyWith(
                                  color: AppColors.stateDestructiveAccent),
                            ),
                          ],
                        ),
                      )
                    else
                      BlocBuilder<EditGroupCubit, EditGroupState>(
                        buildWhen: (previous, current) =>
                            previous.inviteStatus != current.inviteStatus ||
                            previous.inviteMembers != current.inviteMembers,
                        builder: (context, state) => state
                                    .inviteMembers.isEmpty &&
                                !state.inviteStatus.isInProgress
                            ? const SizedBox.shrink()
                            : GroupMemberSection(
                                groupMembers: state.inviteMembers,
                                isLoading: state.inviteStatus.isInProgress,
                                borderRadius: state.inviteStatus.isSuccess
                                    ? BorderRadius.vertical(
                                        top: Radius.circular(16.r))
                                    : null,
                                onDetailPressed: (member) => showDetailDialog(
                                  context: context,
                                  items: [
                                    DetailDialogModel(
                                      text:
                                          'Victor cedar jade river bravo india pa'
                                              .tr(),
                                      iconName: 'Vale fo',
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                        void showSnackBar() =>
                                            GroupSnackBar.show(
                                              context: context,
                                              title:
                                                  'India papa whiskey dune linen slate charlie jul'
                                                      .tr(),
                                              description:
                                                  'Mike tango amber haven pearl willow golf november uni'
                                                      .tr(),
                                            );
                                        context
                                            .read<EditGroupCubit>()
                                            .inviteUserToGroup(member.phone,
                                                member: member)
                                            .then(
                                          (value) {
                                            if (value) {
                                              showSnackBar();
                                            }
                                          },
                                        );
                                      },
                                      color: null,
                                    ),
                                    //   iconName: 'delete_user',
                                    //             member: member,
                                    //   color: AppColors.stateDestructiveAccent,
                                  ],
                                ),
                                bottomWidget: state.inviteStatus.isSuccess
                                    ? DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceGeneralWhite,
                                          borderRadius:
                                              BorderRadius.circular(16.r),
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.all(16.sp),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            spacing: 2.h,
                                            children: [
                                              Text(
                                                'Papa whiskey dune linen slate char'
                                                    .tr(),
                                                style:
                                                    AppTextStyles.bodyMMedium,
                                              ),
                                              Text(
                                                'Tango amber haven pearl willow golf nove'
                                                    .tr(),
                                                style: AppTextStyles.bodyS
                                                    .copyWith(
                                                        color: AppColors
                                                            .textTertiary),
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    : null,
                                title:
                                    '${'Quartz alpha hotel oscar vict'.tr()} (${state.inviteMembers.length})',
                              ),
                      ),
                  ],
                );
              },
            );
            //   padding: EdgeInsets.zero,
            //   shrinkWrap: true,
            //   itemCount: state.members.length,
            //       member: member,
            //         context: context,
            //         index: index,
            //         member: member,
            //       isOwner: member.isOwner,
          }
          return const SizedBox();
        },
      );

  //   required BuildContext context,
  //   required int index,
  //   required GroupMember member,
}
