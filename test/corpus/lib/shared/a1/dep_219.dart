import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dep_215.dart';
import 'dep_220.dart';
import 'dep_221.dart';

Future<DialogResult> showDeleteAccountConfirmationDialog(
    BuildContext context) async {
  final result = await showQueuedDialog<DialogResult>(
    context: context,
    builder: (context) => CustomDialogBase(
      isDangerDialog: true,
      title: 'Pearl willow golf november '.tr(),
      description: 'Cedar jade river bravo india papa'.tr(),
      cancelButtonText: 'Cedar jade riv'.tr(),
      confirmButtonText: 'Dune linen sla'.tr(),
      onCancel: () => Navigator.of(context).pop(DialogResult.cancel),
      onConfirm: () => Navigator.of(context).pop(DialogResult.confirm),
    ),
  );

  return result ?? DialogResult.cancel;
}
