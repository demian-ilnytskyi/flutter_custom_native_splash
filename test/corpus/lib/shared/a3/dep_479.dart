import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_477.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';

class HomeBody extends StatelessWidget {
  const HomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      key: TutorialKeys.homeFeedKey,
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification &&
            notification.depth == 0) {
          final metrics = notification.metrics;
          final distanceToTop = metrics.maxScrollExtent - metrics.pixels;

          if (distanceToTop <= Config.loadMoreDistanceToTop) {
            context.read<HomeBloc>().add(const HomeEvent.loadMore());
          }
        }
        return false;
      },
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state.status.isError && state.cards.isEmpty) {
            return TryAgainWidget(
              onPressed: () {
                context.read<HomeBloc>().add(const HomeEvent.loadMore());
              },
              failure: state.failure,
            );
          }

          if (state.status.isLoaded && state.cards.isEmpty) {
            return Center(
              child: Text(context.l10n.noCardsFound),
            );
          }

          final itemCount = state.cards.length +
              (state.status.isLoading
                  ? (state.cards.isEmpty ? 7 : 3)
                  : (state.status.isError && state.cards.isNotEmpty
                      ? 1
                      : (!state.hasMore && state.cards.isNotEmpty ? 1 : 0)));

          return RefreshIndicator(
            onRefresh: () async {
              context.read<HomeBloc>().add(const HomeEvent.refresh());
              await Future<void>.delayed(Config.referDuration);
            },
            child: ListView.builder(
              padding: EdgeInsets.only(
                left: 24.w,
                right: 24.w,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              clipBehavior: Clip.none,
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index >= state.cards.length) {
                  if (!state.hasMore) {
                    final lastCard = state.cards.lastOrNull;
                    return SizedBox(
                      width: double.infinity,
                      height: 300.h,
                      child: ColoredBox(
                        color: lastCard?.bucketColorValue ?? Colors.transparent,
                        child: ((lastCard?.isAvailable ?? true) ||
                                state.status.isLoading)
                            ? null
                            : ColoredBox(
                                color: context.customTheme.vividBlack
                                    .withValues(alpha: 0.5),
                              ),
                      ),
                    );
                  }

                  if (state.status.isError) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: TryAgainWidget(
                        onPressed: () {
                          context.read<HomeBloc>().add(
                                const HomeEvent.loadMore(),
                              );
                        },
                        failure: state.failure,
                      ),
                    );
                  }

                  return SkeletonizerWidget(
                    child: ShortCardWidget(
                      backgroundColor: context.customTheme.cleanWhite,
                      title: 'Delta kilo romeo yankee',
                      organizationName: 'Haven pearl willow go',
                      microhint: 'Olive vale foxtrot mik',
                      aiStatus: CardBucketStatus.due,
                    ),
                  );
                }

                final card = state.cards[index];
                return ShortCardWidget(
                  title: card.title ?? '',
                  organizationName: card.cardTitle,
                  isIncomplete: card.title == null,
                  actionDate: card.actionDate,
                  aiStatus: card.aiStatus,
                  bucketColor: card.bucketColor,
                  bucketIconUrl: card.bucketIconUrl,
                  microhint: card.microhint,
                  dueCount: card.dueCount,
                  repeats: card.repeats,
                  isAvailable: card.isAvailable,
                  onTap: () {
                    if (!card.isAvailable) {
                      unawaited(context.dialog.lockedBucketDialog());
                      return;
                    }
                    context.pushNamed(
                      KRoute.singleBucket.name,
                      pathParameters: {
                        UrlParameters.bucketId: card.id.toString(),
                      },
                      queryParameters: {
                        UrlParameters.bucketTitle: card.title ?? '',
                      },
                      extra: card,
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
