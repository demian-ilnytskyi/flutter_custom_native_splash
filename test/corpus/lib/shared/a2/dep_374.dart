import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_367.dart';
import 'dep_375.dart';
import 'dep_373.dart';
import 'dep_376.dart';
import 'dep_377.dart';
import 'dep_329.dart';
import 'dep_330.dart';
import 'dep_307.dart';
import 'dep_310.dart';
import 'dep_302.dart';

class EventsDialogBody extends StatelessWidget {
  const EventsDialogBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EventDialogBloc, EventDialogState>(
      listener: (context, state) {
        if (state.countFailure != null) {
          context.dialog.showErrorDialog(error: state.countFailure);
        }
        if (state.eventsToReturn != null && state.eventsToReturn!.isNotEmpty) {
          if (state.hasExpiredEvents) {
            context.dialog.showSnackBarTextDialog(
              context.l10n.eventExpiredError,
              textColor: appColorred,
              duration: const Duration(seconds: 3),
            );
          }
          context.pop(state.eventsToReturn);
        }
      },
      listenWhen: (previous, current) =>
          previous.countFailure != current.countFailure ||
          previous.eventsToReturn != current.eventsToReturn,
      builder: (context, state) {
        if ((!state.hasMore && state.events.isEmpty) ||
            (state.status.isError && state.events.isEmpty)) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 24.h, bottom: 16.h),
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: backgroundlight,
                      borderRadius: BorderRadius.circular(999.r),
                    ),
                    child: SizedBox(height: 5.h, width: 81.w),
                  ),
                ),
              ),
              if (state.status.isError && state.events.isEmpty)
                TryAgainWidget(
                  failure: state.failure,
                  onPressed: () => context.read<EventDialogBloc>().add(
                        const EventDialogEvent.loadCreated(),
                      ),
                  title: context.l10n.weCouldntLoadYourEvents,
                )
              else
                EventsBodyEmptyPlaceholder(
                  title: context.l10n.eventsCreatedEmptyTitle,
                  subtitleParts: [
                    SubtitlePart(
                      text: '${context.l10n.eventsCreatedEmptySubtitlePart1}\n',
                    ),
                    SubtitlePart(
                      text: '${context.l10n.eventsCreatedEmptySubtitlePart2}\n',
                    ),
                    SubtitlePart(
                      text: context.l10n.eventsCreatedEmptySubtitlePart3,
                    ),
                    SubtitlePart(
                      text: context.l10n.eventsCreatedEmptySubtitlePart4,
                      textColor: newappcolor,
                    ),
                    SubtitlePart(
                      text: context.l10n.eventsCreatedEmptySubtitlePart5,
                    ),
                  ],
                ),
              Padding(
                padding: EdgeInsets.only(
                  left: 16.w,
                  right: 16.w,
                  top: 16.h,
                  bottom: 24.h,
                ),
                child: EventsCreateButtonContainer(
                  hasExpiredEvents: state.hasExpiredEvents,
                  button: AppButton(
                    text: context.l10n.createEvent,
                    onPressed: () async {
                      final bloc = context.read<EventDialogBloc>();
                      final result = await context.pushNamed<EventModel>(
                        AppRoutes.createEventDialog.name,
                        pathParameters: GoRouterState.of(
                          context,
                        ).pathParameters,
                      );
                      if (result != null) {
                        bloc.add(EventDialogEvent.createdEvent(result));
                      }
                    },
                  ),
                ),
              ),
            ],
          );
        } else {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 24.h),
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: backgroundlight,
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: SizedBox(height: 5.h, width: 81.w),
                ),
              ),
              SizedBox(height: 16.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Expanded(
                      child: AppText(
                        context.l10n.eventsSelectedCount(
                          state.selectedEventIds.length,
                        ),
                        style: TextStyles.font20w400,
                        textColor: appColorBlack,
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final bloc = context.read<EventDialogBloc>();
                        final result = await context.pushNamed<EventModel>(
                          AppRoutes.createEventDialog.name,
                          pathParameters: GoRouterState.of(
                            context,
                          ).pathParameters,
                        );
                        if (result != null) {
                          bloc.add(EventDialogEvent.createdEvent(result));
                        }
                      },
                      child: Container(
                        height: 41,
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border.all(color: newappcolor),
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: Center(
                          child: Row(
                            children: [
                              AppText(
                                context.l10n.createEvent,
                                style: TextStyles.font14w400,
                                textColor: newappcolor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 4.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      text: '${context.l10n.youHave} ',
                      style: TextStyles.font12w400,
                      children: [
                        if (state.eventsCount == null)
                          WidgetSpan(
                            child: SkeletonizerWidget(
                              child: Text('Alp', style: TextStyles.font12w400),
                            ),
                          )
                        else
                          TextSpan(
                            text: state.eventsCount.toString(),
                            style: TextStyles.font12w400,
                          ),
                        TextSpan(
                          text: ' ${context.l10n.upcomingEvents}',
                          style: TextStyles.font12w400,
                        ),
                      ],
                    ),
                    textAlign: TextAlign.start,
                  ),
                ),
              ),
              Flexible(
                child: RefreshIndicator(
                  onRefresh: () async {
                    context.read<EventDialogBloc>().add(
                          const EventDialogEvent.loadCreated(refresh: true),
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
                          context.read<EventDialogBloc>().add(
                                const EventDialogEvent.loadCreated(),
                              );
                        }
                      }

                      return false;
                    },
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      itemCount: state.events.length +
                          (state.failure != null
                              ? 1
                              : (state.hasMore
                                  ? (state.events.isEmpty ? 6 : 3)
                                  : 0)),
                      itemBuilder: (context, index) {
                        if (index >= state.events.length) {
                          if (state.status.isError) {
                            return TryAgainWidget(
                              failure: state.failure,
                              onPressed: () => context
                                  .read<EventDialogBloc>()
                                  .add(const EventDialogEvent.loadCreated()),
                              title: context.l10n.weCouldntLoadYourEvents,
                            );
                          }
                          return SkeletonizerWidget(
                            child: EventsDialogItem(
                              dateTime: EventsBody.mockEvent.dateTime,
                              name: EventsBody.mockEvent.name,
                              place: EventsBody.mockEvent.place ?? '',
                              isSelected: false,
                              onChanged: null,
                            ),
                          );
                        }
                        final item = state.events.elementAt(index);
                        return EventsDialogItem(
                          isSelected: state.selectedEventIds.contains(item.id),
                          name: item.name,
                          place: item.place ?? '',
                          dateTime: item.dateTime,
                          onChanged: ({value}) {
                            context.read<EventDialogBloc>().add(
                                  EventDialogEvent.toggleEvent(item.id),
                                );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: EventsCreateButtonContainer(
                  hasExpiredEvents: state.hasExpiredEvents,
                  button: AppButton(
                    text: context.l10n.shareEvent,
                    onPressed: () {
                      context.read<EventDialogBloc>().add(
                            const EventDialogEvent.shareSelectedEvents(),
                          );
                    },
                    enable: state.selectedEventIds.isNotEmpty,
                  ),
                ),
              ),
              SizedBox(height: 24.h),
            ],
          );
        }
      },
    );
  }
}
