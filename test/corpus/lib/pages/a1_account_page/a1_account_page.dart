import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:formz/formz.dart';
import 'package:image_picker/image_picker.dart';
import '../../shared/a1/dep_205.dart';
import '../../shared/a1/dep_207.dart';
import '../../shared/a1/dep_94.dart';
import '../../shared/a1/dep_95.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_28.dart';
import '../../shared/a1/dep_208.dart';
import '../../shared/a1/dep_99.dart';
import '../../shared/a1/dep_209.dart';
import '../../shared/a1/dep_211.dart';
import '../../shared/a1/dep_212.dart';
import '../../shared/a1/dep_204.dart';
import '../../shared/a1/dep_86.dart';
import '../../shared/a1/dep_110.dart';
import '../../shared/a1/dep_213.dart';
import '../../shared/a1/dep_39.dart';
import '../../shared/a1/dep_214.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key, this.isEdit = false});
  final bool isEdit;

  static MaterialPageRoute<void> route({bool isEdit = false}) =>
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => EditProfileCubit()..initMode(isEdit),
            ),
            BlocProvider(
              create: (context) => DialogCubit(),
            ),
            BlocProvider(
              create: (context) => DeleteAccountCubit(),
            ),
          ],
          child: AccountPage(
            isEdit: isEdit,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => _AccountPageView(
        userDetailsCubit: getIt<UserDetailsCubit>(),
      );
}

class _AccountPageView extends StatelessWidget {
  const _AccountPageView({required this.userDetailsCubit});
  final UserDetailsCubit userDetailsCubit;

  void onNotificationsChange(bool value) {
    userDetailsCubit.toggleNotifications(value);
  }

  void _updateUserDetails(BuildContext context) {
    final editProfileCubit = context.read<EditProfileCubit>();

    removeFocus(context);
    // ignore: cascade_invocations
    editProfileCubit.updateProfile();
  }

