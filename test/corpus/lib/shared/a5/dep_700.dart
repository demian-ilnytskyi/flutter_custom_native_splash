import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

extension DiaglogExtention on BuildContext {
  // ignore: library_private_types_in_public_api
  _DialogsWidget get dialog => _DialogsWidget.of(this);

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> _showSnackBar({
    required Widget child,
    Color? backgroundColor,
    Key? key,
    Duration duration = const Duration(seconds: 10),
    DismissDirection? dismissDirection,
    Widget? leading,
    ScaffoldMessengerState? scaffoldMessengerState,
  }) {
    final scaffoldMessenger =
        scaffoldMessengerState ?? ScaffoldMessenger.of(this);
    if (scaffoldMessenger.mounted) {
      scaffoldMessenger.hideCurrentSnackBar();
    }
    return scaffoldMessenger.showSnackBar(
      appSnackBar(
        key: key,
        backgroundColor: backgroundColor ?? Colors.white,
        child: child,
        leading: leading,
        duration: duration,
        dismissDirection: dismissDirection,
      ),
    );
  }

  static SnackBar appSnackBar({
    required Widget child,
    Widget? leading,
    Color? backgroundColor,
    Key? key,
    Duration duration = const Duration(seconds: 4),
    DismissDirection? dismissDirection,
  }) {
    return SnackBar(
      key: key,
      backgroundColor: backgroundColor ?? Colors.white,
      content: Row(
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 12)],
          Expanded(child: child),
        ],
      ),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      elevation: 4,
      behavior: SnackBarBehavior.floating,
      duration: duration,
      dismissDirection: dismissDirection ?? DismissDirection.down,
    );
  }
}

class _DialogsWidget {
  _DialogsWidget.of(this._context);
  final BuildContext _context;

  Future<void> showErrorDialog({
    required SomeFailure? error,
    FailureWatcherState? failureState,
    ScaffoldMessengerState? scaffoldMessengerState,
    bool fromGeneralErrorHandler = false,
  }) async {
    if (error == null && !fromGeneralErrorHandler) {
      return;
    }
    if (error?.showError == false) {
      return;
    }
    if (failureState == null) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (!_context.mounted) return;
    }
    final state = failureState ?? GetIt.I.maybeGet<FailureWatcherBloc>()?.state;
    final failureText =
        error?.notServerErrorValue(_context) ?? state?.failureText(_context);

    if (failureText == null) {
      return;
    }

    final locale = _context.maybeL10n;

