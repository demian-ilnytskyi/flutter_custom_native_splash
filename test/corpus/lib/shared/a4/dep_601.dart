import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ManualCardInputToggle extends StatelessWidget {
  const ManualCardInputToggle({
    required this.inputType,
    required this.onChanged,
    super.key,
  });

  final ManualCardInputType inputType;
  final ValueChanged<ManualCardInputType> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: 343.w,
      child: Container(
        height: KSize.kPixel44.h,
        padding: EdgeInsets.all(KPadding.kPaddingSize4.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99.r),
          color: isDark ? theme.accentBG2 : theme.fieldFill,
        ),
        child: Row(
          children: [
            _ToggleChip(
              label: context.l10n.addDeckfilterText,
              isSelected: inputType == ManualCardInputType.text,
              onTap: () => onChanged(ManualCardInputType.text),
              theme: theme,
            ),
            _ToggleChip(
              label: context.l10n.imageTextDeckFilter,
              isSelected: inputType == ManualCardInputType.image,
              onTap: () => onChanged(ManualCardInputType.image),
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.theme,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final CustomTheme theme;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = isDark ? theme.accentWhite : theme.primary500;
    final unselectedColor = isDark ? Colors.transparent : theme.fieldFill;
    final selectedTextColor = isDark ? theme.blackPrimary : theme.accentWhite;
    final unselectedTextColor = isDark
        ? theme.accentWhite
        : theme.textText1Inverse;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: KSize.kPixel36.h,
          decoration: BoxDecoration(
            color: isSelected ? selectedColor : unselectedColor,
            borderRadius: BorderRadius.circular(99.r),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyle.gilroySemiBold14.copyWith(
                color: isSelected ? selectedTextColor : unselectedTextColor,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
