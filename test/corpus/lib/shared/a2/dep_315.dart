import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_301.dart';
import 'dep_316.dart';
import 'dep_317.dart';
import 'dep_318.dart';
import 'dep_319.dart';
import 'dep_320.dart';
import 'dep_310.dart';
import 'dep_302.dart';

class ChatsBody extends StatefulWidget {
  const ChatsBody({super.key});

  @override
  State<ChatsBody> createState() => _ChatsBodyState();
}

class _ChatsBodyState extends State<ChatsBody> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll - currentScroll <= Config.loadMoreDistanceToTop) {
      context.read<ChatsBloc>().add(const ChatsEvent.load());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChatsBlocListener(
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<ChatsBloc>().add(const ChatsEvent.load(refresh: true));
          await Future<void>.delayed(Config.refereshDuration);
        },
        child: BlocBuilder<ChatsBloc, ChatsState>(
          buildWhen: (previous, current) {
            if (previous.actionStatus != current.actionStatus) {
              return true;
            }
            if (previous.matchesStatus != current.matchesStatus) {
              if (previous.status == current.status) {
                return false;
              }
            }
            return true;
          },
          builder: (context, state) {
            return CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: FilterWidget(
                    isLoading: state.status.isLoading,
                    bloc: ({required builder}) {
                      return BlocBuilder<ChatsBloc, ChatsState>(
                        buildWhen: (previous, current) =>
                            previous.filters.filter != current.filters.filter ||
                            current.filters.sort != previous.filters.sort ||
                            current.filters.sortDesc !=
                                previous.filters.sortDesc,
                        builder: (context, state) =>
                            builder(filters: state.filters),
                      );
                    },
                    onFilter: (item) {
                      context.read<ChatsBloc>().add(
                        ChatsEvent.filterChats(item),
                      );
                    },
                    onSort: () {
                      context.read<ChatsBloc>().add(
                        const ChatsEvent.toggleSort(),
                      );
                    },
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.only(left: 16.w, right: 16.h, top: 16.h),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      context.l10n.matches,
                      style: TextStyles.font15w900Spacing03W,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(height: 106.sp, child: const MatchesList()),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      context.l10n.messages,
                      style: TextStyles.font15w900Spacing03W,
                    ),
                  ),
                ),
                BlocSelector<
                  SubscriptionWatcherBloc,
                  SubscriptionWatcherState,
                  bool
                >(
                  selector: (state) {
                    return state.subscription.isPaid;
                  },
                  builder: (context, isPaid) {
                    if (state.chats.isEmpty && state.status.isLoading) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: AppLoadingIndicator(),
                      );
                    }
                    return SliverList.builder(
                      itemCount:
                          state.chats.length +
                          (state.status.isError
                              ? 0
                              : (state.hasMore
                                    ? state.chats.isEmpty
                                          ? 12
                                          : 6
                                    : 0)),
                      itemBuilder: (context, index) {
                        if (index >= state.chats.length) {
                          final key = ValueKey(
                            'chats-list-${state.chats.length - index}',
                          );
                          return SkeletonizerWidget(
                            key: key,
                            child: ChatItemWidget(
                              name: null,
                              onPressed: null,
                              lastMessage: null,
                              id: null,
                              image: null,
                              chatStatus: ChatStatus.normal,
                              profileStatus: ProfileStatus.normal,
                              match: 80,
                              messageStatus: LoadingStatus.loading,
                              isPaid: isPaid,
                            ),
                          );
                        }
                        final chat = state.chats.elementAt(index);
                        return Dismissible(
                          key: ValueKey('dismissible-${chat.id}'),
                          direction: DismissDirection.endToStart,
                          background: const SizedBox(),
                          secondaryBackground: ColoredBox(
                            color: Colors.red,
                            child: Padding(
                              padding: EdgeInsets.only(right: 20.w),
                              child: const Align(
                                alignment: Alignment.centerRight,
                                child: Icon(Icons.delete, color: Colors.white),
                              ),
                            ),
                          ),
                          onDismissed: (direction) {
                            if (chat.id == null) return;
                            context.read<ChatsBloc>().add(
                              ChatsEvent.deleteChat(chatId: chat.id!),
                            );
                          },
                          child: ChatItemWidget(
                            key: ValueKey(chat.id),
                            isPaid: isPaid,
                            hasUnreadMessage: chat.hasUnreadMessage,
                            onPressed: chat.chatStatus.removedHistory
                                ? null
                                : () async {
                                    if (chat.id == null) return;
                                    final chatBloc = context.read<ChatsBloc>()
                                      ..add(ChatsEvent.chatOpen(chat.id!));
                                    final result = await context
                                        .pushNamed<bool>(
                                          AppRoutes.chatMessages.name,
                                          queryParameters: {
                                            UrlParameters.isSendEnable:
                                                (chat.chatStatus ==
                                                        ChatStatus.normal)
                                                    .toString(),
                                          },
                                          pathParameters: {
                                            UrlParameters.chatId: chat.id
                                                .toString(),
                                          },
                                          extra: context.read<ChatsBloc>(),
                                        );
                                    if (result ?? false) {
                                      chatBloc.add(
                                        ChatsEvent.removeChat(chatId: chat.id!),
                                      );
                                    }
                                  },
                            name: chat.name,
                            lastMessage: chat.lastMessage,
                            id: chat.id,
                            image: chat.avatarUrl,
                            chatStatus: chat.chatStatus,
                            profileStatus: chat.profileStatus,
                            match: chat.match,
                            messageStatus: chat.messageStatus,
                          ),
                        );
                      },
                    );
                  },
                ),
                if (state.status.isError)
                  SliverFillRemaining(
                    fillOverscroll: true,
                    hasScrollBody: false,
                    child: TryAgainWidget(
                      onPressed: () {
                        context.read<ChatsBloc>().add(const ChatsEvent.load());
                      },
                      failure: state.failure,
                      title: context.l10n.couldntLoadPartnerForYou,
                    ),
                  )
                else if (state.chats.isEmpty && !state.status.isLoading)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        context.l10n.youHaveNoMessagesYet,
                        style: TextStyles.font15w500.copyWith(
                          color: appColorBlack,
                          letterSpacing: -0.3.w,
                          height: 7.5.h,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ),
                SliverSafeArea(
                  sliver: SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
