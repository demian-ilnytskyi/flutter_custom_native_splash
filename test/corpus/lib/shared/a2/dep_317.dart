import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ChatItemWidget extends StatelessWidget {
  const ChatItemWidget({
    required this.name,
    required this.lastMessage,
    required this.id,
    required this.image,
    required this.chatStatus,
    required this.profileStatus,
    required this.match,
    required this.messageStatus,
    required this.onPressed,
    required this.isPaid,
    this.hasUnreadMessage = false,
    this.button,
    super.key,
  });
  final String? name;
  final MessageModel? lastMessage;
  final String? image;
  final int? id;
  final ChatStatus chatStatus;
  final ProfileStatus? profileStatus;
  final double? match;
  final LoadingStatus messageStatus;
  final void Function()? onPressed;
  final bool isPaid;
  final bool hasUnreadMessage;
  final Widget Function(Widget child)? button;

  @override
  Widget build(BuildContext context) {
    final notEmptyMessage = lastMessage?.text.isNotEmpty ?? false;
    final isTerminated = chatStatus == ChatStatus.terminated;

    final content = Row(
      spacing: 12.w,
      children: [
        AvatarWidget(
          image: ImageFromFile(url: image),
          size: 48.r,
          profileStatus: profileStatus,
          isPaid: isPaid,
          child: hasUnreadMessage && !chatStatus.removedHistory
              ? const UnreadDot()
              : null,
        ),
        Expanded(
          child: Column(
            spacing: 4.h,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isTerminated || name != null)
                Row(
                  spacing: 4.w,
                  children: [
                    Flexible(
                      child: Text(
                        name ?? context.l10n.anonymous,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.font16w600Height1.copyWith(
                          color: appColorBlack,
                        ),
                      ),
                    ),
                    if (chatStatus != ChatStatus.unmatched)
                      SvgPicture.asset(
                        'assets/a2_chats_view_77.svg',
                        width: 20.w,
                        height: 20.h,
                      ),
                    if (match != null) PercentageBar(percentage: match!),
                  ],
                ),
              SkeletonizerWidget(
                isLoading:
                    messageStatus.isLoading && chatStatus == ChatStatus.normal,
                child: _MessagePreview(
                  lastMessage: lastMessage,
                  notEmptyMessage: notEmptyMessage,
                  messageStatus: messageStatus,
                  chatStatus: chatStatus,
                  name: name,
                  hasUnreadMessage: hasUnreadMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (button != null) {
      return button!(content);
    }

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        shape: const RoundedRectangleBorder(),
      ),
      child: content,
    );
  }
}

class _MessagePreview extends StatelessWidget {
  const _MessagePreview({
    required this.lastMessage,
    required this.notEmptyMessage,
    required this.messageStatus,
    required this.chatStatus,
    required this.hasUnreadMessage,
    this.name,
  });
  final MessageModel? lastMessage;
  final bool notEmptyMessage;
  final LoadingStatus messageStatus;
  final ChatStatus chatStatus;
  final String? name;
  final bool hasUnreadMessage;

  static const mockMessage =
      'Quartz alpha hotel oscar victor cedar jade river bravo indi'
      'Haven pearl willow golf n';

  @override
  Widget build(BuildContext context) {
    String? text;
    switch (chatStatus) {
      case ChatStatus.unmatched:
        text = context.l10n.userDisconnectedFromYou(
          name ?? context.l10n.anonymous,
        );
      case ChatStatus.paused:
        text = context.l10n.pausedUserAccount(name ?? context.l10n.anonymous);
      case ChatStatus.pausedByAdmin:
        text = context.l10n.pausedByAdminUserAccount(
          name ?? context.l10n.anonymous,
        );
      case ChatStatus.removed:
        text = context.l10n.removedByAdminUserAccount(
          name ?? context.l10n.anonymous,
        );
      case ChatStatus.terminated:
        text = context.l10n.userHasTerminatedAccount;
      case ChatStatus.normal:
        text = null;
    }
    if (text != null) {
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyles.font14w400Height1.copyWith(
          color: hasUnreadMessage ? appColorBlack : hintColor,
          fontWeight: FontWeight.w400,
        ),
      );
    }

    final Widget? leftWidget;
    if (!notEmptyMessage && (lastMessage?.isVoiceMessage ?? false)) {
      leftWidget = Padding(
        padding: EdgeInsets.only(right: 4.w),
        child: SvgImageWidget(
          'assets/a2_chat_messages_screen_70.svg',
          size: 16.sp,
          color: hintColor,
        ),
      );
    } else if (!notEmptyMessage &&
        (lastMessage?.files?.any((element) => element.type.isImage) ?? false)) {
      leftWidget = Padding(
        padding: EdgeInsets.only(right: 4.w),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: NetworkImageWidget(
            imageUrl: lastMessage!.files
                ?.firstWhereOrNull((element) => element.type.isImage)
                ?.downloadURL,
            size: 16.sp,
            fit: BoxFit.cover,
          ),
        ),
      );
    } else if (!notEmptyMessage && (lastMessage?.eventId != null)) {
      leftWidget = Padding(
        padding: EdgeInsets.only(right: 4.w),
        child: SvgImageWidget(
          'assets/a2_chat_messages_screen_75.svg',
          size: 16.sp,
          color: hintColor,
        ),
      );
    } else {
      leftWidget = null;
    }

    final textWidget = Text(
      notEmptyMessage
          ? lastMessage!.text
          : messageStatus.isLoading
              ? mockMessage
              : lastMessage?.isVoiceMessage ?? false
                  ? context.l10n.voiceMessage
                  : (lastMessage?.files
                              ?.any((element) => element.type.isImage) ??
                          false)
                      ? context.l10n.photo
                      : lastMessage?.eventId != null
                          ? context.l10n.calendarEvent
                          : lastMessage != null
                              ? context.l10n.thisMessageWasDeleted
                              : context.l10n.notHaveMessageYet,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyles.font14w400Height1.copyWith(
        color: hasUnreadMessage ? appColorBlack : hintColor,
        fontWeight: hasUnreadMessage ? FontWeight.bold : FontWeight.w400,
      ),
    );
    if (leftWidget == null) {
      return textWidget;
    } else {
      return Row(
        children: [
          leftWidget,
          Expanded(child: textWidget),
        ],
      );
    }
  }
}
