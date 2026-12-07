import 'package:flutter/material.dart';
import 'empty_stub.dart';

class CalendarViewModeButton extends StatelessWidget {
  const CalendarViewModeButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.width = 104,
    this.height = 38,
    super.key,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.appThemeExt;
    final background = isSelected ? t.mainWhite : t.mainMid;

    return SizedBox(
      width: width,
      height: height,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? t.mainDark : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  height: 1,
                  color: isSelected ? t.mainText : t.mainText2,
                ),
          ),
        ),
      ),
    );
  }
}
