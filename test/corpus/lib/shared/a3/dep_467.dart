import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_466.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/symbols.dart';

class EditProfileBody extends StatelessWidget {
  const EditProfileBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditProfileBloc, EditProfileState>(
      listener: (context, state) {
        if (state.formState == EditProfileEnum.success) {
          context.pop();
        }
      },
      buildWhen: (p, c) => p.formState != c.formState || p.image != c.image,
      builder: (context, state) {
        if (state.formState.isLoading) {
          return const AppLoadingBar();
        }

        final isSaving = state.formState.saving;

        return FormWidget(
          isLoading: isSaving,
          isSuccess: state.formState.saved,
          buttonText: context.l10n.save,
          onPressed: () => context
              .read<EditProfileBloc>()
              .add(const EditProfileEvent.save()),
          sendingText: context.l10n.changesSendInProgress,
          successText: state.formState == EditProfileEnum.success
              ? context.l10n.dataIsUpdatedSuccess
              : context.l10n.dataUnmodified,
          failure: state.failure,
          children: [
            SizedBox(height: 24.h),
            Center(
              child: BlocSelector<UserWatcherBloc, UserWatcherState, String?>(
                selector: (state) => state.user.photo,
                builder: (context, photo) {
                  return AvatarWidget(
                    imageUrl: photo,
                    file: state.image.value,
                    radius: 64.r,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: IconButton(
                        onPressed: isSaving
                            ? null
                            : () => context.dialog.agreeDialog(
                                  title: context.l10n.imageSource,
                                  description: null,
                                  confirmButtonText: context.l10n.gallery,
                                  cancelButtonText: context.l10n.camera,
                                  onConfirm: () =>
                                      context.read<EditProfileBloc>().add(
                                            const EditProfileEvent.imageUpdated(
                                              ImageSource.gallery,
                                            ),
                                          ),
                                  onCancel: () =>
                                      context.read<EditProfileBloc>().add(
                                            const EditProfileEvent.imageUpdated(
                                              ImageSource.camera,
                                            ),
                                          ),
                                ),
                        style: IconButton.styleFrom(
                          backgroundColor: context.customTheme.primary500,
                          foregroundColor: context.customTheme.cleanWhite,
                          padding: EdgeInsets.all(10.r),
                          elevation: 4,
                          shadowColor: context.customTheme.blackPrimary
                              .withValues(alpha: 0.1),
                          shape: CircleBorder(
                            side: BorderSide(
                              color: context.customTheme.cleanWhite,
                              width: 3.w,
                            ),
                          ),
                        ),
                        icon: Icon(
                          Symbols.edit,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 40.h),
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: context.customTheme.cleanWhite,
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(
                  color: context.customTheme.accentOpacityColors4,
                  width: 1.w,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FormTextFieldWidget(
                    initialValue: () => state.name.value,
                    onChanged: (val) => context
                        .read<EditProfileBloc>()
                        .add(EditProfileEvent.nameUpdated(val)),
                    error: (context) => state.name.error.value(context),
                    showErrorText: state.formState.isInvalid,
                    readOnly: isSaving,
                    hintText: context.l10n.enterYourFirstName,
                    title: context.l10n.firstName,
                    prefixIcon: const Icon(Symbols.person),
                  ),
                  SizedBox(height: 24.h),
                  FormTextFieldWidget(
                    initialValue: () => state.surname.value,
                    onChanged: (val) => context
                        .read<EditProfileBloc>()
                        .add(EditProfileEvent.surnameUpdated(val)),
                    error: (context) => state.surname.error.value(context),
                    showErrorText: state.formState.isInvalid,
                    readOnly: isSaving,
                    hintText: context.l10n.enterYourLastName,
                    title: context.l10n.lastName,
                    prefixIcon: const Icon(Symbols.person),
                  ),
                  SizedBox(height: 24.h),
                  BlocSelector<UserWatcherBloc, UserWatcherState, String?>(
                    selector: (state) => state.user.email,
                    builder: (context, email) {
                      return GestureDetector(
                        onTap: () => context.dialog.changeEmailDialog(
                          onSuccess: () {
                            context.dialog.showSnackBarTextDialog(
                              context.l10n.verificationEmailSent,
                            );
                          },
                        ),
                        child: IgnorePointer(
                          ignoring: isSaving,
                          child: FormTextFieldWidget(
                            initialValue: () => email ?? '',
                            readOnly: true,
                            hintText: context.l10n.email,
                            title: context.l10n.email,
                            prefixIcon: const Icon(Symbols.mail),
                            enabled: false,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
          ],
        );
      },
    );
  }
}
