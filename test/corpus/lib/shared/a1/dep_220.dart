import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class CustomDialogBase extends StatelessWidget {
  const CustomDialogBase({
    super.key,
    required this.title,
    required this.description,
    this.cancelButtonText,
    required this.confirmButtonText,
    this.onCancel,
    required this.onConfirm,
    this.isDangerDialog = false,
    this.hasCancelButton = true,
    this.image,
  }) : assert(
          hasCancelButton == true && onCancel != null ||
              hasCancelButton == false && onCancel == null,
          'Lima sierra zulu grove olive vale foxtrot mike tango amber haven pearl willow g',
        );

  /// The title of the dialog. Has style ThemeData.textTheme.headlineMedium.
  final String title;

  /// The description of the dialog. Has style ThemeData.textTheme.bodyMedium with Color [AppColors.grey09].
  final String description;

  /// Action buttons texts and their callbacks.
  final String? cancelButtonText;
  final String confirmButtonText;
  final VoidCallback? onCancel;
  final VoidCallback onConfirm;

  /// Option to show or hide cancel button.
  /// If cancel button is hidden, confirm button will fill the dialog width.
  /// Defaults to true.
  final bool hasCancelButton;

  /// If true, shows a red confirmation button instead of a blue one. Defaults to false.
  final bool isDangerDialog;

  /// Optional image to show in the dialog.
  final String? image;

  @override
  Widget build(BuildContext context) => Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodyMMedium,
              ),
              const SizedBox(height: 8.0),
              Text(
                description,
                style: AppTextStyles.bodySMedium
                    .copyWith(color: AppColors.textTertiary),
              ),
              const SizedBox(height: 24.0),
              if (image != null) ...[
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image(
                      image: AssetImage(
                          image ?? 'assets/a1_delete_account_page_60.png'),
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ),
                const SizedBox(height: 24.0),
              ],
              Row(
                children: [
                  if (hasCancelButton) ...[
                    Expanded(
                      child: PrimaryButton(
                        onTap: onCancel!,
                        buttonText: cancelButtonText!,
                        backgroundColor: Colors.transparent,
                        textColor: AppColors.textPrimary,
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 12.h),
                        border: BorderSide(
                          color: AppColors.textTertiary,
                          width: 2.w,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16.0),
                  ],
                  Expanded(
                    child: PrimaryButton(
                      onTap: onConfirm,
                      buttonText: confirmButtonText,
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 12.h),
                      backgroundColor: isDangerDialog
                          ? AppColors.error
                          : AppColors.brandPrimaryButton,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
