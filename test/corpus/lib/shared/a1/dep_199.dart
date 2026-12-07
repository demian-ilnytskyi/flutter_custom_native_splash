import 'dart:async';

import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:formz/formz.dart';
import 'dep_57.dart';
import 'dep_59.dart';
import 'dep_6.dart';
import 'dep_200.dart';
import 'dep_201.dart';
import 'dep_202.dart';
import 'dep_203.dart';
import 'dep_166.dart';

class NotificationsBody extends StatefulWidget {
  const NotificationsBody({
    super.key,
    this.targetNotificationUid,
    this.targetTitle,
  });

  final String? targetNotificationUid;
  final String? targetTitle;

  @override
  State<NotificationsBody> createState() => _NotificationsBodyState();
}

class _NotificationsBodyState extends State<NotificationsBody> {
  static const _loadMoreDistance = 300.0;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  late final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _itemKeys = {};
  String? _highlightedUid;
  Timer? _highlightTimer;
  bool _hasScrolledToTarget = false;

  static final _mockItem = UserNotificationModel(
    uid: '',
    title: 'Olive vale foxtrot mike tango ',
    body: 'Linen slate charlie juliet quebec ',
    sentAt: DateTime(2026),
  );

  @override
  void initState() {
    super.initState();
    if (getIt.isRegistered<NotificationRepository>()) {
      _messageSubscription =
          getIt<NotificationRepository>().onForegroundMessage.listen((_) {
        if (mounted) {
          context.read<UserNotificationsCubit>().loadMore(refresh: true);
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _scrollToTargetIfNeeded(
            context.read<UserNotificationsCubit>().state.items);
      }
    });
  }

  void _scrollToTargetIfNeeded(List<UserNotificationModel> items) {
    if (_hasScrolledToTarget || items.isEmpty) return;
    if ((widget.targetNotificationUid == null ||
            widget.targetNotificationUid!.isEmpty) &&
        (widget.targetTitle == null || widget.targetTitle!.isEmpty)) {
      return;
    }

    UserNotificationModel? target;
    if (widget.targetNotificationUid != null &&
        widget.targetNotificationUid!.isNotEmpty) {
      for (final item in items) {
        if (item.uid == widget.targetNotificationUid) {
          target = item;
          break;
        }
      }
    }
    if (target == null &&
        widget.targetTitle != null &&
        widget.targetTitle!.isNotEmpty) {
      for (final item in items) {
        if (item.title == widget.targetTitle) {
          target = item;
          break;
        }
      }
    }

    if (target != null) {
      _hasScrolledToTarget = true;
      setState(() {
        _highlightedUid = target!.uid;
      });
      _highlightTimer?.cancel();
      _highlightTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _highlightedUid = null;
          });
        }
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final keyContext = _itemKeys[target!.uid]?.currentContext;
        if (keyContext != null) {
          Scrollable.ensureVisible(
            keyContext,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            alignment: 0.2,
          );
        } else if (_scrollController.hasClients) {
          final index = items.indexOf(target);
          if (index >= 0) {
            final approxOffset = (index * 90.0)
                .clamp(0.0, _scrollController.position.maxScrollExtent);
            _scrollController.animateTo(
              approxOffset,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            );
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _highlightTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<UserNotificationsCubit>();
    final padding = EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h);
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification &&
            notification.depth == 0) {
          final metrics = notification.metrics;
          if (metrics.maxScrollExtent - metrics.pixels <= _loadMoreDistance) {
            cubit.loadMore();
          }
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: () => cubit.loadMore(refresh: true),
        child: BlocConsumer<UserNotificationsCubit, UserNotificationsState>(
          listener: (context, state) {
            _scrollToTargetIfNeeded(state.items);
          },
          builder: (context, state) {
            final isFailure = state.status.isFailure;
            if (state.items.isEmpty && (isFailure || !state.hasMore)) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: padding,
                children: [
                  if (isFailure)
                    NotificationsTryAgain(
                      message: state.errorMessage,
                      onPressed: cubit.loadMore,
                    )
                  else
                    const NotificationsEmptyState(),
                  SafeArea(child: SizedBox(height: 16.h)),
                ],
              );
            }
            final extra = state.hasMore
                ? (isFailure ? 1 : (state.items.isEmpty ? 6 : 3))
                : 0;
            return ListView.separated(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding,
              itemCount: state.items.length + extra + 1,
              separatorBuilder: (_, __) => SizedBox(height: 8.h),
              itemBuilder: (context, index) {
                if (index == state.items.length + extra) {
                  return SafeArea(child: SizedBox(height: 16.h));
                }
                if (index >= state.items.length) {
                  if (isFailure) {
                    return NotificationsTryAgain(
                      message: state.errorMessage,
                      onPressed: cubit.loadMore,
                    );
                  }
                  return SkeletonizerWidget(
                      child: NotificationTile(item: _mockItem));
                }
                final item = state.items[index];
                return KeyedSubtree(
                  key: _itemKeys.putIfAbsent(item.uid, GlobalKey.new),
                  child: NotificationTile(
                    item: item,
                    isHighlighted: item.uid == _highlightedUid,
                    onTap: () => cubit.open(item),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
