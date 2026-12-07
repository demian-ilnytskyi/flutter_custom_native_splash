import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';

class CalendarPencilIcon extends StatelessWidget {
  const CalendarPencilIcon({
    required this.day,
    required this.hasChanges,
    super.key,
  });

  final DateTime day;
  final bool hasChanges;

  @override
  Widget build(BuildContext context) {
    if (!hasChanges) return const SizedBox.shrink();

    return Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: SvgPicture.asset(
          ImageConstant.iconPencil,
          width: 14,
          height: 14,
          colorFilter: ColorFilter.mode(
            context.toolInactiveIcon,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
