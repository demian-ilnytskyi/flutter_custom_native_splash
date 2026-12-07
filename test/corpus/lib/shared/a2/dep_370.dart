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

class EventsBodyReceivedSection extends StatelessWidget {
  const EventsBodyReceivedSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReceivedEventsBloc, ReceivedEventsState>(
      builder: (context, state) {
        final filter = state.filter;
        final events = state.receivedEvents;

        return Column(
          children: [
            EventsFilter(
              filter: filter,
              onChanged: (SharedEventTimeFilter value) {
                context.read<ReceivedEventsBloc>().add(
                      ReceivedEventsEvent.changeFilter(value),
                    );
              },
              upcomingCount: (EventCountsModel counts) =>
                  counts.receivedUpcoming,
              pastCount: (EventCountsModel counts) => counts.receivedPast,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<ReceivedEventsBloc>().add(
                        const ReceivedEventsEvent.loadReceived(refresh: true),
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
                        context.read<ReceivedEventsBloc>().add(
                              const ReceivedEventsEvent.loadReceived(),
                            );
                      }
                    }
                    return false;
                  },
                  child: Builder(
                    builder: (context) {
                      if (!state.hasMoreReceived && events.isEmpty) {
                        return EventsBodyEmptyPlaceholder(
                          title: context.l10n.eventsReceivedEmptyTitle,
                          subtitleParts: [
                            SubtitlePart(
                              text:
                                  context.l10n.eventsReceivedEmptySubtitlePart1,
                            ),
                          ],
                        );
                      }
                      if (state.status.isError && events.isEmpty) {
                        return TryAgainWidget(
                          failure: state.failure,
                          onPressed: () => context
                              .read<ReceivedEventsBloc>()
                              .add(const ReceivedEventsEvent.loadReceived()),
                          title: context.l10n.weCouldntLoadYourEvents,
                        );
                      }

                      if (events.isEmpty && state.status.isLoading) {
                        return const AppLoadingIndicator();
                      }

                      final maxWidth = 245.w;

                      return ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: events.length +
                            (state.failure != null
                                ? 1
                                : (state.hasMoreReceived
                                    ? (events.isEmpty ? 6 : 3)
                                    : 0)),
                        itemBuilder: (context, index) {
                          if (index >= events.length) {
                            if (state.status.isError || state.failure != null) {
                              return TryAgainWidget(
                                failure: state.failure,
                                onPressed: () => context
                                    .read<ReceivedEventsBloc>()
                                    .add(
                                      const ReceivedEventsEvent.loadReceived(),
                                    ),
                                title: context.l10n.weCouldntLoadYourEvents,
                              );
                            }
                            return SkeletonizerWidget(
                              child: EventCard(
                                type: EventCardType.received,
                                event: EventsBody.mockEvent,
                                maxWidth: maxWidth,
                              ),
                            );
                          }
                          final event = events[index];
                          final status = _getReceivedStatus(
                            context,
                            event,
                            filter,
                          );
                          final hasActions =
                              filter == SharedEventTimeFilter.upcoming &&
                                  status == EventStatus.pending;
                          return EventCard(
                            type: EventCardType.received,
                            event: event,
                            status: status,
                            maxWidth: maxWidth,
                            align: hasActions
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            showActions: hasActions,
                            onAccept: () {
                              context.read<ReceivedEventsBloc>().add(
                                    ReceivedEventsEvent.replyToReceivedEvent(
                                      eventId: event.id,
                                      status: ShareEventStatus.accepted,
                                    ),
                                  );
                            },
                            onDecline: () {
                              context.read<ReceivedEventsBloc>().add(
                                    ReceivedEventsEvent.replyToReceivedEvent(
                                      eventId: event.id,
                                      status: ShareEventStatus.declined,
                                    ),
                                  );
                            },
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

  EventStatus _getReceivedStatus(
    BuildContext context,
    EventModel event,
    SharedEventTimeFilter filter,
  ) {
    switch (event.shareStatus) {
      case ShareEventStatus.accepted:
        return EventStatus.youAccepted;
      case ShareEventStatus.declined:
        return EventStatus.youDeclined;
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
