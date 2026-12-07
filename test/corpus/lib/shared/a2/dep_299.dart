import 'dart:math';

import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class MessagesList extends StatelessWidget {
  const MessagesList({
    required this.eventsMap,
    required this.itemsLength,
    required this.chatItems,
    required this.userId,
    super.key,
  });
  final int itemsLength;
  final List<ChatListItem> chatItems;
  final Map<int, EventModel> eventsMap;
  final String userId;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = screenWidth * 0.7;
    return SliverList.separated(
      separatorBuilder: (context, index) {
        return SizedBox(height: 4.h);
      },
      itemCount: itemsLength,
      itemBuilder: (context, index) {
        if (index >= chatItems.length) {
          final itemCenter = (itemsLength - chatItems.length) / 2;
          final currentIndex = index - chatItems.length;
          final isCurrentUser = itemCenter > currentIndex;
          return SkeletonizerWidget(
            key: ValueKey('message_$currentIndex'),
            child: ChatMessageWidget(
              message: MessageModel(
                id: '',
                senderId: isCurrentUser ? userId : 'Willo',
                text: generateRandomSkeletonText(),
                chatId: 0,
              ),
              isCurrentUser: isCurrentUser,
              maxWidth: maxWidth,
              event: null,
              eventIsLoading: false,
              currentUserId: userId,
            ),
          );
        }
        final item = chatItems.elementAt(index);

        return switch (item) {
          MessageItem(:final message) => ChatMessageWidget(
              key: ValueKey(message.id),
              message: message,
              isCurrentUser: message.isMe(userId),
              maxWidth: maxWidth,
              currentUserId: userId,
              onRetry: () {
                context.read<ChatMessagesBloc>().add(
                      ChatMessagesEvent.sentMessage(message),
                    );
              },
              eventIsLoading: !eventsMap.containsKey(message.eventId),
              event: eventsMap[message.eventId],
            ),
          DateHeaderItem(:final date) => Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Center(
                child: Text(
                  date,
                  style:
                      TextStyles.font14w300.copyWith(color: newdatecolorchat),
                ),
              ),
            ),
        };
      },
    );
  }

  String generateRandomSkeletonText() {
    final random = Random();
    final length = 20 + random.nextInt(100);
    return 'a' * length;
  }
}
