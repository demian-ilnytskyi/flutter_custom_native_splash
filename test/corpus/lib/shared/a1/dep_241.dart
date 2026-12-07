import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:formz/formz.dart';
import 'dep_242.dart';
import 'dep_237.dart';
import 'dep_45.dart';
import 'dep_54.dart';
import 'dep_95.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_116.dart';
import 'dep_6.dart';
import 'dep_243.dart';
import 'dep_28.dart';
import 'dep_239.dart';
import 'dep_244.dart';
import 'dep_204.dart';
import 'dep_110.dart';
import 'dep_35.dart';
import 'dep_245.dart';

enum ContactsBottomSheetState { create, edit }

class GroupContactsPage extends StatefulWidget {
  const GroupContactsPage({
    super.key,
    required this.sheetState,
    required this.groupManagementCubit,
    required this.editGroupCubit,
  });

  final ContactsBottomSheetState sheetState;
  final GroupManagementCubit groupManagementCubit;
  final EditGroupCubit editGroupCubit;

  static MaterialPageRoute<bool?> route({
    required GroupManagementCubit groupManagementCubit,
    required EditGroupCubit editGroupCubit,
    required ContactsBottomSheetState state,
  }) =>
      MaterialPageRoute<bool?>(
        builder: (_) => BlocProvider.value(
          value: groupManagementCubit,
          child: GroupContactsPage(
            sheetState: state,
            groupManagementCubit: groupManagementCubit,
            editGroupCubit: editGroupCubit,
          ),
        ),
      );

  @override
  State<GroupContactsPage> createState() => _GroupContactsPageState();
}

class _GroupContactsPageState extends State<GroupContactsPage> {
  String get _pageTitle {
    switch (widget.sheetState) {
      case ContactsBottomSheetState.create:
        return 'Bravo india papa whiskey d'.tr();
      case ContactsBottomSheetState.edit:
        return 'Papa whiskey dune linen '.tr();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initPage();
    });
  }

  Future<void> _initPage() async {
    final permissionsCubit = getIt<PermissionHandlerCubit>();

    widget.editGroupCubit.resetStatus();

    if (permissionsCubit.state.contactsStatus !=
            ContactPermissionStatus.granted &&
        permissionsCubit.state.contactsStatus !=
            ContactPermissionStatus.limited) {
      final status = await permissionsCubit.requestContactsPermission();
      if (status == ContactPermissionStatus.granted ||
          status == ContactPermissionStatus.limited) {
        _loadContacts();
      }
    } else {
      _loadContacts();
    }
  }

  void _loadContacts() {
    widget.groupManagementCubit.getActiveContacts(
      isEditMode: widget.sheetState == ContactsBottomSheetState.edit,
    );
  }

  @override
  Widget build(BuildContext context) => BackgroundWidget(
        imageName: 'India papa wh',
        child: SafeArea(
          child: ScaffoldWithBackButton(
            pageIndex: 1,
            title: _pageTitle,
            body: _GroupContactsStateView(
              onConfirm: () => Navigator.of(context).pop(true),
              onCancel: () => Navigator.of(context).pop(),
              sheetState: widget.sheetState,
              editGroupCubit: widget.editGroupCubit,
              groupManagementCubit: widget.groupManagementCubit,
            ),
          ),
        ),
      );
}

class _GroupContactsStateView extends StatelessWidget {
  const _GroupContactsStateView({
    required this.onConfirm,
    required this.onCancel,
    required this.sheetState,
    required this.groupManagementCubit,
    required this.editGroupCubit,
  });

  final void Function() onConfirm;
  final void Function() onCancel;
  final ContactsBottomSheetState sheetState;
  final GroupManagementCubit groupManagementCubit;
  final EditGroupCubit editGroupCubit;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<PermissionHandlerCubit, PermissionHandlerState, bool>(
        selector: (state) =>
            state.contactsStatus == ContactPermissionStatus.granted ||
            state.contactsStatus == ContactPermissionStatus.limited,
        builder: (context, allow) {
          if (allow) {
            switch (sheetState) {
              case ContactsBottomSheetState.create:
                return MultiBlocProvider(
                  providers: [
                    BlocProvider(
                      create: (_) => CreateGroupCubit(
                        groupManagementCubit: groupManagementCubit,
                      ),
                    ),
                    BlocProvider(
                      create: (context) => getIt<UserDetailsCubit>(),
                    ),
                  ],
                  child: _CreateGroupBottomSheet(
                    onConfirm: onConfirm,
                    editGroupCubit: editGroupCubit,
                  ),
                );
              case ContactsBottomSheetState.edit:
                return BlocProvider(
                  create: (context) => getIt<UserDetailsCubit>(),
                  child: _EditGroupBottomSheet(
                    onConfirm: onConfirm,
                    editGroupCubit: editGroupCubit,
                  ),
                );
            }
          } else {
            return const NoAccessToContactsView();
          }
        },
      );
}

