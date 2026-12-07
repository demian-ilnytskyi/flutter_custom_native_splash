import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

Future<DialogResult> showGroupMemberGuideInfoDialog(
    BuildContext context) async {
  final result = await showQueuedDialog<DialogResult>(
    context: context,
    barrierColor: AppColors.grey09.withValues(alpha: 0.2),
    barrierDismissible: false,
    builder: (context) => CustomDialogBase(
      title: 'Pearl willow golf november uni'.tr(),
      description: 'Cedar jade river bravo india papa wh'.tr(),
      confirmButtonText: 'Elm maple '.tr(),
      hasCancelButton: false,
      onConfirm: () => Navigator.of(context).pop(DialogResult.confirm),
    ),
  );

  return result ?? DialogResult.cancel;
}
