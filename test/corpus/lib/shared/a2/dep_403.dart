import 'package:flutter/material.dart';
import 'dep_280.dart';
import 'dep_398.dart';
import 'dep_404.dart';
import 'dep_405.dart';
import 'dep_319.dart';
import 'dep_320.dart';
import 'dep_310.dart';
import 'dep_302.dart';

class LikesBody extends StatefulWidget {
  const LikesBody({super.key});

  @override
  State<LikesBody> createState() => _LikesBodyState();
}

class _LikesBodyState extends State<LikesBody> {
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
      context.read<LikesWatcherBloc>().add(const LikesWatcherEvent.loadLikes());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LikesBlocListener(
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<LikesWatcherBloc>().add(
                const LikesWatcherEvent.loadLikes(refresh: true),
              );
          await Future<void>.delayed(Config.refereshDuration);
        },
        child: BlocBuilder<LikesWatcherBloc, LikesWatcherState>(
          buildWhen: (previous, current) =>
              previous.profiles.length != current.profiles.length ||
              previous.status != current.status ||
              previous.fromCache != current.fromCache,
          builder: (context, state) {
            return CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: FilterWidget(
                    isLoading: state.status.isLoading,
                    bloc: ({required builder}) {
                      return BlocBuilder<LikesWatcherBloc, LikesWatcherState>(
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
                      context.read<LikesWatcherBloc>().add(
                            LikesWatcherEvent.filterLikes(item),
                          );
                    },
                    onSort: () {
                      context.read<LikesWatcherBloc>().add(
                            const LikesWatcherEvent.toggleSort(),
                          );
                    },
                  ),
                ),
                if (state.profiles.isEmpty && state.status.isLoading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppLoadingIndicator(),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 4.w,
                        mainAxisSpacing: 4.h,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: state.profiles.length +
                          (state.status.isError
                              ? 0
                              : (state.hasMore
                                  ? state.profiles.isEmpty
                                      ? 12
                                      : 4
                                  : 0)),
                      itemBuilder: (context, index) {
                        if (index >= state.profiles.length) {
                          final key = ValueKey(
                            'likes-list-${state.profiles.length - index}',
                          );
                          return SkeletonizerWidget(
                            key: key,
                            child: const LikesProfileItem(
                              photo: '',
                              firstName: 'Willow go',
                              match: 80,
                              isLoadingValue: true,
                            ),
                          );
                        }
                        final profile = state.profiles[index];
                        return LikesProfileItem(
                          key: ValueKey(profile.id),
                          id: profile.id,
                          photo: profile.firstImage ?? '',
                          firstName:
                              profile.firstName ?? context.l10n.anonymous,
                          match: profile.match,
                          onBlocked: () => context.read<LikesWatcherBloc>().add(
                                LikesWatcherEvent.removeProfile(profile.id),
                              ),
                        );
                      },
                    ),
                  ),
                if (state.status.isError)
                  SliverFillRemaining(
                    fillOverscroll: true,
                    hasScrollBody: false,
                    child: TryAgainWidget(
                      onPressed: () {
                        context.read<LikesWatcherBloc>().add(
                              const LikesWatcherEvent.loadLikes(),
                            );
                      },
                      failure: state.failure,
                      title: context.l10n.couldntLoadPartnerForYou,
                    ),
                  )
                else if (state.profiles.isEmpty && !state.status.isLoading)
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    sliver: SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 2.h,
                          children: [
                            Text(
                              context.l10n.noLikesYet,
                              style: TextStyles.font15w500.copyWith(
                                color: appColorBlack,
                                letterSpacing: -0.3.w,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              context.l10n.noLikesYetSubtitle,
                              style: TextStyles.font15w400.copyWith(
                                color: appTextColorgrey,
                                letterSpacing: -0.3.w,
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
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