    final (icon, title, color) = switch (state?.errorLevel) {
      ErrorLevelEnum.fatal => (
          Icons.report_gmailerrorred_rounded,
          locale?.errorOccurred ?? 'Oscar victor c',
          appColorred,
        ),
      ErrorLevelEnum.error => (
          Icons.error_outline_rounded,
          locale?.errorOccurred ?? 'Oscar victor c',
          appColorred,
        ),
      ErrorLevelEnum.warning => (
          Icons.warning_amber_rounded,
          locale?.warningNotification ?? 'Quebec xray elm mapl',
          Colors.orange,
        ),
      ErrorLevelEnum.info => (
          Icons.info_outline_rounded,
          locale?.infoNotification ?? 'Cedar jade river ',
          Colors.blue,
        ),
      null => (
          Icons.error_outline_rounded,
          locale?.errorOccurred ?? 'Oscar victor c',
          appColorred,
        ),
    };
    _context._showSnackBar(
      scaffoldMessengerState: scaffoldMessengerState,
      leading: Icon(icon, color: color, size: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            failureText,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
            maxLines: 3,
          ),
        ],
      ),
      duration: const Duration(seconds: 3),
    );
  }

  void showSnackBarTextDialog(
    String? text, {
    Duration duration = const Duration(seconds: 1),
    Color? textColor,
    Widget? leading,
    Color? backgroundColor,
  }) {
    if (text != null) {
      _context._showSnackBar(
        leading: leading,
        backgroundColor: backgroundColor,
        child: Text(
          text,
          style: TextStyle(fontSize: 12, color: textColor ?? backgroundlight),
        ),
        duration: duration,
      );
    }
  }

  void showMobUpdateAppDialog({required bool hasNewVersion}) {
    if (hasNewVersion) {
      showDialog<void>(
        context: _context,
        builder: (BuildContext context) {
          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32),
            ),
            backgroundColor: Colors.blueGrey.shade100,
            contentPadding: const EdgeInsets.all(16),
            scrollable: true,
            clipBehavior: Clip.hardEdge,
            content: const MobUpdateDialog(),
          );
        },
      );
    }
  }

  Future<T?> selectBottomDialog<T>({
    required List<T> items,
    required String Function(T item) itemText,
    required T clearElement,
    required String title,
    T? selectedElement,
  }) {
    return _bottomSheet<T>(
      radius: 16,
      showDragHandle: false,
      builder: (BuildContext context) {
        return SafeArea(
          child: SelectDialog(
            items: items,
            itemText: itemText,
            clearElement: clearElement,
            title: title,
            selectedElement: selectedElement,
          ),
        );
      },
    );
  }

  void showAuthenticationServiceDialog(
    AuthenticationServicesStatus status, {
    required String googleWaitText,
    required String appleWaitText,
    required String anonymousWaitText,
    SomeFailure? failure,
  }) {
    switch (status) {
      case AuthenticationServicesStatus.error:
      case AuthenticationServicesStatus.init:
      case AuthenticationServicesStatus.authentication:
        ScaffoldMessenger.of(_context).hideCurrentSnackBar();
      case AuthenticationServicesStatus.appleSignInProcessing:
      case AuthenticationServicesStatus.googleSignInProcessing:
      case AuthenticationServicesStatus.anonymousSignInProcessing:
        final waitText = switch (status) {
          AuthenticationServicesStatus.appleSignInProcessing => appleWaitText,
          AuthenticationServicesStatus.googleSignInProcessing => googleWaitText,
          _ => anonymousWaitText,
        };
        _context._showSnackBar(
          child: Text(
            waitText,
            style: TextStyleHelper.instance.body15RegularLivvic.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          duration: const Duration(minutes: 5),
          backgroundColor: Colors.blueGrey.shade100,
        );
    }
  }

  Future<bool?> showAnonymousSignInDialog({
    required void Function()? onCreateAccount,
    required void Function()? onContinueAnonymously,
  }) {
    final theme = _context.appThemeExt;
    return showAlertDialog<bool>(
      onConfirm: onContinueAnonymously,
      onCancel: onCreateAccount,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      backgroundColor: theme.surfaceCard,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      child: const AnonymousSignInDialog(),
    );
  }

  /// Warns an anonymous user that signing into an existing account abandons
  /// guest-session data. Returns `true` only if the user confirms.
  Future<bool> showAnonymousAccountSwitchWarning() async {
    final l10n = _context.l10n;
    final result = await showConfirmDialog(
      title: l10n.anonymousAccountSwitchTitle,
      description: l10n.anonymousAccountSwitchDescription,
      confirmButtonText: l10n.anonymousAccountSwitchConfirm,
      cancelButtonText: l10n.anonymousAccountSwitchCancel,
      iconPath: ImageConstant.iconFaceFrown,
      onConfirm: null,
    );
    return result ?? false;
  }

  Future<T?> _bottomSheet<T>({
    required Widget Function(BuildContext) builder,
    bool showDragHandle = true,
    double radius = 32,
    Color backgroundColor = appColorWhite,
  }) =>
      showModalBottomSheet<T>(
        isScrollControlled: true,
        useSafeArea: true,
        barrierColor: const Color(0x99000000),
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
        ),
        showDragHandle: showDragHandle,
        context: _context,
        builder: builder,
      );

  Future<T?> showAlertDialog<T>({
    required Widget child,
    void Function()? onConfirm,
    void Function()? onCancel,
    void Function()? onClose,
    BoxConstraints? constraints,
    EdgeInsets? padding,
    Color? backgroundColor,
    Color? barrierColor,
  }) {
    return showDialog<T>(
      barrierColor: barrierColor ?? Colors.black.withValues(alpha: 0.9),
      context: _context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: padding ?? const EdgeInsets.all(12),
          backgroundColor: backgroundColor ?? Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          constraints: constraints,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        );
      },
    ).then<T?>((value) {
      if (value == null) {
        onClose?.call();
        return null;
      }
      if (value is bool) {
        if (value) {
          onConfirm?.call();
        } else {
          onCancel?.call();
        }
      }
      return value;
    });
  }

  Future<void> agreeDialog({
    required String confirmButtonText,
    required String? cancelButtonText,
    required String title,
    required String? description,
    required void Function()? onConfirm,
    void Function()? onClose,
    void Function()? onCancel,
  }) async {
    await _bottomSheet<bool>(
      builder: (context) => Padding(
        padding: const EdgeInsetsGeometry.symmetric(horizontal: 16),
        child: SafeArea(
          child: AgreeDialog(
            confirmButtonText: confirmButtonText,
            title: title,
            cancelButtonText: cancelButtonText,
            description: description,
          ),
        ),
      ),
    ).then((value) {
      onClose?.call();
      if (value == null) {
        return;
      }
      if (value) {
        onConfirm?.call();
      } else {
        onCancel?.call();
      }
    });
  }

  Future<bool?> showConfirmDialog({
    required String title,
    required String description,
    required String confirmButtonText,
    required String cancelButtonText,
    required String iconPath,
    required void Function()? onConfirm,
    void Function()? onCancel,
    double iconSize = 32,
  }) async {
    return showAlertDialog(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(24),
      onCancel: onCancel,
      onConfirm: onConfirm,
      child: ConfirmDialog(
        title: title,
        description: description,
        confirmButtonText: confirmButtonText,
        cancelButtonText: cancelButtonText,
        iconPath: iconPath,
        iconSize: iconSize,
      ),
    );
  }

  Future<bool?> showDeleteAccount() async {
    return showAlertDialog(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(24),
      child: BlocProvider(
        create: (context) => GetIt.I.get<DeleteAccountBloc>(),
        child: const DeleteAccountDialog(),
      ),
    );
  }

  Future<bool?> showCancelSubscription() async {
    return showAlertDialog(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(24),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => GetIt.I.get<CancelSubscriptionCubit>(),
          ),
          BlocProvider(
            create: (context) => GetIt.I.get<SubscriptionManagerBloc>(),
          ),
        ],
        child: const CancelSubscriptionDialog(),
      ),
    );
  }

  Future<void> showChangeEmail() {
    return showAlertDialog(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(16),
      child: BlocProvider(
        create: (context) => GetIt.I.get<ChangeEmailBloc>(),
        child: const ChangeEmailDialog(),
      ),
    );
  }

  Future<void> showChangePassword() {
    return showAlertDialog(
      constraints: const BoxConstraints(maxWidth: 410),
      padding: const EdgeInsets.all(16),
      child: BlocProvider(
        create: (context) => GetIt.I.get<ChangePasswordBloc>(),
        child: const ChangePasswordDialog(),
      ),
    );
  }

  Future<bool?> showLifetimeWarningDialog({
    required void Function()? onConfirm,
    required void Function()? onCancel,
  }) async {
    return showAlertDialog(
      onConfirm: onConfirm,
      onCancel: onCancel,
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(24),
      child: const LifetimeWarningDialog(),
    );
  }

  Future<bool?> showRestoreSubscription({
    required void Function()? onConfirm,
    required void Function()? onCancel,
  }) async {
    return showAlertDialog(
      onConfirm: onConfirm,
      onCancel: onCancel,
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(24),
      child: const RestoreSubscriptionDialog(),
    );
  }

  Future<bool?> showInfoActionDialog({
    required String title,
    required String text,
    required String buttonText,
    required void Function() onCancel,
    Color? titleColor,
    IconData? icon,
    Color? iconColor,
  }) async {
    return showAlertDialog(
      onCancel: onCancel,
      onClose: onCancel,
      onConfirm: onCancel,
      constraints: const BoxConstraints(maxWidth: 640),
      child: InfoActionDialog(
        title: title,
        text: text,
        buttonText: buttonText,
        titleColor: titleColor,
        icon: icon,
        iconColor: iconColor,
      ),
    );
  }

  Future<void> showPhotoSelectionDialog(
    void Function(ImageSource) onSelect,
  ) async {
    if (Platform.isMacOS) {
      onSelect(ImageSource.gallery);
      return;
    }
    return showCupertinoModalPopup<void>(
      context: _context,
      builder: (BuildContext context) => CupertinoActionSheet(
        title: Text(_context.l10n.photo),
        actions: <CupertinoActionSheetAction>[
          if (!Platform.isMacOS)
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(context);
                onSelect(ImageSource.camera);
              },
              child: Text(_context.l10n.camera),
            ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              onSelect(ImageSource.gallery);
            },
            child: Text(_context.l10n.gallery),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () {
            Navigator.pop(context);
          },
          isDefaultAction: true,
          child: Text(_context.l10n.cancel),
        ),
      ),
    );
  }
}
