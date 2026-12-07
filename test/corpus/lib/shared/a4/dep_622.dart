import 'dart:io';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

class AddEditCardBottomSheet extends StatelessWidget {
  const AddEditCardBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<EditDeckBloc>()
      ..add(const EditDeckEvent.formReset());

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const AddEditCardBottomSheet(),
      ),
    );
  }

  static Future<void> showForEdit(
    BuildContext context, {
    required DeckManualCard card,
  }) {
    final bloc = context.read<EditDeckBloc>()
      ..add(EditDeckEvent.editStarted(card));

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const AddEditCardBottomSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return BlocConsumer<EditDeckBloc, EditDeckState>(
      listenWhen: (prev, curr) =>
          curr.status == EditDeckStatus.cardAdded ||
          (curr.failure != null && prev.failure != curr.failure),
      listener: (context, state) {
        if (state.failure != null) {
          context.dialog.showErrorDialog(error: state.failure);
          context.read<EditDeckBloc>().add(const EditDeckEvent.clearFailure());
          return;
        }
        if (state.status == EditDeckStatus.cardAdded) {
          Navigator.of(context).maybePop();
        }
      },
      builder: (context, state) {
        final bloc = context.read<EditDeckBloc>();
        final isImageType = state.inputType == ManualCardInputType.image;
        final isFrontUploading =
            state.frontImage?.status == TempFileStatus.uploading;
        final isBackUploading =
            state.backImage?.status == TempFileStatus.uploading;
        final isUploading = isFrontUploading || isBackUploading;
        final isSaveEnabled = !isUploading;
        final showError = state.status == EditDeckStatus.failure;
        final isFrontMissing = isImageType &&
            state.frontImage == null &&
            (state.existingFrontImageUrl?.isEmpty ?? true);
        final isEditing = state.editingCardId != null;

        return Container(
          width: 375.w,
          constraints: BoxConstraints(
            maxHeight:
                state.inputType == ManualCardInputType.text ? 606.h : 474.h,
          ),
          margin: EdgeInsets.only(bottom: bottomInset),
          decoration: BoxDecoration(
            color: theme.modalBackground,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(KSize.kPixel20.r),
            ),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: KPadding.kPaddingSize16.w,
              vertical: KPadding.kPaddingSize16.h,
            ),
            // padding: EdgeInsets.only(
            //   left: KPadding.kPaddingSize16.w,
            //   right: KPadding.kPaddingSize16.w,
            //   bottom: KPadding.kPaddingSize16.h,
            // ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: KPadding.kPaddingSize12.h),
                Center(
                  child: Container(
                    width: KSize.kPixel40.w,
                    height: KSize.kPixel4.h,
                    decoration: BoxDecoration(
                      color: isDark
                          ? theme.accentOpacityColors12
                          : theme.textText1Inverse,
                      borderRadius: BorderRadius.circular(99.r),
                    ),
                  ),
                ),
                SizedBox(height: 13.h),
                // SizedBox(height: KPadding.kPaddingSize4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(width: KSize.kPixel40.w),
                    // SizedBox(width: KSize.kPixel48.w),
                    Text(
                      isEditing ? context.l10n.editCard : context.l10n.addCard,
                      style: AppTextStyle.bodySemi20.copyWith(
                        color: isDark ? theme.accentWhite : theme.blackPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: isEditing
                          ? () => bloc.add(
                                EditDeckEvent.manualDeleteCard(
                                  state.editingCardId!,
                                ),
                              )
                          : () {
                              if (context.canPop()) context.pop();
                            },
                      style: isDark
                          ? ButtonStyle(
                              backgroundColor: WidgetStatePropertyAll(
                                theme.accentBG2,
                              ),
                              padding: WidgetStatePropertyAll(
                                EdgeInsets.all(16.w),
                              ),
                              // fixedSize: WidgetStatePropertyAll(
                              //   Size(KSize.kPixel48.w, KSize.kPixel48.w),
                              // ),
                              // padding: const WidgetStatePropertyAll(
                              //   EdgeInsets.zero,
                              // ),
                              // shape: WidgetStatePropertyAll(
                              //   RoundedRectangleBorder(
                              //     borderRadius:
                              // ignore: lines_longer_than_80_chars
                              //         BorderRadius.circular(KSize.kRadius16.r),
                              //   ),
                              // ),
                            )
                          : null,
                      icon: Icon(
                        isEditing ? Symbols.delete_sharp : Symbols.close,
                        color: isDark ? theme.accentWhite : theme.blackPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: KSize.kPixel16.h),
                // SizedBox(height: KSize.kPixel32.h),
                ManualCardInputToggle(
                  inputType: state.inputType,
                  onChanged: (type) {
                    final hasText = state.frontInput.value.isNotEmpty ||
                        state.backInput.value.isNotEmpty;
                    final hasNewImages =
                        state.frontImage != null || state.backImage != null;
                    final hasExistingImages =
                        state.existingFrontImageUrl != null ||
                            state.existingBackImageUrl != null;

                    if (type == ManualCardInputType.image && hasText) {
                      _confirmAndResetText(
                        context,
                        bloc,
                        () => bloc.add(EditDeckEvent.inputTypeChanged(type)),
                      );
                    } else if (type == ManualCardInputType.text &&
                        (hasNewImages || (!isEditing && hasExistingImages))) {
                      _confirmAndResetImages(
                        context,
                        bloc,
                        () => bloc.add(EditDeckEvent.inputTypeChanged(type)),
                      );
                    } else {
                      bloc.add(EditDeckEvent.inputTypeChanged(type));
                    }
                  },
                ),
                SizedBox(height: KSize.kPixel20.h),
                if (state.inputType == ManualCardInputType.text) ...[
                  _FrontField(
                    frontInput: state.frontInput,
                    showError: showError,
                    onChanged: (val) =>
                        bloc.add(EditDeckEvent.frontChanged(val)),
                  ),
                  SizedBox(height: KPadding.kPaddingSize16.h),
                  _BackField(
                    backInput: state.backInput,
                    showError: showError,
                    onChanged: (val) =>
                        bloc.add(EditDeckEvent.backChanged(val)),
                  ),
                ] else ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            left: KPadding.kPaddingSize16.w,
                            right: KSize.kPixel6.w,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.front,
                                style: AppTextStyle.bodyMedium14.copyWith(
                                  color: isDark
                                      ? theme.accentWhite
                                      : theme.blackPrimary,
                                ),
                              ),
                              SizedBox(height: KPadding.kPaddingSize4.h),
                              _ImagePickerSlot(
                                theme: theme,
                                isInvalid: showError && isFrontMissing,
                                image: state.frontImage,
                                existingUrl: state.existingFrontImageUrl,
                                onPick: () => bloc.add(
                                  const EditDeckEvent.frontImagePicked(),
                                ),
                                onRemove: () => bloc.add(
                                  const EditDeckEvent.frontImageRemoved(),
                                ),
                              ),
                              if (showError && isFrontMissing) ...[
                                SizedBox(height: 4.h),
                                Text(
                                  context.l10n.fieldCannotBeEmpty,
                                  style: AppTextStyle.bodyRegular12.copyWith(
                                    color: theme.semanticError300,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                              left: KSize.kPixel6.w,
                            right: KPadding.kPaddingSize16.w,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${context.l10n.back} ${context.l10n.optional}',
                                style: AppTextStyle.bodyMedium14.copyWith(
                                  color: isDark
                                      ? theme.accentWhite
                                      : theme.blackPrimary,
                                ),
                              ),
                              SizedBox(height: KPadding.kPaddingSize4.h),
                              _ImagePickerSlot(
                                theme: theme,
                                image: state.backImage,
                                existingUrl: state.existingBackImageUrl,
                                onPick: () => bloc
                                    .add(const EditDeckEvent.backImagePicked()),
                                onRemove: () => bloc.add(
                                  const EditDeckEvent.backImageRemoved(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                SizedBox(height: KSize.kPixel20.h),
                _buildSaveButton(
                  context: context,
                  bloc: bloc,
                  isEnabled: isSaveEnabled,
                ),
                SizedBox(height: KPadding.kPaddingSize8.h),
                const FormBottomPaddingWidget(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSaveButton({
    required BuildContext context,
    required EditDeckBloc bloc,
    required bool isEnabled,
  }) {
    final theme = context.customTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    void onSave() => bloc.add(const EditDeckEvent.saveCard());

    if (isDark) {
      return AppButton(
        text: context.l10n.save,
        onPressed: onSave,
        enable: isEnabled,
        background: theme.accentWhite,
        textColor: theme.blackPrimary,
        textStyle: AppTextStyle.bodySemi14,
        loadingIndicatorColor: theme.blackPrimary,
      );
    }

    return NextPrimaryButton(
      label: context.l10n.save,
      onPressed: onSave,
      isEnabled: isEnabled,
    );
  }

  void _confirmAndResetText(
    BuildContext context,
    EditDeckBloc bloc,
    VoidCallback onConfirmed,
  ) {
    context.dialog.agreeDialog(
      confirmButtonText: context.l10n.proceed,
      cancelButtonText: context.l10n.cancel,
      title: context.l10n.clearTextWarningTitle,
      description: context.l10n.clearTextWarningSubtitle,
      onConfirm: () {
        bloc.add(const EditDeckEvent.resetText());
        onConfirmed();
      },
    );
  }

  void _confirmAndResetImages(
    BuildContext context,
    EditDeckBloc bloc,
    VoidCallback onConfirmed,
  ) {
    context.dialog.agreeDialog(
      confirmButtonText: context.l10n.proceed,
      cancelButtonText: context.l10n.cancel,
      title: context.l10n.clearImageWarningTitle,
      description: context.l10n.clearImageWarningSubtitle,
      onConfirm: () {
        bloc.add(const EditDeckEvent.resetImages());
        onConfirmed();
      },
    );
  }
}

class _FrontField extends StatelessWidget {
  const _FrontField({
    required this.frontInput,
    required this.showError,
    required this.onChanged,
  });
  final ManualCardFrontFieldModel frontInput;
  final bool showError;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final darkBorder = OutlineInputBorder(
      borderSide: BorderSide(
        color: theme.accentOpacityColors10,
        width: KSize.kPixel1.w,
      ),
      borderRadius: BorderRadius.circular(KSize.kRadius16.r),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.frontOfTheCard,
          style: AppTextStyle.bodyMedium14.copyWith(
            color: isDark ? theme.accentWhite : theme.blackPrimary,
          ),
        ),
        SizedBox(height: KPadding.kPaddingSize8.h),
        SizedBox(
          width: 343.w,
          height: 120.h,
          child: TextFieldWidget(
            maxLength: manualCardTextLimit,
            onChanged: onChanged,
            fillColor: isDark ? theme.accentBG2 : null,
            border: isDark ? darkBorder : null,
            enabledBorder: isDark ? darkBorder : null,
            focusedBorder: isDark ? darkBorder : null,
            textStyle: isDark
                ? AppTextStyle.bodyRegular14.copyWith(color: theme.accentWhite)
                : null,
            hintStyle: isDark
                ? AppTextStyle.bodyRegular14.copyWith(
                    color: theme.textText3Inverse,
                  )
                : null,
            error: (context) => frontInput.isNotValid && showError
                ? frontInput.error.value(context)
                : null,
            showErrorText: showError,
            hintText: context.l10n.enterInformation,
            initValue: () => frontInput.value,
            maxLines: 5,
            minLines: 5,
            readOnly: false,
            contentPadding:
                EdgeInsets.symmetric(
                horizontal: KPadding.kPaddingSize16.w,
              vertical: KPadding.kPaddingSize8.h,
            ),
          ),
        ),
      ],
    );
  }
}

class _BackField extends StatelessWidget {
  const _BackField({
    required this.backInput,
    required this.showError,
    required this.onChanged,
  });
  final BackInput backInput;
  final bool showError;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final darkBorder = OutlineInputBorder(
      borderSide: BorderSide(
        color: theme.accentOpacityColors10,
        width: KSize.kPixel1.w,
      ),
      borderRadius: BorderRadius.circular(KSize.kRadius16.r),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.backOfTheCardOptional,
          style: AppTextStyle.bodyMedium14.copyWith(
            color: isDark ? theme.accentWhite : theme.blackPrimary,
          ),
        ),
        SizedBox(height: KPadding.kPaddingSize8.h),
        SizedBox(
          width: 343.w,
          height: 120.h,
          child: TextFieldWidget(
            maxLength: manualCardTextLimit,
            onChanged: onChanged,
            fillColor: isDark ? theme.accentBG2 : null,
            border: isDark ? darkBorder : null,
            enabledBorder: isDark ? darkBorder : null,
            focusedBorder: isDark ? darkBorder : null,
            textStyle: isDark
                ? AppTextStyle.bodyRegular14.copyWith(color: theme.accentWhite)
                : null,
            hintStyle: isDark
                ? AppTextStyle.bodyRegular14.copyWith(
                    color: theme.textText3Inverse,
                  )
                : null,
            error: (context) => backInput.isNotValid && showError
                ? _backErrorText(context, backInput.error)
                : null,
            showErrorText: showError,
            hintText: context.l10n.enterInformation,
            initValue: () => backInput.value,
            maxLines: 5,
            minLines: 5,
            readOnly: false,
            contentPadding:
                EdgeInsets.symmetric(
                horizontal: KPadding.kPaddingSize16.w,
              vertical: KPadding.kPaddingSize8.h,
            ),
          ),
        ),
      ],
    );
  }
}

class _ImagePickerSlot extends StatelessWidget {
  const _ImagePickerSlot({
    required this.theme,
    required this.onPick,
    required this.onRemove,
    this.isInvalid = false,
    this.image,
    this.existingUrl,
  });
  final CustomTheme theme;
  final bool isInvalid;
  final TemporaryFileModel? image;
  final String? existingUrl;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasImage = image != null;
    final hasExisting =
        !hasImage && existingUrl != null && existingUrl!.isNotEmpty;
    return Stack(
      children: [
        GestureDetector(
          onTap: onPick,
          child: Container(
            width: 148.w,
            height: 148.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(KSize.kRadius20.r),
              color: isDark ? theme.accentBG2 : theme.fieldFill,
              border: Border.all(
                color: isInvalid
                    ? theme.semanticError300
                    : isDark
                        ? theme.accentOpacityColors10
                        : theme.textText3Inverse.withValues(alpha: 0.2),
                width: KSize.kPixel1.w,
              ),
            ),
            clipBehavior: Clip.hardEdge,
            child: image != null
                ? NetworkImageWidget(
                    imageUrl: image?.downloadUrl,
                    fit: BoxFit.cover,
                    borderRadius: 20.r,
                    isLoading: image!.status == TempFileStatus.uploading,
                  )
                : hasExisting
                    ? _ExistingImagePreview(url: existingUrl!)
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgImageWidget(
                            KIconPath.file,
                            size: 36.w,
                            color: theme.textText1Inverse,
                          ),
                          SizedBox(height: KPadding.kPaddingSize8.h),
                          Text(
                            context.l10n.imageMaxSize,
                            textAlign: TextAlign.center,
                            style: AppTextStyle.bodyMedium14.copyWith(
                              color: isDark
                                  ? theme.accentWhite
                                  : theme.textText3Inverse,
                            ),
                          ),
                        ],
                      ),
          ),
        ),
        if (hasImage || hasExisting)
          Positioned(
            top: 8.w,
            right: 8.w,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 24.w,
                height: 24.w,
                decoration: BoxDecoration(
                  color: theme.accentWhite,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Symbols.close,
                  size: 16.w,
                  color: isDark ? theme.blackPrimary : theme.textText1Inverse,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ExistingImagePreview extends StatelessWidget {
  const _ExistingImagePreview({required this.url});
  final String url;
  @override
  Widget build(BuildContext context) {
    if (url.startsWith(CardModel.imageStart) || url.startsWith('Juli')) {
      return NetworkImageWidget(imageUrl: url, fit: BoxFit.cover);
    }
    return Image.file(
      File(url),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
          const Center(child: Icon(Icons.broken_image)),
    );
  }
}

String? _backErrorText(BuildContext context, BackValidationError? error) {
  if (error == BackValidationError.tooLong) {
    return context.l10n
        .tooShortValue(manualCardTextLimit)
        .replaceFirst('Umber ec', 'Tan');
  }
  return null;
}
