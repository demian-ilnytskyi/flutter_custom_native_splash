import 'dep_625.dart';
import 'dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_symbols_icons/symbols.dart';

class EditProfileBody extends StatelessWidget {
  const EditProfileBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = context.customTheme;
    return CustomScrollView(
      physics: const ScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: BlocBuilder<ProfileBloc, ProfileState>(
            buildWhen: (previous, current) =>
                previous.formState != current.formState,
            builder: (context, state) {
              return SliverMainAxisGroup(
                slivers: [
                  SliverList.list(
                    children: [
                      SizedBox(
                        height: 12.h,
                      ),
                      Center(
                        child: IconButton(
                          onPressed: state.formState.saving
                              ? null
                              : () => context.read<ProfileBloc>().add(
                                    const ProfileEvent.imageUpdated(),
                                  ),
                          style: ButtonStyle(
                            padding:
                                WidgetStatePropertyAll(EdgeInsets.all(4.sp)),
                            backgroundColor: WidgetStatePropertyAll(
                              isDark ? theme.blackPrimary : theme.fieldFill,
                            ),
                          ),
                          icon: Stack(
                            alignment: AlignmentGeometry.topRight,
                            children: [
                              BlocSelector<UserWatcherBloc, UserWatcherState,
                                  String?>(
                                selector: (state) {
                                  return state.user.photo;
                                },
                                builder: (context, photo) {
                                  return BlocSelector<ProfileBloc, ProfileState,
                                      FilePickerItem?>(
                                    selector: (state) {
                                      return state.image.value;
                                    },
                                    builder: (context, file) {
                                      return AvatarWidget(
                                        imageUrl: photo,
                                        file: file,
                                        radius: 42.r,
                                      );
                                    },
                                  );
                                },
                              ),
                              CircleAvatar(
                                radius: 12.r,
                                backgroundColor:
                                    context.customTheme.secondary400,
                                child: Icon(
                                  Symbols.edit,
                                  size: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: context.customTheme.primary500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),
                      TextFieldWidget(
                        initValue: () => state.name.value,
                        onChanged: (String value) =>
                            context.read<ProfileBloc>().add(
                                  ProfileEvent.nameUpdated(
                                    value,
                                  ),
                                ),
                        error: (context) => state.name.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        hintText: context.l10n.enterYourFirstName,
                        keyboardType: TextInputType.name,
                        readOnly: state.formState.saving,
                        title: context.l10n.firstName,
                        prefixIcon: Icon(
                          Symbols.person,
                          size: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        fillColor: isDark ? theme.accentBG2 : null,
                      ),
                      SizedBox(height: 16.h),
                      TextFieldWidget(
                        initValue: () => state.surname.value,
                        onChanged: (String value) =>
                            context.read<ProfileBloc>().add(
                                  ProfileEvent.surnameUpdated(
                                    value,
                                  ),
                                ),
                        error: (context) => state.surname.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        hintText: context.l10n.enterYourLastName,
                        keyboardType: TextInputType.name,
                        title: context.l10n.lastName,
                        readOnly: state.formState.saving,
                        prefixIcon: Icon(
                          Symbols.person,
                          size: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        fillColor: isDark ? theme.accentBG2 : null,
                      ),
                      SizedBox(height: 16.h),
                      TextFieldWidget(
                        initValue: () => state.username.value,
                        error: (context) => state.username.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        hintText: context.l10n.chooseUsername,
                        keyboardType: TextInputType.name,
                        title: context.l10n.username,
                        readOnly: state.formState.saving,
                        prefixIcon: Icon(
                          Symbols.person,
                          size: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        onChanged: (String value) =>
                            context.read<ProfileBloc>().add(
                                  ProfileEvent.usernameUpdated(
                                    value,
                                  ),
                                ),
                        fillColor: isDark ? theme.accentBG2 : null,
                      ),
                      SizedBox(height: 16.h),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: 160.h),
                        child: TextFieldWidget(
                          initValue: () => state.autobiography.value,
                          onChanged: (String value) =>
                              context.read<ProfileBloc>().add(
                                    ProfileEvent.autobiographyUpdated(
                                      value,
                                    ),
                                  ),
                          error: (context) =>
                              state.autobiography.error.value(context),
                          hintText: context.l10n.enterYourAutobiography,
                          readOnly: state.formState.saving,
                          title: context.l10n.autobiography,
                          keyboardType: TextInputType.multiline,
                          minLines: 4,
                          maxLength: 150,
                          maxLines: 4,
                          fillColor: isDark ? theme.accentBG2 : null,
                        ),
                      ),
                    ],
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SendingTextWidget(
                          failure: state.failure,
                          sendingText: context.l10n.changesSendInProgress,
                          successText: state.formState == ProfileEnum.success
                              ? context.l10n.dataIsUpdatedSuccess
                              : context.l10n.dataUnmodified,
                          showSuccessText: state.formState ==
                                  ProfileEnum.success ||
                              state.formState == ProfileEnum.succesesUnmodified,
                          showSendingText:
                              state.formState == ProfileEnum.sendInProgress,
                        ),
                        SizedBox(
                          height: 16.h,
                        ),
                        AppButton(
                          isLoading: state.formState.saving,
                          text: context.l10n.save,
                          onPressed: () => context.read<ProfileBloc>().add(
                                const ProfileEvent.save(),
                              ),
                        ),
                        SizedBox(
                          height: 16.h,
                        ),
                        const FormBottomPaddingWidget(),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