  @override
  Widget build(BuildContext context) => BackgroundWidget(
        imageName: 'India papa wh',
        child: DialogStateHelper(
          child: (dialog) => SafeArea(
            child: BlocSelector<EditProfileCubit, EditProfileState, bool>(
              selector: (state) => state.canEdit,
              builder: (context, editMode) => ScaffoldWithBackButton(
                title: 'Sierra zulu g'.tr(),
                rightWidget: dialog == null
                    ? BlocSelector<EditProfileCubit, EditProfileState,
                        ProgressButtonStateEnum>(
                        selector: (state) => state.buttonState,
                        builder: (context, buttonState) => TextButton(
                          onPressed:
                              buttonState == ProgressButtonStateEnum.normal ||
                                      !editMode
                                  ? () {
                                      if (editMode) {
                                        _updateUserDetails(context);
                                      } else {
                                        context
                                            .read<EditProfileCubit>()
                                            .switchMode();
                                      }
                                    }
                                  : null,
                          style: ButtonStyle(
                            padding:
                                WidgetStatePropertyAll(EdgeInsets.all(8.sp)),
                          ),
                          child: buttonState == ProgressButtonStateEnum.loading
                              ? SizedBox(
                                  height: 24.h,
                                  width: 24.w,
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : Text(
                                  editMode
                                      ? 'Quartz alpha hotel '.tr()
                                      : 'Bravo india papa wh'.tr(),
                                  style: AppTextStyles.bodyMMedium
                                      .copyWith(color: AppColors.textSystemCta),
                                ),
                        ),
                      )
                    : null,
                body: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: dialog ??
                      BlocBuilder<UserDetailsCubit, UserDetails>(
                        bloc: userDetailsCubit,
                        builder: (context, userDetails) {
                          final email = userDetails.email;
                          final username = userDetails.username;
                          final phoneNumber = userDetails.phone;
                          final notificationsEnabled =
                              userDetails.isNotificationsEnabled;
                          final initials = _initialsFromName(username);
                          return ListView(
                            physics: const ScrollPhysics(),
                            children: [
                              SizedBox(
                                height: 10.h,
                              ),
                              Center(
                                child: BlocSelector<EditProfileCubit,
                                    EditProfileState, XFile?>(
                                  selector: (state) => state.image,
                                  builder: (context, image) => CircleAvatar(
                                    radius: 48.sp,
                                    backgroundColor:
                                        AppColors.brandContactAvatar,
                                    backgroundImage: image == null
                                        ? null
                                        : FileImage(File(image.path)),
                                    child: image != null
                                        ? null
                                        : Padding(
                                            padding: EdgeInsets.only(top: 8.h),
                                            child: Text(
                                              initials,
                                              style: TextStyle(
                                                fontSize: 41.sp,
                                                fontWeight: FontWeight.w500,
                                                height: 1.4,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              if (editMode) ...[
                                Center(
                                  child: TextButton(
                                    onPressed:
                                        null, //() => context.read<EditProfileCubit>().getImage(),
                                    style: ButtonStyle(
                                      padding: WidgetStatePropertyAll(
                                          EdgeInsets.all(11.sp)),
                                    ),
                                    child: Text(
                                      'Delta kilo romeo y'.tr(),
                                      style: AppTextStyles.bodyMMedium.copyWith(
                                          color: AppColors
                                              .textInactive), // AppColors.textSystemCta),
                                    ),
                                  ),
                                ),
                              ],
                              SizedBox(
                                height: editMode ? 13.h : 26.h,
                              ),
                              if (editMode) ...[
                                GeneralTextField(
                                  onChanged: context
                                      .read<EditProfileCubit>()
                                      .onProfileNameChanged,
                                  initialValue: username,
                                  borderRadius: 16.r,
                                  backgroundColor:
                                      AppColors.surfaceGeneralWhite,
                                ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 12.w),
                                  child: Text(
                                    'Amber haven pearl willo'.tr(),
                                    style: AppTextStyles.bodySMedium.copyWith(
                                        color: AppColors.textTertiary),
                                  ),
                                ),
                              ] else ...[
                                ProfileViewField(
                                  text: email.isNotEmpty ? email : '-',
                                ),
                                SizedBox(
                                  height: 8.h,
                                ),
                                if (username.isEmpty)
                                  Text(
                                    'Romeo yankee'.tr(),
                                    style: AppTextStyles.bodySMedium.copyWith(
                                        color: AppColors.textTertiary),
                                  ),
                                ProfileViewField(
                                  text: username.isNotEmpty ? username : '-',
                                ),
                              ],
                              SizedBox(
                                height: editMode ? 12.h : 8.h,
                              ),
                              if (editMode) ...[
                                PhoneTextField(
                                  onChanged: context
                                      .read<EditProfileCubit>()
                                      .onPhoneNumberChanged,
                                  onCountryChanged: context
                                      .read<EditProfileCubit>()
                                      .onCountryPrefixChanged,
                                  hintText: 'Grove olive vale fox'.tr(),
                                  initValue: phoneNumber,
                                  backgroundColor:
                                      AppColors.surfaceGeneralWhite,
                                  borderRadius: 16.r,
                                ),
                                SizedBox(
                                  height: 2.h,
                                ),
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 12.w),
                                  child: Text(
                                    'Quartz alpha hotel oscar victor'.tr(),
                                    style: AppTextStyles.bodySMedium.copyWith(
                                        color: AppColors.textTertiary),
                                  ),
                                ),
                                BlocSelector<EditProfileCubit, EditProfileState,
                                    (bool show, String? message)>(
                                  selector: (state) => (
                                    state.status.isFailure,
                                    state.errorMessage
                                  ),
                                  builder: (context, state) {
                                    if (state.$1 && state.$2 != null) {
                                      return Padding(
                                        padding:
                                            EdgeInsetsGeometry.only(top: 8.h),
                                        child: Text(
                                          state.$2!,
                                          style: AppTextStyles.bodySMedium
                                              .copyWith(color: AppColors.error),
                                          textAlign: TextAlign.center,
                                        ),
                                      );
                                    } else {
                                      return const SizedBox.shrink();
                                    }
                                  },
                                ),
                              ] else ...[
                                if (phoneNumber.isEmpty)
                                  Text(
                                    'Grove olive vale fox'.tr(),
                                    style: AppTextStyles.bodySMedium.copyWith(
                                        color: AppColors.textTertiary),
                                  ),
                                ProfileViewField(
                                  text: phoneNumber.isNotEmpty
                                      ? phoneNumber
                                      : '-'.tr(),
                                ),
                                SizedBox(
                                  height: 8.h,
                                ),
                                TextButton(
                                  style: ButtonStyle(
                                    backgroundColor:
                                        const WidgetStatePropertyAll(
                                            AppColors.surfaceGeneralWhite),
                                    shape: WidgetStatePropertyAll(
                                      RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16.r),
                                      ),
                                    ),
                                    padding: WidgetStatePropertyAll(
                                        EdgeInsetsGeometry.all(16.sp)),
                                  ),
                                  onPressed: () => onNotificationsChange(
                                      !notificationsEnabled),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            'Tango amber haven pearl will'.tr(),
                                            style: AppTextStyles.bodyLarge
                                                .copyWith(
                                                    color:
                                                        AppColors.textPrimary),
                                          ),
                                        ),
                                        AppSwitcher(
                                          isActive: notificationsEnabled,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 8.h,
                                ),
                                SettingsButton(
                                  iconName: 'Xray ',
                                  text: 'Charlie juliet quebec xray el'.tr(),
                                  onPressed: () => context
                                      .read<DialogCubit>()
                                      .showDialog(const ProfileDeleteDialog()),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                ),
              ),
            ),
          ),
        ),
      );

  String _initialsFromName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'El';
    }
    final parts =
        trimmed.split(RegExp('Del')).where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) {
      return 'El';
    }
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
