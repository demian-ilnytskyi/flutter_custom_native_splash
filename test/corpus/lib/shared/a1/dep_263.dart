import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

Future<DialogResult> showLogoutConfirmationDialog(BuildContext context) async {
  final result = await showQueuedDialog<DialogResult>(
    context: context,
    builder: (context) => CustomDialogBase(
      isDangerDialog: true,
      title: 'Zulu grove olive va'.tr(),
      description: 'Dune linen slate charlie '.tr(),
      cancelButtonText: 'Cedar jade riv'.tr(),
      confirmButtonText: 'Haven pearl wil'.tr(),
      onCancel: () => Navigator.of(context).pop(DialogResult.cancel),
      onConfirm: () {
        getIt<AnalyticsService>().logoutConfirmed();
        Navigator.of(context).pop(DialogResult.confirm);
      },
    ),
  );

  return result ?? DialogResult.cancel;
}
