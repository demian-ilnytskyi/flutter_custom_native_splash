import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_497.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';

class PermissionBody extends StatelessWidget {
  const PermissionBody({
    required this.failure,
    required this.appName,
    super.key,
  });
  final SomeFailure failure;
  final String appName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayAppName = appName.isEmpty ? l10n.appLabel : appName;

    // --- LOCAL STYLE TOKENS (No dependency on AppTheme/AppTextStyle) ---
    final primaryColor = isDark
        ? const Color(0xFF5DBAB2)
        : const Color(0xFF0D9488); // Teal 600 equivalent
    final fieldFillColor =
        isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF8FAFC);
    final borderColor =
        isDark ? Colors.white.withValues(alpha: 0.1) : const Color(0xFFE2E8F0);

    final titleColor =
        isDark ? Colors.white : const Color(0xFF0F172A); // Slate 900
    final bodyColor = isDark
        ? Colors.white.withValues(alpha: 0.7)
        : const Color(0xFF475569); // Slate 600

    // Determine icon and text based on failure
    final IconData iconData;
    final String title;
    final String description;
    final List<String> steps;

    switch (failure) {
      case SomeFailure.cameraPermissionDenied:
        iconData = Icons.camera_enhance_rounded;
        title = l10n.cameraPermissionsDialogTitle;
        description = l10n.cameraPermissionsDialogDescription(displayAppName);
        steps = (Platform.isIOS
                ? l10n.cameraPermissionsDialogStepsIOS(displayAppName)
                : l10n.cameraPermissionsDialogStepsAndroid(displayAppName))
            .split('|');
      case SomeFailure.microphonePermissionDenied:
        iconData = Icons.mic_rounded;
        title = l10n.microphonePermissionsDialogTitle;
        description =
            l10n.microphonePermissionsDialogDescription(displayAppName);
        steps = (Platform.isIOS
                ? l10n.microphonePermissionsDialogStepsIOS(displayAppName)
                : l10n.microphonePermissionsDialogStepsAndroid(
                    displayAppName,
                  ))
            .split('|');
      case SomeFailure.galleryPermissionDenied:
        iconData = Icons.photo_library_rounded;
        title = l10n.galleryPermissionsDialogTitle;
        description = l10n.galleryPermissionsDialogDescription(displayAppName);
        steps = (Platform.isIOS
                ? l10n.galleryPermissionsDialogStepsIOS(displayAppName)
                : l10n.galleryPermissionsDialogStepsAndroid(displayAppName))
            .split('|');
      case SomeFailure.locationPermisionDenied:
      case SomeFailure.locationPermissionError:
        iconData = Icons.location_on_rounded;
        title = l10n.locationPermissionsDialogTitle;
        description = l10n.locationPermissionsDialogDescription(displayAppName);
        steps = (Platform.isIOS
                ? l10n.locationPermissionsDialogStepsIOS(displayAppName)
                : l10n.locationPermissionsDialogStepsAndroid(displayAppName))
            .split('|');
      case SomeFailure.permission:
      case _:
        iconData = Icons.settings_applications_rounded;
        title = l10n.permissionError;
        description = l10n.otherPermissionDenied;
        steps = l10n.otherPermissionSteps(displayAppName).split('|');
    }

    return BlocListener<AppStateBloc, AppStateState>(
      listenWhen: (previous, current) =>
          previous.appState != current.appState &&
          current.appState == AppState.open &&
          previous.isOpeningSettings,
      listener: (context, state) {
        context.pop(true);
      },
      child: Padding(
        padding: EdgeInsets.all(24.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            /// 1. HEADER (ICON + TITLE)
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(12.r),
                    child: Icon(
                      iconData,
                      size: 28.sp,
                      color: primaryColor,
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 16.h),

            /// 2. DESCRIPTION
            Text(
              description,
              style: TextStyle(
                fontSize: 14.sp,
                color: bodyColor,
                height: 1.5,
                fontWeight: FontWeight.w400,
              ),
            ),

            if (steps.isNotEmpty) ...[
              SizedBox(height: 20.h),

              /// 3. INSTRUCTIONS
              DecoratedBox(
                decoration: BoxDecoration(
                  color: fieldFillColor,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: borderColor,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16.r),
                  child: PermissionInstructionList(
                    steps: steps,
                    primaryColor: primaryColor,
                    titleColor: titleColor,
                  ),
                ),
              ),
            ],

            SizedBox(height: 28.h),

            /// 4. ACTIONS
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => context.pop(false),
                    style: ButtonStyle(
                      foregroundColor: WidgetStatePropertyAll(bodyColor),
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(vertical: 14.h),
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                    child: Text(
                      l10n.cancel,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () {
                      context
                          .read<AppStateBloc>()
                          .add(const OpenAppSettingsEvent());
                    },
                    style: ButtonStyle(
                      backgroundColor: WidgetStatePropertyAll(primaryColor),
                      foregroundColor:
                          const WidgetStatePropertyAll(Colors.white),
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(vertical: 14.h),
                      ),
                      elevation: const WidgetStatePropertyAll(0),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                    child: Text(
                      l10n.openSettings,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
