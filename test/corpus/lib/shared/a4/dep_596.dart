import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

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
    final messenger = scaffoldMessengerState ?? ScaffoldMessenger.of(this);
    if (messenger.mounted) {
      messenger.hideCurrentSnackBar();
    }
    return messenger.showSnackBar(
      appSnackBar(
        key: key,
        backgroundColor: backgroundColor ?? customTheme.fieldFill,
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
      margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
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
    final failureText = error?.notServerErrorValue(_context) ??
        state?.failureText(
          _context,
          fromGeneralErrorHandler: fromGeneralErrorHandler,
        );

    if (failureText == null) {
      return;
    }

    final locale = _context.maybeL10n;

    final (icon, title, color) = switch (state?.errorLevel) {
      ErrorLevelEnum.fatal => (
          Icons.report_gmailerrorred_rounded,
          locale?.errorOccurred ?? 'Oscar victor c',
          _context.maybeCustomTheme?.semanticError300,
        ),
      ErrorLevelEnum.error => (
          Icons.error_outline_rounded,
          locale?.errorOccurred ?? 'Oscar victor c',
          _context.maybeCustomTheme?.semanticError300,
        ),
      ErrorLevelEnum.warning => (
          Icons.warning_amber_rounded,
          locale?.warningNotification ?? 'Quebec xray elm mapl',
          _context.maybeCustomTheme?.buisnessPrimary,
        ),
      ErrorLevelEnum.info => (
          Icons.info_outline_rounded,
          locale?.infoNotification ?? 'Cedar jade river ',
          _context.maybeCustomTheme?.religionPrimary,
        ),
      null => (
          Icons.error_outline_rounded,
          locale?.errorOccurred ?? 'Oscar victor c',
          _context.maybeCustomTheme?.semanticError300,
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
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            failureText,
            style: TextStyle(fontSize: 12.sp, color: Colors.black54),
            maxLines: 3,
          ),
        ],
      ),
      duration: const Duration(seconds: 3),
    );
  }

  void showSnackBarTextDialog(
    String? text, {
    Duration duration = const Duration(seconds: 10),
    Color? textColor,
  }) {
    if (text != null) {
      _context._showSnackBar(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12.sp,
            color: textColor ?? _context.customTheme.textText2Inverse,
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
            insetPadding: EdgeInsets.symmetric(
              horizontal: KPadding.kPaddingSize20.h,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: KBorderRadius.kBorderRadius32,
            ),
            backgroundColor: context.customTheme.modalBackground,
            contentPadding: EdgeInsets.all(KPadding.kPaddingSize16.sp),
            scrollable: true,
            clipBehavior: Clip.hardEdge,
            content: const MobUpdateDialog(),
          );
        },
      );
    }
  }

  Future<void> agreeDialog({
    required String confirmButtonText,
    required String? cancelButtonText,
    required String title,
    required String? description,
    void Function()? onConfirm,
    void Function()? onClose,
    void Function()? onCancel,
    bool showCloseButton = false,
    Color? confirmButtonColor,
    Color? confirmButtonTextColor,
    Color? cancelButtonColor,
    Color? cancelButtonTextColor,
    Color? cancelButtonBorderColor,
  }) async {
    await _bottomSheet<bool>(
      builder: (context) => Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: AgreeDialog(
                  confirmButtonText: confirmButtonText,
                  title: title,
                  cancelButtonText: cancelButtonText,
                  description: description,
                  confirmButtonColor: confirmButtonColor,
                  confirmButtonTextColor: confirmButtonTextColor,
                  cancelButtonColor: cancelButtonColor,
                  cancelButtonTextColor: cancelButtonTextColor,
                  cancelButtonBorderColor: cancelButtonBorderColor,
                ),
              ),
              if (showCloseButton)
                Positioned(
                  top: -14.h,
                  right: -6.w,
                  child: IconButton(
                    onPressed: () => context.pop(),
                    icon: Icon(
                      Icons.close,
                      size: 20.sp,
                      color: context.customTheme.textText1Inverse,
                    ),
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                  ),
                ),
            ],
          ),
        ),
      ),
    ).then(
      (value) {
        onClose?.call();
        if (value == null) {
          return;
        }
        if (value) {
          onConfirm?.call();
        } else {
          onCancel?.call();
        }
      },
    );
  }

  Future<T?> _bottomSheet<T>({
    required Widget Function(BuildContext) builder,
    bool showDragHandle = true,
  }) =>
      showModalBottomSheet<T>(
        useSafeArea: true,
        isScrollControlled: true,
        barrierColor: const Color(0x99000000),
        backgroundColor: _context.customTheme.modalBackground,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(KSize.kRadius32),
          ),
        ),
        showDragHandle: showDragHandle,
        context: _context,
        builder: builder,
      );

  void showAuthenticationServiceDialog(
    AuthenticationServicesStatus status, {
    required String waitText,
    SomeFailure? failure,
  }) {
    switch (status) {
      case AuthenticationServicesStatus.error:
        showSnackBarTextDialog(failure?.value(_context));
      case AuthenticationServicesStatus.procesing:
        _context._showSnackBar(
          child: Text(
            waitText,
            style: AppTextStyle.bodySemi14,
          ),
          duration: const Duration(
            minutes: 5,
          ),
          backgroundColor: _context.customTheme.primary500,
        );
      case AuthenticationServicesStatus.init:
      case AuthenticationServicesStatus.authentication:
        ScaffoldMessenger.of(_context).hideCurrentSnackBar();
    }
  }

  Future<void> showNotificationPermissionDialog({
    required PermissionsWatcherBloc permissionBloc,
    required void Function() onConfirm,
  }) async {
    await _bottomSheet<bool>(
      builder: (context) => Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: SafeArea(
          child: NotificationsPermissionDialog(
            bloc: permissionBloc,
          ),
        ),
      ),
    ).then(
      (value) {
        if (value ?? false) onConfirm();
      },
    );
  }

  Future<void> followOperationDialog({
    required bool isFollowing,
    required void Function({required bool isFollowing}) onAction,
    required String deckTitle,
    required int deckId,
  }) async {
    await _bottomSheet<bool>(
      showDragHandle: false,
      builder: (context) => BlocProvider(
        create: (context) => GetIt.I.get<DeckFollowBloc>(),
        child: FollowOperationDialog(
          isFollowing: isFollowing,
          deckId: deckId,
          deckTitle: deckTitle,
        ),
      ),
    ).then(
      (value) {
        if (value ?? false) onAction(isFollowing: !isFollowing);
      },
    );
  }

  Future<void> youtubeUrlDialog({
    required NewDeckUploadBloc bloc,
  }) async {
    await _bottomSheet<void>(
      builder: (context) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
                child: BlocProvider.value(
                  value: bloc,
                  child: const YouTubeUrlDialog(),
                ),
              ),
              Positioned(
                top: -14.h,
                right: -6.w,
                child: IconButton(
                  onPressed: () => context.pop(),
                  icon: Icon(
                    Icons.close,
                    size: 20.sp,
                    color: context.customTheme.textText1Inverse,
                  ),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
