import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Shows a dialog to choose how to apply changes to a recurring event.
/// Returns the selected scope or null if cancelled.
Future<RecurrenceUpdateScope?> showRecurrenceUpdateScopeDialog(
  BuildContext context,
) async {
  return showDialog<RecurrenceUpdateScope>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (ctx) => AlertDialog(
      backgroundColor: mainWhite,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: mainLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SvgPicture.asset(
                'assets/a5_calendar_view_94.svg',
                width: 32,
                height: 32,
                colorFilter: const ColorFilter.mode(mainText, BlendMode.srcIn),
              ),
            ),
            16.spaceH,
            Text(
              context.l10n.eventSaveRecurringTitle,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
              textAlign: TextAlign.center,
            ),
            8.spaceH,
            Text(
              context.l10n.eventSaveRecurringMessage,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: mainText2,
                    fontSize: 16,
                  ),
              textAlign: TextAlign.center,
            ),
            24.spaceH,
            GestureDetector(
              onTap: () =>
                  Navigator.of(ctx).pop(RecurrenceUpdateScope.thisOnly),
              child: Container(
                height: 43,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [mainText, mainText2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  context.l10n.eventSaveThisOnly,
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: mainWhite,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
            8.spaceH,
            SizedBox(
              height: 43,
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(ctx).pop(RecurrenceUpdateScope.all),
                style: OutlinedButton.styleFrom(
                  backgroundColor: mainLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: BorderSide.none,
                ),
                child: Text(
                  context.l10n.eventSaveAllSeries,
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: mainText,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
            8.spaceH,
            SizedBox(
              height: 43,
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: TextButton.styleFrom(
                  backgroundColor: mainLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  context.l10n.eventCancel,
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: mainText,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Shows a confirmation dialog before deleting a non-recurring event.
/// Returns true if user confirmed, false otherwise.
Future<bool> showDeleteEventConfirmDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (ctx) => AlertDialog(
      backgroundColor: mainWhite,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mainLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SvgPicture.asset(
                'assets/a5_calendar_view_95.svg',
                width: 32,
                height: 32,
                colorFilter: const ColorFilter.mode(
                  errorColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
            16.spaceH,
            Text(
              context.l10n.deleteEventConfirmTitle,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
              textAlign: TextAlign.center,
            ),
            8.spaceH,
            Text(
              context.l10n.deleteEventRecurringConfirmMessage,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: mainText2,
                    fontSize: 16,
                  ),
              textAlign: TextAlign.center,
            ),
            24.spaceH,
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(false),
                    child: Container(
                      height: 43,
                      decoration: BoxDecoration(
                        color: mainLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        context.l10n.eventCancel,
                        style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                              color: mainText,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                      ),
                    ),
                  ),
                ),
                12.spaceW,
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(true),
                    child: Container(
                      height: 43,
                      decoration: BoxDecoration(
                        color: errorColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        context.l10n.deleteEventConfirmYes,
                        style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                              color: mainWhite,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Shows a confirmation dialog before deleting a task (tasks panel).
/// Returns true if user confirmed, false otherwise.
Future<bool> showDeleteTaskConfirmDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (ctx) => AlertDialog(
      backgroundColor: mainWhite,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mainLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SvgPicture.asset(
                'assets/a5_calendar_view_95.svg',
                width: 32,
                height: 32,
                colorFilter: const ColorFilter.mode(
                  errorColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
            16.spaceH,
            Text(
              context.l10n.tasksDeleteConfirmTitle,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
              textAlign: TextAlign.center,
            ),
            8.spaceH,
            Text(
              context.l10n.tasksDeleteConfirmMessage,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: mainText2,
                    fontSize: 16,
                  ),
              textAlign: TextAlign.center,
            ),
            24.spaceH,
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(false),
                    child: Container(
                      height: 43,
                      decoration: BoxDecoration(
                        color: mainLight,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        context.l10n.eventCancel,
                        style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                              color: mainText,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                      ),
                    ),
                  ),
                ),
                12.spaceW,
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(true),
                    child: Container(
                      height: 43,
                      decoration: BoxDecoration(
                        color: errorColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        context.l10n.tasksDeleteConfirmYes,
                        style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                              color: mainWhite,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

/// Confirmation before deleting a user-created calendar and its events/tasks.
Future<bool> showDeleteCalendarConfirmDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (_) => const DeleteCalendarConfirmDialog(),
  );
  return result ?? false;
}

/// Shows a brief 'calendar deleted' dialog while [deleteAction] runs. If deletion
/// fails, the dialog closes immediately. On success, the dialog stays visible for
/// at least [minimumVisible] (default 2.5s) before closing.
Future<bool> runCalendarDeleteWithSuccessSplash(
  BuildContext context, {
  required Future<bool> Function() deleteAction,
  Duration minimumVisible = const Duration(milliseconds: 2500),
}) async {
  var deletionSucceeded = false;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: black.withValues(alpha: 0.5),
    builder: (dialogContext) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final sw = Stopwatch()..start();
        final success = await deleteAction();
        deletionSucceeded = success;
        if (!dialogContext.mounted) return;
        if (!success) {
          Navigator.of(dialogContext).pop();
          return;
        }
        final remaining = minimumVisible - sw.elapsed;
        if (remaining > Duration.zero) {
          await Future<void>.delayed(remaining);
        }
        if (dialogContext.mounted) {
          Navigator.of(dialogContext).pop();
        }
      });
      return const CalendarDeleteSuccessSplashDialog();
    },
  );
  return deletionSucceeded;
}

/// Shows a confirmation dialog for deleting a recurring event.
/// User can choose: delete only this occurrence, delete all in series, or cancel.
/// Returns [RecurrenceUpdateScope] if user chose an option, or null if cancelled.
Future<RecurrenceUpdateScope?> showDeleteRecurringEventConfirmDialog(
  BuildContext context,
) async {
  return showDialog<RecurrenceUpdateScope>(
    context: context,
    barrierColor: black.withValues(alpha: 0.5),
    builder: (ctx) => AlertDialog(
      backgroundColor: mainWhite,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mainLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SvgPicture.asset(
                'assets/a5_calendar_view_95.svg',
                width: 32,
                height: 32,
                colorFilter: const ColorFilter.mode(
                  errorColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
            16.spaceH,
            Text(
              context.l10n.deleteEventConfirmTitle,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
              textAlign: TextAlign.center,
            ),
            8.spaceH,
            Text(
              context.l10n.deleteEventRecurringConfirmMessage,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: mainText2,
                    fontSize: 16,
                  ),
              textAlign: TextAlign.center,
            ),
            24.spaceH,
            GestureDetector(
              onTap: () =>
                  Navigator.of(ctx).pop(RecurrenceUpdateScope.thisOnly),
              child: Container(
                height: 43,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: errorColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  context.l10n.deleteEventDeleteThisOnly,
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: mainWhite,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
            8.spaceH,
            SizedBox(
              height: 43,
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(ctx).pop(RecurrenceUpdateScope.all),
                style: OutlinedButton.styleFrom(
                  backgroundColor: mainLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: BorderSide.none,
                ),
                child: Text(
                  context.l10n.deleteEventDeleteAllSeries,
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: errorColor,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ),
            8.spaceH,
            SizedBox(
              height: 43,
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: TextButton.styleFrom(
                  backgroundColor: mainLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  context.l10n.eventCancel,
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: mainText,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Result of [showUnsavedEventChangesDialog].
enum UnsavedEventChangesAction { save, discard, cancel }

/// Same visual language as delete confirmation: icon tile, title, message, actions.
Future<UnsavedEventChangesAction?> showUnsavedEventChangesDialog(
  BuildContext context,
) async {
  return showDialog<UnsavedEventChangesAction>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (ctx) => AlertDialog(
      backgroundColor: mainWhite,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mainLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SvgPicture.asset(
                'assets/a5_calendar_view_94.svg',
                width: 32,
                height: 32,
                colorFilter: const ColorFilter.mode(mainText, BlendMode.srcIn),
              ),
            ),
            16.spaceH,
            Text(
              context.l10n.eventUnsavedChangesTitle,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
              textAlign: TextAlign.center,
            ),
            8.spaceH,
            Text(
              context.l10n.eventUnsavedChangesMessage,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: mainText2,
                    fontSize: 16,
                  ),
              textAlign: TextAlign.center,
            ),
            24.spaceH,
            GestureDetector(
              onTap: () =>
                  Navigator.of(ctx).pop(UnsavedEventChangesAction.save),
              child: Container(
                height: 43,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [mainText, mainText2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  context.l10n.eventUnsavedChangesSave,
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: mainWhite,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
            8.spaceH,
            SizedBox(
              height: 43,
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(ctx).pop(UnsavedEventChangesAction.discard),
                style: OutlinedButton.styleFrom(
                  backgroundColor: mainLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: BorderSide.none,
                ),
                child: Text(
                  context.l10n.eventUnsavedChangesDiscard,
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: errorColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
            8.spaceH,
            SizedBox(
              height: 43,
              width: double.infinity,
              child: TextButton(
                onPressed: () =>
                    Navigator.of(ctx).pop(UnsavedEventChangesAction.cancel),
                style: TextButton.styleFrom(
                  backgroundColor: mainLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  context.l10n.eventUnsavedChangesContinueEditing,
                  style: Theme.of(ctx).textTheme.labelLarge?.copyWith(
                        color: mainText,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
