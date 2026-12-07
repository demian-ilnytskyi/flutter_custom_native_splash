import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class MatchesList extends StatefulWidget {
  const MatchesList({super.key});

  @override
  State<MatchesList> createState() => _MatchesListState();
}

class _MatchesListState extends State<MatchesList> {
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
      context.read<ChatsBloc>().add(const ChatsEvent.load(isMatchesMore: true));
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  static const _mockName = 'Umber ec';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatsBloc, ChatsState>(
      buildWhen: (previous, current) =>
          previous.matches != current.matches ||
          previous.matchesStatus != current.matchesStatus ||
          previous.fromCache != current.fromCache,
      builder: (context, state) {
        if (state.matchesStatus == LoadingStatus.loaded &&
            state.matches.isEmpty) {
          return Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 16.sp),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                context.l10n.noMatches,
                style: TextStyles.font15w500.copyWith(
                  letterSpacing: -0.3.w,
                  color: appColorBlack,
                ),
              ),
            ),
          );
        }
        final length = state.matches.length +
            (state.matchesStatus.isError
                ? 1
                : (state.hasMoreMatches ? (state.matches.isEmpty ? 6 : 4) : 0));
        return BlocSelector<SubscriptionWatcherBloc, SubscriptionWatcherState,
            bool>(
          selector: (state) {
            return state.subscription.isPaid;
          },
          builder: (context, isPaid) {
            return ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              scrollDirection: Axis.horizontal,
              controller: _scrollController,
              itemBuilder: (context, index) {
                if (state.matches.length <= index) {
                  if (state.matchesStatus.isError) {
                    return _ErrorItem(failure: state.matchesFailure);
                  } else {
                    return SkeletonizerWidget(
                      key: ValueKey(
                        'matches-list-${state.matches.length - index}',
                      ),
                      child: _MatchesItem(
                        profileStatus: ProfileStatus.normal,
                        name: _mockName,
                        isPaid: isPaid,
                        isRead: true,
                      ),
                    );
                  }
                }
                final item = state.matches.elementAt(index);
                return _MatchesItem(
                  key: ValueKey(item.id),
                  id: item.id,
                  name: item.name,
                  image: item.image,
                  profileStatus: item.profileStatus,
                  isPaid: isPaid,
                  isRead: item.isRead,
                );
              },
              itemCount: length,
            );
          },
        );
      },
    );
  }
}

class _MatchesItem extends StatelessWidget {
  const _MatchesItem({
    required this.isRead,
    required this.profileStatus,
    required this.isPaid,
    super.key,
    this.name,
    this.image,
    this.id,
  });
  final String? name;
  final String? image;
  final String? id;
  final ProfileStatus? profileStatus;
  final bool isPaid;
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88.sp,
      child: GestureDetector(
        key: ValueKey(id),
        onTap: id == null
            ? null
            : () {
                context.read<ChatsBloc>().add(
                      ChatsEvent.matchOpen(profileId: id!, isRead: isRead),
                    );
                context.pushNamed(
                  AppRoutes.newChat.name,
                  queryParameters: {UrlParameters.userId: id},
                  extra: context.read<ChatsBloc>(),
                );
              },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 8.sp),
          child: Column(
            spacing: 2.sp,
            children: [
              AvatarWidget(
                image: ImageFromFile(url: image),
                size: 70.sp,
                profileStatus: profileStatus,
                onlinePadding: EdgeInsets.only(top: 7.sp, right: 3.sp),
                isPaid: isPaid,
                child: isRead
                    ? null
                    : UnreadDot(
                        padding: EdgeInsets.only(right: 3.sp, top: 7.sp),
                      ),
              ),
              Text(
                name ?? context.l10n.anonymous,
                style: TextStyles.font16w600Height1.copyWith(
                  letterSpacing: -0.3.sp,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorItem extends StatelessWidget {
  const _ErrorItem({required this.failure});
  final SomeFailure? failure;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 250.w, minWidth: 88.w),
      child: GestureDetector(
        onTap: () {
          context.read<ChatsBloc>().add(
                const ChatsEvent.load(isMatchesMore: true),
              );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8),
          child: Column(
            spacing: 2.h,
            children: [
              IconButton(
                style: ButtonStyle(
                  fixedSize: const WidgetStatePropertyAll(Size(70, 70)),
                  backgroundColor: WidgetStatePropertyAll(
                    red.withValues(alpha: 0.1),
                  ),
                  shape: WidgetStatePropertyAll(
                    CircleBorder(
                      side: BorderSide(
                        color: red.withValues(alpha: 0.2),
                        width: 4.w,
                      ),
                    ),
                  ),
                ),
                onPressed: () {
                  context.read<ChatsBloc>().add(
                        const ChatsEvent.load(
                            isMatchesMore: true, refresh: true),
                      );
                },
                icon: const Center(
                  child: Icon(Icons.refresh_rounded, color: red, size: 32),
                ),
              ),
              FailureTextWidget(failure: failure, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }
}
