import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_295.dart';
import 'dep_298.dart';
import 'dep_299.dart';
import 'dep_300.dart';
import 'dep_301.dart';
import 'dep_302.dart';

class ChatMessagesBody extends StatelessWidget {
  const ChatMessagesBody({
    required this.chatsBloc,
    required this.userId,
    super.key,
  });
  final ChatsBloc? chatsBloc;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    return ChatMessagesBlocListener(
      chatsBloc: chatsBloc,
      userId: userId,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollUpdateNotification &&
              notification.depth == 0) {
            final metrics = notification.metrics;

            final distanceToTop = metrics.maxScrollExtent - metrics.pixels;

            if (distanceToTop <= Config.loadMoreDistanceToTop) {
              context.read<ChatMessagesBloc>().add(
                const ChatMessagesEvent.loadChatMessages(),
              );
            }
          }

          return false;
        },
        child: BlocConsumer<ChatMessagesBloc, ChatMessagesState>(
          listenWhen: (previous, current) =>
              previous.chat?.chatStatus != current.chat?.chatStatus ||
              previous.fromCache != current.fromCache,
          listener: (context, state) {
            if (state.chat?.chatStatus.removedHistory ?? false) {
              context.goNamed(AppRoutes.chats.name);
            }
          },
          builder: (context, state) {
            final itemsLength =
                state.chatItems.length +
                (state.status.isError
                    ? 0
                    : (state.hasMore ? (state.messages.isEmpty ? 8 : 4) : 0));
            return CustomScrollView(
              reverse: true,
              slivers: [
                if (state.chat?.chatStatus == ChatStatus.normal)
                  BlocSelector<ChatMessagesBloc, ChatMessagesState, bool>(
                    selector: (state) => state.selectedFiles.isNotEmpty,
                    builder: (context, hasFiles) {
                      return SliverPersistentHeader(
                        pinned: true,
                        delegate: SendMessageSectionWidget(
                          hasSelectedFiles: hasFiles,
                          bottomSafeAreaPadding: MediaQuery.viewPaddingOf(
                            context,
                          ).bottom,
                        ),
                      );
                    },
                  ),
                SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  sliver:
                      BlocSelector<UserWatcherBloc, UserWatcherState, String>(
                        selector: (state) {
                          return state.user.id;
                        },
                        builder: (context, userId) {
                          return MessagesList(
                            itemsLength: itemsLength,
                            chatItems: state.chatItems,
                            userId: userId,
                            eventsMap: state.events,
                          );
                        },
                      ),
                ),
                if (state.status.isError)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: TryAgainWidget(
                      failure: state.failure,
                      title: context.l10n.error,
                      onPressed: () => context.read<ChatMessagesBloc>().add(
                        const ChatMessagesEvent.loadChatMessages(),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
