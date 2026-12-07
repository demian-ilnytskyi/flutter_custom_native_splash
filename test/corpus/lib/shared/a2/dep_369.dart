// ignore_for_file: lines_longer_than_80_chars

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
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
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EventsBodyDraftsSection extends StatelessWidget {
  const EventsBodyDraftsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<CreatedEventsBloc>().add(
                    const CreatedEventsEvent.loadCreated(refresh: true),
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
                    context.read<CreatedEventsBloc>().add(
                          const CreatedEventsEvent.loadCreated(),
                        );
                  }
                }

                return false;
              },
              child: BlocBuilder<CreatedEventsBloc, CreatedEventsState>(
                builder: (context, state) {
                  if (!state.hasMoreCreated && state.createdEvents.isEmpty) {
                    return EventsBodyEmptyPlaceholder(
                      title: context.l10n.eventsCreatedEmptyTitle,
                      subtitleParts: [
                        SubtitlePart(
                          text:
                              '${context.l10n.eventsCreatedEmptySubtitlePart1}\n',
                        ),
                        SubtitlePart(
                          text:
                              '${context.l10n.eventsCreatedEmptySubtitlePart2}\n',
                        ),
                        SubtitlePart(
                          text: context.l10n.eventsCreatedEmptySubtitlePart3,
                        ),
                        SubtitlePart(
                          text: context.l10n.eventsCreatedEmptySubtitlePart4,
                          textColor: newappcolor,
                          fontWeight: FontWeight.w500,
                        ),
                        SubtitlePart(
                          text: context.l10n.eventsCreatedEmptySubtitlePart5,
                        ),
                      ],
                    );
                  }
                  if (state.status.isError && state.createdEvents.isEmpty) {
                    return TryAgainWidget(
                      failure: state.failure,
                      onPressed: () => context.read<CreatedEventsBloc>().add(
                            const CreatedEventsEvent.loadCreated(),
                          ),
                      title: context.l10n.weCouldntLoadYourEvents,
                    );
                  }

                  if (state.createdEvents.isEmpty && state.status.isLoading) {
                    return const AppLoadingIndicator();
                  }

                  final maxWidth = 245.w;

                  return ListView.builder(
                    padding: EdgeInsets.all(16.w),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: state.createdEvents.length +
                        (state.failure != null
                            ? 1
                            : (state.hasMoreCreated
                                ? (state.createdEvents.isEmpty ? 6 : 3)
                                : 0)),
                    itemBuilder: (context, index) {
                      if (index >= state.createdEvents.length) {
                        if (state.status.isError) {
                          return TryAgainWidget(
                            failure: state.failure,
                            onPressed: () => context
                                .read<CreatedEventsBloc>()
                                .add(const CreatedEventsEvent.loadCreated()),
                            title: context.l10n.weCouldntLoadYourEvents,
                          );
                        }
                        return SkeletonizerWidget(
                          child: EventCard(
                            type: EventCardType.draft,
                            title: context.l10n.draftEvent,
                            headerColor: createEventHeader,
                            event: EventsBody.mockEvent,
                            maxWidth: maxWidth,
                          ),
                        );
                      }
                      final event = state.createdEvents.elementAt(index);

                      return EventCard(
                        key: ValueKey(event.id),
                        type: EventCardType.draft,
                        title: context.l10n.draftEvent,
                        headerColor: createEventHeader,
                        event: event,
                        maxWidth: maxWidth,
                        onEdit: () async {
                          final result = await context.pushNamed<EventModel?>(
                            AppRoutes.editEvent.name,
                            pathParameters: {
                              UrlParameters.eventId: event.id.toString(),
                            },
                            extra: event,
                          );
                          if (result != null && context.mounted) {
                            context.read<CreatedEventsBloc>().add(
                                  CreatedEventsEvent.updateEvent(result),
                                );
                          }
                        },
                        onDelete: () => _deleteDialog(context, event),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: AppButton(
            text: context.l10n.createEvent,
            onPressed: () async {
              final createBloc = context.read<CreatedEventsBloc>();
              final countsBloc = context.read<EventCountsBloc>();
              final event = await context.pushNamed<EventModel>(
                AppRoutes.createEvent.name,
              );
              if (event != null) {
                createBloc.add(CreatedEventsEvent.createdEvent(event));
                countsBloc.add(const EventCountsEvent.onCreateEvent());
              }
            },
          ),
        ),
      ],
    );
  }

  void _deleteDialog(BuildContext context, EventModel event) {
    context.dialog.showAlertDialog(
      onConfirm: () {
        context.read<CreatedEventsBloc>().add(
              CreatedEventsEvent.deleteEvent(event.id),
            );
        context.read<EventCountsBloc>().add(
              const EventCountsEvent.onDeleteEvent(),
            );
      },
      child: BlocProvider(
        create: (context) => GetIt.I.get<EventDeleteCubit>(),
        child: EventDeleteDialog(eventId: event.id),
      ),
    );
  }
}
