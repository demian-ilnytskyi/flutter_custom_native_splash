import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EventsDialogItem extends StatelessWidget {
  const EventsDialogItem({
    required this.isSelected,
    required this.name,
    required this.place,
    required this.dateTime,
    required this.onChanged,
    super.key,
  });
  final bool isSelected;
  final String name;
  final String place;
  final DateTime dateTime;
  final void Function({bool? value})? onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: appbarrborder, width: 0.5.h),
        ),
      ),
      child: CheckboxListTile(
        dense: true,
        value: isSelected,
        visualDensity: VisualDensity.compact,
        activeColor: newappcolor,
        fillColor: WidgetStatePropertyAll(
          isSelected ? newappcolor : Colors.transparent,
        ),
        title: Text(
          '$name $place',
          style: TextStyles.font15w600.copyWith(color: Colors.black),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          EventsBody.dateFormat.format(dateTime),
          style: TextStyles.font15w400.copyWith(color: Colors.black),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
        shape: Border(
          bottom: BorderSide(color: appbarrborder, width: 0.5.h),
        ),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (!states.contains(WidgetState.selected)) {
            return BorderSide(
              color: newappcolor,
              width: 0.5.w,
              strokeAlign: BorderSide.strokeAlignCenter,
            );
          }
          return BorderSide(
            color: newappcolor,
            width: 6.w,
            strokeAlign: BorderSide.strokeAlignCenter,
          );
        }),
        checkboxShape: const CircleBorder(),
        checkboxScaleFactor: isSelected ? 1 : 1.4,
        controlAffinity: ListTileControlAffinity.trailing,
        onChanged: (bool? value) => onChanged?.call(value: value),
      ),
    );
  }
}
