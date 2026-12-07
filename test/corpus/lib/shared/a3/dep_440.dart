import 'package:cupertino_calendar_picker/cupertino_calendar_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class CalendarSection extends StatelessWidget {
  const CalendarSection({required this.state, super.key});

  final CalendarState state;

  void _onPointerDown(BuildContext context, PointerDownEvent event) {
    final width = MediaQuery.sizeOf(context).width;
    if (event.localPosition.dy < 60 && event.localPosition.dx < width * 0.65) {
      context.read<CalendarPickerCubit>().toggle();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalendarPickerCubit, bool>(
      builder: (context, pickerVisible) {
        return Listener(
          onPointerDown: (event) => _onPointerDown(context, event),
          child: Stack(
            children: [
              CupertinoCalendar(
                minimumDateTime: DateTime(2020),
                maximumDateTime: DateTime(2030, 12, 31),
                initialDateTime: state.selectedDay,
                currentDateTime: DateTime.now(),
                mainColor: kCalendarMainColor,
                firstDayOfWeekIndex: DateTime.sunday,
                onDateTimeChanged: (date) => context
                    .read<CalendarBloc>()
                    .add(CalendarEvent.daySelected(date)),
                onDisplayedMonthChanged: (month) => context
                    .read<CalendarBloc>()
                    .add(CalendarEvent.monthChanged(month)),
              ),
              if (!pickerVisible) EventDotsOverlay(state: state),
            ],
          ),
        );
      },
    );
  }
}
