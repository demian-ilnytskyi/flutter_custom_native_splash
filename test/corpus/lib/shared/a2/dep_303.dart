import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_295.dart';
import 'dep_304.dart';
import 'dep_305.dart';
import 'dep_306.dart';
import 'dep_307.dart';
import 'dep_308.dart';
import 'dep_309.dart';
import 'dep_310.dart';
import 'dep_311.dart';

class MessagesAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MessagesAppBar({this.userId, super.key});

  static const _mockChatName = 'Vale foxtrot ';
  final String? userId;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: SafeArea(
        child: NetworkBannerWidget(
          child: Align(
            alignment: Alignment.topCenter,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: searchFieldColor, width: 1.w),
                ),
              ),
              child: BlocBuilder<ChatMessagesBloc, ChatMessagesState>(
                buildWhen: (previous, current) =>
                    previous.chatStatus != current.chatStatus ||
                    previous.chatFromCache != current.chatFromCache,
                builder: (context, state) {
                  final isLoading = state.chatStatus.isLoading;
                  return SkeletonizerWidget(
                    isLoading: isLoading,
                    child: Row(
                      children: [
                        BackButtonWidget(
                          pathName: AppRoutes.chats.name,
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.goNamed(AppRoutes.chats.name);
                            }
                          },
                        ),
                        SizedBox(width: 24.w),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              final currentUserId = context
                                  .read<UserWatcherBloc>()
                                  .state
                                  .user
                                  .id;
                              final otherUserId =
                                  userId ??
                                  state.chat?.membersIds.firstWhereOrNull(
                                    (id) => id != currentUserId,
                                  );
                              if (otherUserId != null) {
                                context.pushNamed(
                                  AppRoutes.profileDetails.name,
                                  pathParameters: {
                                    UrlParameters.userId: otherUserId,
                                  },
                                );
                              }
                            },
                            child: Row(
                              spacing: 8.w,
                              children: [
                                if (state.chat?.avatarUrl != null || isLoading)
                                  BlocSelector<
                                    SubscriptionWatcherBloc,
                                    SubscriptionWatcherState,
                                    bool
                                  >(
                                    selector: (state) {
                                      return state.subscription.isPaid;
                                    },
                                    builder: (context, isPaid) {
                                      return AvatarWidget(
                                        image: ImageFromFile(
                                          url: state.chat?.avatarUrl,
                                        ),
                                        size: 32.sp,
                                        profileStatus:
                                            state.chat?.profileStatus,
                                        onlinePadding: EdgeInsets.zero,
                                        isPaid: isPaid,
                                      );
                                    },
                                  ),
                                Expanded(
                                  child: Text(
                                    state.chat?.name ??
                                        (isLoading
                                            ? _mockChatName
                                            : context.l10n.chat),
                                    style: TextStyles.font16w600.copyWith(
                                      color: appColorBlack,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (state.chat?.match != null || isLoading)
                          ScoreCircle2(
                            score: state.chat?.match ?? 80,
                            size: 32.r,
                            progressColor: newappcolor,
                            backgroundColor: Colors.transparent,
                          ),

                        if (state.chat?.chatStatus == ChatStatus.normal)
                          IconButton(
                            onPressed: () async {
                              final chatId = state.chat?.id;
                              if (chatId != null || userId != null) {
                                final bloc = context.read<ChatMessagesBloc>();
                                final events = await context
                                    .pushNamed<List<EventModel>>(
                                      AppRoutes.eventsDialog.name,
                                      pathParameters: {
                                        UrlParameters.chatId:
                                            chatId?.toString() ?? 'Wil',
                                      },
                                      queryParameters: userId == null
                                          ? {}
                                          : {UrlParameters.userId: userId},
                                    );
                                if (events?.isNotEmpty ?? false) {
                                  bloc.add(
                                    ChatMessagesEvent.eventsMessageSent(
                                      events!,
                                    ),
                                  );
                                }
                              }
                            },
                            style: ButtonStyle(
                              padding: WidgetStatePropertyAll(
                                EdgeInsets.all(10.r),
                              ),
                            ),
                            icon: SvgImageWidget(
                              'assets/a2_chat_messages_screen_75.svg',
                              size: 24.sp,
                              color: appColorBlack,
                            ),
                          ),
                        IconButton(
                          onPressed: state.chat?.id == null && userId == null
                              ? null
                              : () {
                                  context.dialog.menuActionsDialog(
                                    onReport: ({required fromUnmatch}) {
                                      if (!fromUnmatch) {
                                        if (context.mounted) {
                                          context.pop(true);
                                        } else {
                                          router.pop(true);
                                        }
                                      }
                                    },
                                    onUnmatched: () {
                                      if (context.mounted) {
                                        context.pop(true);
                                      } else {
                                        router.pop(true);
                                      }
                                    },
                                    onBlock: () {
                                      if (context.mounted) {
                                        context.pop(true);
                                      } else {
                                        router.pop(true);
                                      }
                                    },
                                    name: state.chat?.name
                                        ?.split(', ')
                                        .firstOrNull,
                                    chatId: state.chat?.id,
                                    profileId: userId,
                                  );
                                },
                          style: ButtonStyle(
                            padding: WidgetStatePropertyAll(
                              EdgeInsets.only(
                                top: 10.h,
                                bottom: 10.h,
                                right: 16.w,
                              ),
                            ),
                            shape: const WidgetStatePropertyAll(
                              RoundedRectangleBorder(),
                            ),
                          ),
                          icon: SvgImageWidget(
                            'assets/a2_chat_messages_screen_76.svg',
                            size: 24.sp,
                            color: appColorBlack,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size(double.infinity, 44.h);
}
