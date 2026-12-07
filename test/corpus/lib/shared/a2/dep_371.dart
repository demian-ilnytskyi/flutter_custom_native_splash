import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EventsBodySentSection extends StatelessWidget {
  const EventsBodySentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SentEventsBloc, SentEventsState>(
      builder: (context, state) {
        final filter = state.filter;
        final events = state.sentEvents;

        return Column(
          children: [
            EventsFilter(
              filter: filter,
              onChanged: (SharedEventTimeFilter value) {
                context.read<SentEventsBloc>().add(
                      SentEventsEvent.changeFilter(value),
                    );
              },
              upcomingCount: (EventCountsModel counts) => counts.sentUpcoming,
              pastCount: (EventCountsModel counts) => counts.sentPast,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<SentEventsBloc>().add(
                        const SentEventsEvent.loadSent(refresh: true),
                      );
                  context.read<EventCountsBloc>().add(
                        const EventCountsEvent.loadCounts(),
                      );
                  await Future<void>.delayed(Config.refereshDuration);
                },
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollUpdateNotification &&
                        notification.depth == 0) {
                      final metrics = notification.metrics;
                      final distanceToTop =
                          metrics.maxScrollExtent - metrics.pixels;

                      if (distanceToTop <= Config.loadMoreDistanceToTop) {
                        context.read<SentEventsBloc>().add(
                              const SentEventsEvent.loadSent(),
                            );
                      }
                    }
                    return false;
                  },
                  child: Builder(
                    builder: (context) {
                      if (!state.hasMoreSent && events.isEmpty) {
                        return EventsBodyEmptyPlaceholder(
                          title: context.l10n.eventsSentEmptyTitle,
                          subtitleParts: [
                            SubtitlePart(
                              text:
                                  '${context.l10n.eventsSentEmptySubtitlePart1}'
                                  '\n',
                            ),
                            SubtitlePart(
                              text: context.l10n.eventsSentEmptySubtitlePart2,
                            ),
                          ],
                        );
                      }
                      if (state.status.isError && events.isEmpty) {
                        return TryAgainWidget(
                          failure: state.failure,
                          onPressed: () => context.read<SentEventsBloc>().add(
                                const SentEventsEvent.loadSent(),
                              ),
                          title: context.l10n.weCouldntLoadYourEvents,
                        );
                      }

                      if (events.isEmpty && state.status.isLoading) {
                        return const AppLoadingIndicator();
                      }

                      final maxWidth = 245.w;

                      return ListView.separated(
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 16.h),
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: events.length +
                            (state.failure != null
                                ? 1
                                : (state.hasMoreSent
                                    ? (events.isEmpty ? 6 : 3)
                                    : 0)),
                        itemBuilder: (context, index) {
                          if (index >= events.length) {
                            if (state.status.isError) {
                              return TryAgainWidget(
                                failure: state.failure,
                                onPressed: () => context
                                    .read<SentEventsBloc>()
                                    .add(const SentEventsEvent.loadSent()),
                                title: context.l10n.weCouldntLoadYourEvents,
                              );
                            }
                            return SkeletonizerWidget(
                              child: EventCard(
                                type: EventCardType.sent,
                                event: EventsBody.mockEvent,
                                maxWidth: maxWidth,
                              ),
                            );
                          }
                          final event = events[index];
                          return EventCard(
                            type: EventCardType.sent,
                            event: event,
                            maxWidth: maxWidth,
                            status: _getSentStatus(context, event, filter),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  EventStatus _getSentStatus(
    BuildContext context,
    EventModel event,
    SharedEventTimeFilter filter,
  ) {
    switch (event.shareStatus) {
      case ShareEventStatus.accepted:
        return EventStatus.theyAccepted;
      case ShareEventStatus.declined:
        return EventStatus.theyDeclined;
      case ShareEventStatus.expired:
        return EventStatus.expired;
      case ShareEventStatus.noLongerAvailable:
        return EventStatus.noLongerAvailable;
      case ShareEventStatus.pending:
      case null:
        return filter == SharedEventTimeFilter.past
            ? EventStatus.noResponse
            : EventStatus.pending;
    }
  }
}