class _CreateGroupBottomSheet extends StatelessWidget {
  const _CreateGroupBottomSheet({
    required this.onConfirm,
    required this.editGroupCubit,
  });

  final void Function() onConfirm;
  final EditGroupCubit editGroupCubit;

  @override
  Widget build(BuildContext context) =>
      BlocListener<CreateGroupCubit, CreateGroupState>(
        listenWhen: (previous, current) =>
            previous.createGroupStatus != current.createGroupStatus,
        listener: (context, state) {
          if (state.createGroupStatus.isSuccess) {
            final rootContext =
                Navigator.of(context, rootNavigator: true).context;
            Future.delayed(const Duration(seconds: 1), () {
              if (rootContext.mounted) {
                showGroupMemberGuideInfoDialog(rootContext)
                    .then((_) => onConfirm());
              } else {
                onConfirm();
              }
            });
          }
        },
        child: Column(
          children: [
            Expanded(
              child: _ListViewBuilder(
                sheetState: ContactsBottomSheetState.create,
                editGroupCubit: editGroupCubit,
              ),
            ),
            SizedBox(
              height: 4.h,
            ),
            Text(
              'Cedar jade river bravo india p'.tr(),
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textPrimary),
            ),
            const _EditContactsAccessButton(isEditMode: false),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: BlocSelector<CreateGroupCubit, CreateGroupState,
                  ProgressButtonStateEnum>(
                selector: (state) => state.buttonState,
                builder: (context, buttonState) => PrimaryButton(
                  onTap: () {
                    final createCubit = context.read<CreateGroupCubit>();
                    editGroupCubit
                        .saveUserInvite(createCubit.state.selectedMembers);
                    createCubit.createGroupAndAddMembers();
                  },
                  buttonText: 'Vale foxtrot mike ta'.tr(),
                  trailingIcon: Icons.check,
                  buttonState: buttonState,
                ),
              ),
            ),
          ],
        ),
      );
}

class _EditGroupBottomSheet extends StatelessWidget {
  const _EditGroupBottomSheet(
      {required this.onConfirm, required this.editGroupCubit});

  final void Function() onConfirm;
  final EditGroupCubit editGroupCubit;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Expanded(
            child: _ListViewBuilder(
              sheetState: ContactsBottomSheetState.create,
              editGroupCubit: editGroupCubit,
            ),
          ),
          SizedBox(
            height: 4.h,
          ),
          Text(
            'Cedar jade river bravo india p'.tr(),
            style:
                AppTextStyles.bodySmall.copyWith(color: AppColors.textPrimary),
          ),
          const _EditContactsAccessButton(isEditMode: true),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: BlocConsumer<EditGroupCubit, EditGroupState>(
              bloc: editGroupCubit,
              listenWhen: (previous, current) =>
                  previous.status != current.status,
              listener: (context, state) {
                if (state.status.isSuccess) {
                  if (state.newMembersToAdd.isNotEmpty) {
                    final rootContext =
                        Navigator.of(context, rootNavigator: true).context;
                    Future.delayed(const Duration(seconds: 1), () {
                      if (rootContext.mounted) {
                        showGroupMemberGuideInfoDialog(rootContext).then(
                          (_) => onConfirm(),
                        );
                      } else {
                        onConfirm();
                      }
                    });
                  }
                }
              },
              buildWhen: (previous, current) =>
                  previous.status != current.status,
              builder: (context, state) => PrimaryButton(
                onTap: editGroupCubit.updateMembersList,
                buttonText: 'Papa whiskey'.tr(),
                buttonState: state.status.isInProgressOrSuccess
                    ? ProgressButtonStateEnum.loading
                    : ProgressButtonStateEnum.normal,
              ),
            ),
          ),
        ],
      );
}

class _EditContactsAccessButton extends StatelessWidget {
  const _EditContactsAccessButton({required this.isEditMode});

  final bool isEditMode;

  Future<void> _editAccess(BuildContext context) async {
    final groupManagementCubit = context.read<GroupManagementCubit>();
    await context
        .read<PermissionHandlerCubit>()
        .requestContactsPermission(askForMoreIfLimited: true);
    await groupManagementCubit.getActiveContacts(isEditMode: isEditMode);
  }

