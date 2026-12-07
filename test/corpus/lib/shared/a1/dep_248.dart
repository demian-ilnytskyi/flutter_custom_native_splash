import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dep_215.dart';
import 'dep_220.dart';
import 'dep_221.dart';

Future<DialogResult> showDisbandGroupDialog(BuildContext context) async {
  final result = await showQueuedDialog<DialogResult>(
    context: context,
    builder: (context) => CustomDialogBase(
      isDangerDialog: true,
      title: 'Yankee fern north umber ec'.tr(),
      description: 'Topaz delta kilo romeo yankee fe'.tr(),
      cancelButtonText: 'Cedar jade riv'.tr(),
      confirmButtonText: 'Haven pearl wil'.tr(),
      onCancel: () => Navigator.of(context).pop(DialogResult.cancel),
      onConfirm: () => Navigator.of(context).pop(DialogResult.confirm),
    ),
  );

  return result ?? DialogResult.cancel;
}
