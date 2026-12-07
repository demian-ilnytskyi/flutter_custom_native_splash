import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'package:material_symbols_icons/symbols.dart';

class SearchTopBar extends StatelessWidget {
  const SearchTopBar({
    required this.sortOrder,
    required this.onChanged,
    required this.onSortChanged,
    required this.onClose,
    this.autoFocus = true,
    this.showSort = false,
    this.controller,
    this.enabled = true,
    super.key,
  });

  final SearchSortOrder sortOrder;
  final bool autoFocus;
  final bool showSort;
  final TextEditingController? controller;
  final void Function(String) onChanged;
  final void Function(SearchSortOrder) onSortChanged;
  final VoidCallback onClose;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          children: [
            Expanded(
              child: GlobalSearchWidget(
                autoFocus: autoFocus,
                controller: controller,
                onChanged: onChanged,
                enabled: enabled,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: _CloseButton(onTap: onClose),
            ),
          ],
        ),
        if (showSort)
          Padding(
            padding: EdgeInsets.only(right: 16.w, bottom: 4.h),
            child: AppDropDownButton<SearchSortOrder>(
              items: SearchSortOrder.values,
              selectItem: sortOrder,
              onSelect: onSortChanged,
              itemText: (item) => item == SearchSortOrder.mostRecent
                  ? context.l10n.sortMostRecent
                  : context.l10n.sortMostOlder,
              hintText: context.l10n.sort,
              text: context.l10n.sort,
              isLoading: false,
              readOnly: false,
              showErrorText: false,
              expand: false,
              position: DropDownButtonPosition.bottomRight,
              customButton: ({required showMenu, showHideMenuEvent}) =>
                  TextButton.icon(
                onPressed: showHideMenuEvent,
                style: TextButton.styleFrom(
                  backgroundColor: context.customTheme.vividBlack,
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
                icon: Icon(
                  Symbols.sort,
                  color: context.customTheme.accentWhite,
                  size: 16.sp,
                ),
                label: Text(
                  sortOrder == SearchSortOrder.mostRecent
                      ? context.l10n.sortMostRecent
                      : context.l10n.sortMostOlder,
                  style: AppTextStyle.text12.copyWith(
                    color: context.customTheme.accentWhite,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      padding: EdgeInsets.all(12.w),
      style: IconButton.styleFrom(
        backgroundColor: context.customTheme.accentBG2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(
            color: context.customTheme.silverGray,
            width: 1.w,
          ),
        ),
      ),
      icon: Icon(
        Icons.close,
        color: context.customTheme.vividBlack,
        size: 24.sp,
      ),
    );
  }
}