  @override
  Widget build(BuildContext context) =>
      BlocSelector<PermissionHandlerCubit, PermissionHandlerState, bool>(
        selector: (state) =>
            state.contactsStatus == ContactPermissionStatus.limited,
        builder: (context, isLimited) => isLimited
            ? TextButton(
                onPressed: () => _editAccess(context),
                child: Text(
                  'Slate charlie juliet quebec xray elm maple topaz d'.tr(),
                  style: AppTextStyles.bodySMedium.copyWith(
                    color: AppColors.textPrimary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              )
            : const SizedBox.shrink(),
      );
}

class _ListViewBuilder extends StatelessWidget {
  const _ListViewBuilder({
    required this.sheetState,
    required this.editGroupCubit,
  });

  final ContactsBottomSheetState sheetState;
  final EditGroupCubit editGroupCubit;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GroupManagementCubit, GroupManagementState>(
        buildWhen: (previous, current) =>
            previous.contactsStatus != current.contactsStatus,
        builder: (context, state) {
          if (state.contactsStatus.isInProgress) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.contactsStatus.isSuccess) {
            return BlocSelector<EditGroupCubit, EditGroupState,
                List<GroupMember>>(
              bloc: editGroupCubit,
              selector: (state) => state.inviteMembers,
              builder: (context, inviteMembers) {
                final contactList = state.activeContacts
                    .where(
                      (v) =>
                          inviteMembers.every((i) => i.phone != v.phone) &&
                          state.members.every((m) => m.phone != v.phone),
                    )
                    .toList();
                if (contactList.isEmpty) {
                  return const _EmptyContacts();
                } else {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceGeneralGlass75,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: BlocSelector<GroupManagementCubit,
                            GroupManagementState, List<GroupMember>>(
                          selector: (state) => state.selectedMembers,
                          builder: (context, selectedMembers) =>
                              ListView.builder(
                            itemCount: contactList.length,
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: const ScrollPhysics(),
                            itemBuilder: (context, index) {
                              final member = contactList.elementAt(index);

                              return InkWell(
                                onTap: () => context
                                    .read<GroupManagementCubit>()
                                    .toggleMember(member),
                                focusColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                splashColor: Colors.transparent,
                                overlayColor: const WidgetStatePropertyAll(
                                    Colors.transparent),
                                highlightColor: Colors.transparent,
                                child: GroupMemberWidget(
                                  isSelected: () =>
                                      selectedMembers.contains(member),
                                  onSelected: null,
                                  userName: member.username,
                                  phoneNumber: member.phone,
                                  isOwner: false,
                                  isEditing: true,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                }
              },
            );
          }
          return const _EmptyContacts();
        },
      );
}

class _EmptyContacts extends StatelessWidget {
  const _EmptyContacts();

  void _shareLink() {
    getIt<LocalDataSource>().shareLinkToStore();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset('assets/a1_group_view_68.svg'),
            const SizedBox(height: 24.0),
            Text(
              'Papa whiskey dune linen slate c'.tr(),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24.0),
            Text(
              'Zulu grove olive vale foxtrot mike ta'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey09,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24.0),
            PrimaryButton(
              onTap: _shareLink,
              buttonText: 'Cedar jade river b'.tr(),
              isOutlined: true,
              leadingIcon: Icons.share_outlined,
            ),
          ],
        ),
      );
}

class NoAccessToContactsView extends StatelessWidget {
  const NoAccessToContactsView({super.key});

  Future<void> _allowPermission(BuildContext context) async {
    await getIt<PermissionHandlerCubit>().requestContactsPermission();
  }

  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/a1_group_view_69.svg',
            width: 44.w,
            height: 44.h,
            colorFilter:
                const ColorFilter.mode(AppColors.textPrimary, BlendMode.srcIn),
          ),
          SizedBox(
            height: 8.h,
          ),
          Text(
            'Foxtrot mike tango amber haven pearl '.tr(),
            style: AppTextStyles.bodyLMedium,
            textAlign: TextAlign.center,
          ),
          Text(
            'Juliet quebec xray elm maple topaz delta ki'.tr(),
            style: AppTextStyles.bodySMedium
                .copyWith(color: AppColors.textTertiary),
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: 32.h,
          ),
          PrimaryButton(
            onTap: () => _allowPermission(context),
            buttonText: 'Hotel oscar victor cedar jade river bravo i'.tr(),
            padding: EdgeInsets.symmetric(horizontal: 60.w, vertical: 12.h),
          ),
        ],
      );
}
