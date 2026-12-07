import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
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
          if (leading != null) ...[leading, SizedBox(width: 12.w)],
          Expanded(child: child),
        ],
      ),
      margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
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
      leading: Icon(icon, color: color, size: 24.sp),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyles.font14w700.copyWith(color: Colors.black87),
          ),
          SizedBox(height: 2.h),
          Text(
            failureText,
            style: TextStyles.font12w400.copyWith(color: Colors.black54),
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
  }) {
    if (text != null) {
      _context._showSnackBar(
        child: Text(
          text,
          style: TextStyles.font12w400.copyWith(
            color: textColor ?? backgroundlight,
          ),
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
            insetPadding: EdgeInsets.symmetric(horizontal: 20.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(32.r),
            ),
            backgroundColor: Colors.blueGrey.shade100,
            contentPadding: EdgeInsets.all(16.sp),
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
    required List<T>? premiumPlusItems,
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
            premiumPlusItems: premiumPlusItems,
          ),
        );
      },
    );
  }

  void showAuthenticationServiceDialog(
    AuthenticationServicesStatus status, {
    required String waitText,
    SomeFailure? failure,
  }) {
    switch (status) {
      case AuthenticationServicesStatus.error:
        _context.dialog.showErrorDialog(
          error: failure,
          fromGeneralErrorHandler: true,
        );
      case AuthenticationServicesStatus.procesing:
        _context._showSnackBar(
          child: Text(
            waitText,
            style: TextStyles.font15w400.copyWith(color: Colors.grey.shade600),
          ),
          duration: const Duration(minutes: 5),
          backgroundColor: Colors.blueGrey.shade100,
        );
      case AuthenticationServicesStatus.init:
      case AuthenticationServicesStatus.authentication:
        ScaffoldMessenger.of(_context).hideCurrentSnackBar();
    }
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
          borderRadius: BorderRadius.vertical(top: Radius.circular(radius.r)),
        ),
        showDragHandle: showDragHandle,
        context: _context,
        builder: builder,
      );

  Future<bool?> showAlertDialog({
    required Widget child,
    void Function()? onConfirm,
    void Function()? onCancel,
    void Function()? onClose,
    bool dismissable = true,
    EdgeInsets? padding,
    Color? backgroundColor,
  }) {
    return showDialog<bool>(
      barrierColor: Colors.black.withValues(alpha: 0.9), // Make back
      context: _context,
      barrierDismissible: dismissable,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: padding ?? EdgeInsets.all(12.sp),
          backgroundColor:
              backgroundColor ?? Colors.white, // Set white background
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.sp), // Padding inside the dialog
            child: child,
          ),
        );
      },
    ).then((value) {
      if (value == null) {
        onClose?.call();
        return null;
      }
      if (value) {
        onConfirm?.call();
      } else {
        onCancel?.call();
      }
      return value;
    });
  }

  Future<bool?> showBeforeReportContinueDialog() {
    return showAlertDialog(
      child: const BeforeContinueReportDialog(),
      padding: EdgeInsets.all(16.sp),
    );
  }

  Future<void> menuActionsDialog({
    required void Function({required bool fromUnmatch})? onReport,
    required void Function()? onBlock,
    required void Function()? onUnmatched,
    required String? name,
    int? chatId,
    String? profileId,
  }) async {
    await _bottomSheet<MenuChatDialogType>(
      builder: (context) =>
          SafeArea(child: MenuChatDialog(showUnmatched: onUnmatched != null)),
    ).then((value) {
      if (value == null) return;
      if (_context.mounted) {
        switch (value) {
          case MenuChatDialogType.unmatch:
            _context.dialog.unmatchedDialog(
              name: name,
              chatId: chatId,
              onUnmatched: onUnmatched,
              onReport: onReport != null
                  ? () => onReport.call(fromUnmatch: true)
                  : null,
              profileId: profileId,
            );
          case MenuChatDialogType.report:
            _context.dialog.reportReasonDialog(
              name: name,
              onReport: () => onReport?.call(fromUnmatch: false),
              profileId: profileId,
              chatId: chatId,
            );
          case MenuChatDialogType.block:
            _context.dialog.showBlockDialog(
              name: name,
              chatId: chatId,
              userId: profileId,
              onConfirm: () => onBlock?.call(),
            );
        }
      }
    });
  }

  Future<bool?> showBlockDialog({
    required String? name,
    required void Function() onConfirm,
    String? userId,
    int? chatId,
  }) async {
    return _bottomSheet<bool>(
      builder: (context) => Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: SafeArea(
          child: BlocProvider(
            create: (context) => GetIt.I.get<BlockUserCubit>(),
            child: BlockUserDialog(name: name, chatId: chatId, userId: userId),
          ),
        ),
      ),
    ).then((value) {
      if (value ?? false) {
        onConfirm.call();
      }
      return value;
    });
  }

  Future<void> unmatchedDialog({
    required void Function()? onUnmatched,
    required String? name,
    required int? chatId,
    required String? profileId,
    required void Function()? onReport,
  }) async {
    await _bottomSheet<UnmatchReason>(
      builder: (context) => const Padding(
        padding: EdgeInsetsGeometry.zero,
        child: SafeArea(child: UnmatchDialog()),
      ),
    ).then((value) {
      if (value == null) return;
      if (_context.mounted) {
        switch (value) {
          case UnmatchReason.together:
            _context.dialog.showUnmatchTogetherDialog(
              chatId: chatId,
              profileId: profileId,
              onClose: onUnmatched,
            );
          case UnmatchReason.didntWorkout:
          case UnmatchReason.notCompatible:
          case UnmatchReason.notInterested:
            _context.dialog.unmatchedSentDialog(
              name: name,
              chatId: chatId,
              onUnmatched: onUnmatched,
              value: value,
              profileId: profileId,
              onReport: onReport,
            );
        }
      }
    });
  }

  Future<bool?> unmatchedSentDialog({
    required void Function()? onUnmatched,
    required String? name,
    required int? chatId,
    required UnmatchReason value,
    required String? profileId,
    required void Function()? onReport,
  }) async {
    return showAlertDialog(
      onConfirm: () {
        onUnmatched?.call();
        _context.dialog.reportReasonDialog(
          name: name,
          onReport: () => onReport?.call(),
          profileId: profileId,
          chatId: chatId,
        );
      },
      onCancel: onUnmatched,
      child: UnmatchesSendDialog(
        unmatchReason: value,
        chatId: chatId,
        profileId: profileId,
      ),
    );
  }

  Future<void> reportReasonDialog({
    required void Function()? onReport,
    required String? name,
    required String? profileId,
    void Function()? onClose,
    int? chatId,
  }) async {
    await _bottomSheet<ProfileReportReason>(
      showDragHandle: false,
      builder: (context) => BlocProvider(
        create: (context) => GetIt.I.get<UsersReportCubit>(),
        child: SafeArea(
          bottom: false,
          child: ReportDialog(name: name, userId: profileId, chatId: chatId),
        ),
      ),
    ).then((value) async {
      if (value != null) {
        if (!value.requiresDetails) {
          onReport?.call();
          return;
        }

        final consent = await showBeforeReportContinueDialog();

        if (consent != true) {
          onClose?.call();
          return;
        }

        bool? result;
        final extra = ReportUserModel(
          message: '',
          reason: value,
          chatId: chatId,
          userId: profileId,
        );
        if (_context.mounted) {
          result = await _context.pushNamed<bool>(
            AppRoutes.unhappyReason.name,
            extra: extra,
          );
        } else {
          result = await router.pushNamed<bool>(
            AppRoutes.unhappyReason.name,
            extra: extra,
          );
        }
        if (result ?? false) {
          onReport?.call();
        }
      } else {
        onClose?.call();
      }
    });
  }

  Future<void> pauseReasonDialog(
    void Function({
      required bool fromMessagese,
      int? chatId,
      AccountPauseReason? reason,
    }) onPause,
  ) async {
    await _bottomSheet<AccountPauseReason>(
      builder: (context) => SafeArea(
        bottom: false,
        child: DialogSelectPart(
          title: context.l10n.pauseAccount,
          subtitle: context.l10n.pauseMyAccountSubtitle,
          description: context.l10n.pauseMyAccountDescription,
          items: AccountPauseReason.values,
          itemText: (reason) => reason.value(context),
        ),
      ),
    ).then((value) async {
      if (value != null && _context.mounted) {
        if (value == AccountPauseReason.relationshipWithMatch) {
          await _context.dialog.relationshipSelectionDialog(
            onSelected: (chatId) =>
                onPause(chatId: chatId, reason: value, fromMessagese: false),
          );
        } else if (value == AccountPauseReason.unhappyWithApp) {
          bool? result;
          final extra = PauseAccountModel(message: '', reason: value);
          if (_context.mounted) {
            result = await _context.pushNamed<bool>(
              AppRoutes.unhappyReason.name,
              extra: extra,
            );
          } else {
            result = await router.pushNamed<bool>(
              AppRoutes.unhappyReason.name,
              extra: extra,
            );
          }
          if (result ?? false) {
            onPause(reason: value, fromMessagese: true);
          }
        } else {
          onPause(reason: value, fromMessagese: false);
        }
      }
    });
  }

  Future<void> deleteAccountDialog(
    void Function(DeleteAccountModel) onDelete,
  ) async {
    await _bottomSheet<AccountDeletionReason>(
      builder: (context) => SafeArea(
        bottom: false,
        child: DialogSelectPart(
          title: context.l10n.deleteMyAccount,
          subtitle: context.l10n.whyAreYouDeletingYourAccount,
          description: context.l10n.deleteMyAccountDescription,
          items: AccountDeletionReason.values,
          itemText: (reason) => reason.value(context),
        ),
      ),
    ).then((value) async {
      if (value != null && _context.mounted) {
        if (value == AccountDeletionReason.relationshipWithMatch) {
          await _context.dialog.relationshipSelectionDialog(
            onSelected: (chatId) =>
                onDelete(DeleteAccountModel(reason: value, chatId: chatId)),
            subtitle: _context.l10n.deleteMyAccountSubtitle,
            title: _context.l10n.deleteMyAccount,
            isRadioButton: true,
          );
        } else if (value == AccountDeletionReason.notHappyWithApp) {
          bool? result;
          final extra = DeleteAccountModel(message: '', reason: value);
          if (_context.mounted) {
            result = await _context.pushNamed<bool>(
              AppRoutes.unhappyReason.name,
              extra: extra,
            );
          } else {
            result = await router.pushNamed<bool>(
              AppRoutes.unhappyReason.name,
              extra: extra,
            );
          }
          if (result ?? false) {
            onDelete(DeleteAccountModel(reason: value));
          }
        } else {
          onDelete(DeleteAccountModel(reason: value));
        }
      }
    });
  }

  Future<void> relationshipSelectionDialog({
    void Function(int? chatId)? onSelected,
    String? title,
    String? subtitle,
    bool isRadioButton = false,
  }) async {
    await _bottomSheet<int>(
      builder: (context) => BlocProvider(
        create: (context) => GetIt.I.get<ChatsBloc>()
          ..add(
            const ChatsEvent.load(
              refresh: true,
              isMatchesMore: false,
              useFilters: false,
              initSort: SortEnum.compatibility,
            ),
          ),
        child: SafeArea(
          bottom: false,
          child: RelationshipSelectDialog(
            title: title ?? context.l10n.pauseAccount,
            subtitle: subtitle ?? context.l10n.pauseMyAccountSubtitle,
            description: context.l10n.pauseMyAccountDescription,
            isRadioButton: isRadioButton,
          ),
        ),
      ),
    ).then((value) {
      if (value != null) {
        onSelected?.call(value);
      }
    });
  }

  Future<void> showWrongStoreDialog({
    required String storeName,
    required String description,
    required String closeText,
  }) {
    return _bottomSheet<bool>(
      builder: (context) => Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: SafeArea(
          child: AgreeDialog(
            confirmButtonText: closeText,
            title: storeName,
            description: description,
          ),
        ),
      ),
    );
  }

  Future<void> agreeDialog({
    required String confirmButtonText,
    required String? cancelButtonText,
    required String title,
    required String? description,
    required void Function()? onConfirm,
    required void Function()? onClose,
    required void Function()? onCancel,
  }) async {
    await _bottomSheet<bool>(
      builder: (context) => Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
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

  Future<bool?> locationPermissionDialog() async {
    final bloc = _context.read<PermissionsWatcherBloc>();
    return showAlertDialog(
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: SafeArea(child: LocationPermissionDialog(bloc: bloc)),
      ),
    );
  }

  Future<bool?> showSuccessDialog({
    required void Function()? onClose,
    required String title,
    required String description,
    String? buttonText,
  }) async {
    return showAlertDialog(
      onClose: onClose,
      onConfirm: onClose,
      child: SuccessDialog(
        title: title,
        description: description,
        buttonText: buttonText,
      ),
    );
  }

  Future<bool?> showUnmatchTogetherDialog({
    required void Function()? onClose,
    int? chatId,
    String? profileId,
  }) async {
    return showAlertDialog(
      onClose: onClose,
      onConfirm: onClose,
      onCancel: onClose,
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      child: BlocProvider(
        create: (context) => GetIt.I.get<UnmatchCubit>()
          ..unmatchUser(
            reason: UnmatchReason.together,
            reportAfter: false,
            userId: profileId,
            chatId: chatId,
          ),
        child: UnmatchTogetherDialog(chatId: chatId, profileId: profileId),
      ),
    );
  }

  Future<void> showSelectImageDialog({
    required void Function(ImageSource) onImageSelected,
  }) async {
    await _bottomSheet<ImageSource>(
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (context) => const SafeArea(child: SelectImageDialog()),
    ).then((value) {
      if (value != null) {
        onImageSelected(value);
      }
    });
  }

  Future<bool?> microphoneOpenSettingsDialog() async {
    return showAlertDialog(
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: const SafeArea(child: MicrophoneOpenSettingsDialog()),
      ),
    );
  }

  Future<bool?> cameraOpenSettingsDialog() async {
    return showAlertDialog(
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: const SafeArea(child: CameraOpenSettingsDialog()),
      ),
    );
  }

  void showNoInternetDialog() {
    final networkCubit = _context.read<NetworkCubit>();
    showDialog<void>(
      context: _context,
      barrierColor: backgroundlight,
      barrierDismissible: false,
      builder: (context) {
        return NoNetworkDialog(networkCubit: networkCubit);
      },
    );
  }

  Future<bool?> showLogoutDialog(void Function() onConfirm) async {
    return _bottomSheet<bool>(
      builder: (context) => Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: const SafeArea(child: LogoutDialog()),
      ),
    ).then((value) {
      if (value ?? false) {
        onConfirm.call();
      }
      return value;
    });
  }

  Future<bool?> showAttendanceVerificationDialog({
    required int sharingId,
    required String? targetName,
    required void Function() onAttended,
    required void Function() onNotAttended,
  }) async {
    return showAlertDialog(
      onConfirm: onAttended,
      onCancel: onNotAttended,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      child: BlocProvider(
        create: (context) => GetIt.I.get<SubmitAttendanceCubit>(),
        child: AttendanceVerificationDialog(
          sharingId: sharingId,
          targetName: targetName,
        ),
      ),
    );
  }
}
