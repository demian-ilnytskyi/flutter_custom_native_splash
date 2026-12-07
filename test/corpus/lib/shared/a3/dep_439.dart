import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_436.dart';
import 'dep_440.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class CalendarBody extends StatelessWidget {
  const CalendarBody({super.key});

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalendarBloc, CalendarState>(
      builder: (context, state) {
        final cards = state.selectedDayCards;
        final isDayInMonth = state.selectedDay != null &&
            state.selectedDay!.year == state.displayedMonth.year &&
            state.selectedDay!.month == state.displayedMonth.month;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: CalendarSection(
                state: state,
              ),
            ),
            if (isDayInMonth) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 12.h),
                  child: Text(
                    DateFormat('Quartz alpha').format(state.selectedDay!),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              if (state.status.isLoading)
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  sliver: SliverList.builder(
                    itemCount: 3,
                    itemBuilder: (_, __) => Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: const SkeletonizerWidget(
                        child: ShortCardWidget(
                          title: 'November uniform b',
                          organizationName: 'Linen slate ',
                        ),
                      ),
                    ),
                  ),
                )
              else if (state.status.isError)
                SliverFillRemaining(
                  child: Center(
                    child: TryAgainWidget(
                      failure: state.failure,
                      onPressed: () => context
                          .read<CalendarBloc>()
                          .add(const CalendarEvent.retry()),
                    ),
                  ),
                )
              else if (cards.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 24.h,
                    ),
                    child: Center(
                      child: Text(
                        _isToday(state.selectedDay!)
                            ? context.l10n.calendarNoEventsToday
                            : context.l10n.calendarNoEventsOnThisDay,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.only(
                    left: 24.w,
                    right: 24.w,
                    top: 8.h,
                  ),
                  sliver: SliverList.builder(
                    itemCount: cards.length + 1,
                    itemBuilder: (context, index) {
                      if (index == cards.length) {
                        final baseColor =
                            cards.last.bucketColor?.color ?? Colors.white;
                        return SizedBox(
                          width: double.infinity,
                          height: 300.h,
                          child: ColoredBox(
                            color: getCardColorForIndex(
                              baseColor,
                              cards.length - 1,
                            ),
                          ),
                        );
                      }
                      final card = cards[index];
                      final baseColor = card.bucketColor?.color ?? Colors.white;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: ShortCardWidget(
                          title: card.title ?? card.organizationName,
                          organizationName: card.organizationName,
                          actionDate: card.actionDate,
                          aiStatus: card.aiStatus,
                          bucketColor: card.bucketColor,
                          bucketIconUrl: card.bucketIconUrl,
                          backgroundColor:
                              getCardColorForIndex(baseColor, index),
                          onTap: () {
                            final colorHex =
                                const ColorNullableConverter().toJson(
                              card.bucketColor?.color ??
                                  getCardColorForIndex(baseColor, index),
                            );
                            context.pushNamed(
                              KRoute.cardDetails.name,
                              pathParameters: {
                                UrlParameters.cardId: card.id.toString(),
                              },
                              queryParameters: {
                                if (colorHex != null)
                                  UrlParameters.cardColor: colorHex.toString(),
                              },
                            );
                          },
                          isIncomplete: card.title == null,
                          microhint: card.microhint,
                          repeats: card.repeats,
                        ),
                      );
                    },
                  ),
                ),
            ],
            if (state.status.isError && !isDayInMonth)
              SliverFillRemaining(
                child: Center(
                  child: TryAgainWidget(
                    failure: state.failure,
                    onPressed: () => context
                        .read<CalendarBloc>()
                        .add(const CalendarEvent.retry()),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
