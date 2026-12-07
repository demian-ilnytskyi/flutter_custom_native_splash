import 'dart:async';
import 'package:flutter/material.dart';

/// Manages a FIFO queue of dialogs across the app, ensuring that only one
/// dialog is displayed at a time. If a dialog is triggered while another
/// is open (or while a native permission prompt is active), it waits in
/// queue and only opens after the previous dialog has finished and closed.
class DialogQueue {
  DialogQueue._();

  static bool _isOpen = false;
  static bool _isRequestingNative = false;
  static bool _isTransitioning = false;
  static final List<VoidCallback> _whenClosed = [];
  static final Set<String> _activeTags = <String>{};
  static final List<_QueuedDialog<dynamic>> _queue = [];

  /// Duration to wait between consecutive dialogs to ensure Navigator pop
  /// animations settle completely before the next dialog mounts.
  @visibleForTesting
  static Duration transitionDelay = const Duration(milliseconds: 50);

  /// True if a Flutter dialog managed by [DialogQueue] is currently open.
  static bool get isOpen => _isOpen;

  /// True if a native permission request is currently running.
  static bool get isRequestingNative => _isRequestingNative;

  /// True if a dialog transition is currently in progress.
  static bool get isTransitioning => _isTransitioning;

  /// True if either a dialog is open, a native prompt is in progress,
  /// or a dialog transition is waiting to settle.
  static bool get isBusy => _isOpen || _isRequestingNative || _isTransitioning;

  /// Number of dialogs currently queued waiting to be displayed.
  static int get queueLength => _queue.length;

  /// Runs [action] once the queue is completely idle (no dialog open,
  /// no native request in progress, no pending queued dialogs).
  static void whenIdle(VoidCallback action) {
    if (isBusy || _queue.isNotEmpty) {
      _whenClosed.add(action);
      return;
    }
    action();
  }

  /// Manually release busy state if needed (e.g. for testing or recovery).
  static void markClosed() {
    _isOpen = false;
    _releaseWaiters();
    _processNext();
  }

  static void finishNativeRequest() {
    _isRequestingNative = false;
    _releaseWaiters();
    _processNext();
  }

  static void _releaseWaiters() {
    if (isBusy || _queue.isNotEmpty) return;
    final pending = List<VoidCallback>.of(_whenClosed);
    _whenClosed.clear();
    for (final action in pending) {
      action();
    }
  }

  /// Shows a dialog through the queue.
  ///
  /// If the queue is currently idle (no dialog open, no transition, no native
  /// request, and empty queue), the dialog opens immediately via [show].
  ///
  /// If another dialog is already open or pending, this dialog is enqueued.
  /// It will only open after preceding dialogs close.
  ///
  /// If [tag] is provided and [duplicateGuard] is true:
  /// if a dialog with [tag] is already open or already queued, the duplicate
  /// request immediately returns `null` without adding to the queue.
  static Future<T?> show<T>(
    BuildContext context,
    Future<T?> Function() show, {
    String? tag,
    bool duplicateGuard = false,
  }) async {
    if (tag != null && duplicateGuard && _activeTags.contains(tag)) {
      return null;
    }

    if (tag != null) {
      _activeTags.add(tag);
    }

    if (!isBusy && _queue.isEmpty) {
      return _runDialog<T>(context, show, tag);
    }

    final completer = Completer<T?>();
    _queue.add(
      _QueuedDialog<T>(
        context: context,
        show: show,
        completer: completer,
        tag: tag,
      ),
    );
    return completer.future;
  }

  static Future<T?> _runDialog<T>(
    BuildContext context,
    Future<T?> Function() show,
    String? tag,
  ) async {
    if (!context.mounted) {
      if (tag != null) _activeTags.remove(tag);
      _releaseWaiters();
      _processNext();
      return null;
    }

    _isOpen = true;
    try {
      return await show();
    } finally {
      _isOpen = false;
      if (tag != null) {
        _activeTags.remove(tag);
      }
      _releaseWaiters();
      _processNext();
    }
  }

  static void _processNext() {
    if (_isOpen || _isRequestingNative || _isTransitioning) return;
    if (_queue.isEmpty) {
      _releaseWaiters();
      return;
    }

    _isTransitioning = true;
    Future<void>.delayed(transitionDelay, () async {
      _isTransitioning = false;
      if (_isOpen || _isRequestingNative) return;
      if (_queue.isEmpty) {
        _releaseWaiters();
        return;
      }

      final next = _queue.removeAt(0);
      if (!next.context.mounted) {
        if (next.tag != null) _activeTags.remove(next.tag);
        next.completer.complete(null);
        _processNext();
        return;
      }

      _isOpen = true;
      try {
        final result = await next.show();
        next.completer.complete(result);
      } catch (e, st) {
        next.completer.completeError(e, st);
      } finally {
        _isOpen = false;
        if (next.tag != null) _activeTags.remove(next.tag);
        _releaseWaiters();
        _processNext();
      }
    });
  }

  /// Run a native request (e.g. system permission prompt) preventing any
  /// Flutter dialog from presenting over the native UI.
  static Future<T?> runNativeGuarded<T>(Future<T> Function() request) async {
    if (_isRequestingNative) return null;
    _isRequestingNative = true;
    try {
      return await request();
    } finally {
      finishNativeRequest();
    }
  }

  @visibleForTesting
  static void resetForTesting() {
    _isOpen = false;
    _isRequestingNative = false;
    _isTransitioning = false;
    _whenClosed.clear();
    _activeTags.clear();
    for (final item in _queue) {
      if (!item.completer.isCompleted) {
        item.completer.complete(null);
      }
    }
    _queue.clear();
    transitionDelay = const Duration(milliseconds: 50);
  }
}

class _QueuedDialog<T> {
  _QueuedDialog({
    required this.context,
    required this.show,
    required this.completer,
    this.tag,
  });

  final BuildContext context;
  final Future<T?> Function() show;
  final Completer<T?> completer;
  final String? tag;
}

/// A drop-in replacement for Flutter's [showDialog] that delegates to [DialogQueue],
/// ensuring dialogs never stack or close each other and wait sequentially.
Future<T?> showQueuedDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useSafeArea = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  TraversalEdgeBehavior? traversalEdgeBehavior,
  String? tag,
  bool duplicateGuard = false,
}) =>
    DialogQueue.show<T>(
      context,
      () => showDialog<T>(
        context: context,
        builder: builder,
        barrierDismissible: barrierDismissible,
        barrierColor: barrierColor,
        barrierLabel: barrierLabel,
        useSafeArea: useSafeArea,
        useRootNavigator: useRootNavigator,
        routeSettings: routeSettings,
        anchorPoint: anchorPoint,
        traversalEdgeBehavior: traversalEdgeBehavior,
      ),
      tag: tag,
      duplicateGuard: duplicateGuard,
    );
