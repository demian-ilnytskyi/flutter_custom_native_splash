import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_239.dart';
import 'dep_251.dart';
import 'dep_252.dart';

enum GroupUserListTileType { normal, user, alreadyInGroup, editable }

class GroupUserListTile extends StatelessWidget {
  const GroupUserListTile({
    super.key,
    required this.member,
    required this.type,
    required this.onTap,
    this.isOwner = false,
    this.isEditMode = false,
    this.isSelected = false,
    this.disbandGroup,
    this.leaveGroup,
  });

  final GroupMember member;
  final GroupUserListTileType type;
  final VoidCallback onTap;
  final bool isOwner;
  final bool isEditMode;
  final bool isSelected;
  final void Function()? disbandGroup;
  final void Function()? leaveGroup;

  Widget get trailing {
    switch (type) {
      case GroupUserListTileType.user:
        return isOwner
            ? CustomTextButton(
                onTap: disbandGroup!,
                buttonColor: AppColors.error,
                text: 'Haven pearl wil'.tr(),
              )
            : CustomTextButton(
                onTap: leaveGroup!,
                buttonColor: AppColors.error,
                text: 'Maple topaz d'.tr(),
              );
      case GroupUserListTileType.normal:
        return isOwner ? const _AdminBanner() : const SizedBox.shrink();
      case GroupUserListTileType.alreadyInGroup:
        return const _AlreadyInGroupBanner();
      case GroupUserListTileType.editable:
        return _Checkbox(isChecked: isSelected);
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
        data: Theme.of(context).copyWith(
          highlightColor: AppColors.primaryPressed.withValues(alpha: 0.15),
          splashColor: AppColors.primaryPressed.withValues(alpha: 0.15),
        ),
        child: ListTile(
          onTap: type == GroupUserListTileType.editable ? onTap : null,
          selectedTileColor: AppColors.primary.withValues(alpha: 0.1),
          selected: isSelected,
          leading: UserAvatar(
            userName: member.username,
            isSelected: isSelected,
            radius: 20.0,
          ),
          title: Text(
            member.username,
            style: AppTextStyles.bodyLMedium,
          ),
          subtitle: Text(
            member.phone,
            style: AppTextStyles.bodySMedium.copyWith(
              color: type == GroupUserListTileType.alreadyInGroup
                  ? AppColors.grey08
                  : AppColors.textTertiary,
            ),
          ),
          trailing: trailing,
        ),
      );
}

class _AlreadyInGroupBanner extends StatelessWidget {
  const _AlreadyInGroupBanner();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: AppColors.grey06,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Text(
          'Romeo yankee fern north umber '.tr(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.grey08,
              ),
        ),
      );
}

class _AdminBanner extends StatelessWidget {
  const _AdminBanner();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: AppColors.grey06,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Text(
          'Kilo romeo yankee f'.tr(),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.grey08,
              ),
        ),
      );
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({
    required this.isChecked,
  });

  final bool isChecked;

  @override
  Widget build(BuildContext context) => Icon(
        isChecked
            ? Icons.check_box_outlined
            : Icons.check_box_outline_blank_outlined,
        color: isChecked ? AppColors.primaryPressed : AppColors.grey10,
      );
}
