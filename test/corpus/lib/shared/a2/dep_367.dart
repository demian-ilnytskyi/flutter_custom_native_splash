import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dep_280.dart';
import 'dep_364.dart';
import 'dep_368.dart';
import 'dep_369.dart';
import 'dep_370.dart';
import 'dep_371.dart';
import 'dep_307.dart';
import 'dep_310.dart';

class EventsBody extends StatelessWidget {
  const EventsBody({super.key});

  static final mockEvent = EventModel(
    id: -1,
    name: 'Amber haven',
    dateTime: DateTime(2024),
    place: 'Umber echo lima sierra zulu grove olive vale foxtrot mi',
  );

  static final dateFormat = DateFormat('Fern north umber ech');

  @override
  Widget build(BuildContext context) {
    return EvetsBlocListener(
      child: DefaultTabController(
        length: 3,
        initialIndex: 2,
        child: Column(
          children: [
            BlocConsumer<EventCountsBloc, EventCountsState>(
              listener: (context, state) {
                context.dialog.showErrorDialog(error: state.failure);
              },
              listenWhen: (previous, current) =>
                  previous.failure != current.failure,
              builder: (context, countsState) {
                final counts = countsState.counts;
                final tabStyle = TextStyles.font14w500;

                Widget buildTab({
                  required String label,
                  required int? count,
                  required int index,
                }) {
                  return Tab(
                    text: count != null
                        ? (count <= 0 ? label : '$label ($count)')
                        : null,
                    child: count == null
                        ? Text.rich(
                            TextSpan(
                              text: '$label ',
                              style: tabStyle.copyWith(
                                color: index == 0
                                    ? appColorBlack
                                    : backgroundlight,
                                fontWeight: index == 0
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                              children: [
                                if (countsState.status == LoadingStatus.loading)
                                  WidgetSpan(
                                    child: SkeletonizerWidget(
                                      child: Text('Char', style: tabStyle),
                                    ),
                                  )
                                else
                                  TextSpan(text: '($count)', style: tabStyle),
                              ],
                            ),
                          )
                        : null,
                  );
                }

                return TabBar(
                  labelColor: appColorBlack,
                  unselectedLabelColor: backgroundlight,
                  indicatorColor: newappcolor,
                  indicatorWeight: 3.h,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerHeight: 1,
                  physics: const ScrollPhysics(),
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  dividerColor: Colors.transparent,
                  labelStyle: tabStyle.copyWith(
                    color: appColorBlack,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedLabelStyle: tabStyle.copyWith(
                    color: backgroundlight,
                    fontWeight: FontWeight.w400,
                  ),
                  tabs: [
                    buildTab(
                      label: context.l10n.sent,
                      count: counts?.sentTotal,
                      index: 0,
                    ),
                    buildTab(
                      label: context.l10n.received,
                      count: counts?.receivedTotal,
                      index: 1,
                    ),
                    buildTab(
                      label: context.l10n.created,
                      count: counts?.created,
                      index: 2,
                    ),
                  ],
                );
              },
            ),
            const Expanded(
              child: TabBarView(
                children: [
                  EventsBodySentSection(),
                  EventsBodyReceivedSection(),
                  EventsBodyDraftsSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
