import 'package:basic_dropdown_button/basic_dropwon_button_widget.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppDropDownTextField<T> extends StatelessWidget {
  const AppDropDownTextField({
    required this.onSelect,
    required this.hintText,
    required this.itemText,
    required this.items,
    required this.selectItem,
    required this.isLoading,
    required this.readOnly,
    required this.showErrorText,
    this.emptyText,
    super.key,
    this.itemsWidget,
    this.horizontalPadding,
    this.selectedItemWidget,
    this.onChanged,
    this.error,
    this.textAlign = TextAlign.start,
    this.failure,
    this.onRetry,
    this.keyboardType,
    this.fillColor,
    this.textStyle,
    this.hintStyle,
  });
  final bool isLoading;
  final List<T> items;
  final T? selectItem;
  final String Function(T value) itemText;
  final String hintText;
  final void Function(T item) onSelect;
  final String? emptyText;
  final Widget Function(T? item)? itemsWidget;
  final Widget Function(T? item)? selectedItemWidget;
  final double? horizontalPadding;
  final void Function(String)? onChanged;
  final bool showErrorText;
  final String? Function(BuildContext context)? error;
  final TextAlign textAlign;
  final bool readOnly;
  final SomeFailure? failure;
  final void Function()? onRetry;
  final TextInputType? keyboardType;
  final Color? fillColor;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;

  @override
  Widget build(BuildContext context) {
    return BasicDropDownButton(
      buttonStyle: null,
      buttonText: null,
      menuItems: null,
      // ignore: lines_longer_than_80_chars
      menuList: ({required buttonWidth, required hideMenu}) => _List<T>(
        buttonWidth: buttonWidth,
        isLoading: isLoading,
        items: items,
        onSelect: onSelect,
        hideMenu: hideMenu,
        itemText: itemText,
        emptyText: emptyText,
        itemsWidget: itemsWidget,
        selectedItemWidget: selectedItemWidget,
        horizontalPadding: horizontalPadding,
        failure: failure,
        onRetry: onRetry,
        selectItem: selectItem,
      ),
      menuVerticalSpacing: 8.h,
      menuBackgroundColor: context.customTheme.dropdownBackground,
      buttonIcon: null,
      buttonIconFirst: false,
      customButton: ({required showHideMenuEvent, required showMenu}) =>
          StateFullTextFieldWidget(
        textAlign: textAlign,
        hintText: hintText,
        onChanged: onChanged,
        value: selectItem == null ? null : itemText(selectItem as T),
        showErrorText: showErrorText,
        error: error,
        readOnly: readOnly,
        keyboardType: keyboardType ?? TextInputType.text,
        fillColor: fillColor,
        textStyle: textStyle,
        hintStyle: hintStyle,
        focusValue: showMenu,
        onFocusChange: ({required hasFocus}) {
          if (showMenu) {
            if (!hasFocus) {
              showHideMenuEvent?.call();
            }
          } else {
            if (hasFocus) {
              showHideMenuEvent?.call();
            }
          }
        },
      ),
      position: DropDownButtonPosition.bottomCenter,
    );
  }
}

class _List<T> extends StatelessWidget {
  const _List({
    required this.buttonWidth,
    required this.isLoading,
    required this.items,
    required this.onSelect,
    required this.hideMenu,
    required this.itemText,
    this.failure,
    this.selectItem,
    this.onRetry,
    this.emptyText,
    this.itemsWidget,
    this.selectedItemWidget,
    this.horizontalPadding,
  });
  final double buttonWidth;
  final bool isLoading;
  final SomeFailure? failure;
  final List<T> items;
  final T? selectItem;
  final void Function(T item) onSelect;
  final void Function() hideMenu;
  final void Function()? onRetry;
  final String? emptyText;
  final Widget Function(T? item)? itemsWidget;
  final Widget Function(T? item)? selectedItemWidget;
  final double? horizontalPadding;
  final String Function(T value) itemText;

  @override
  Widget build(BuildContext context) {
    late Widget child;
    if (isLoading) {
      child = SizedBox(
        height: 56.h,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 18.h,
                width: 18.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2.w,
                  color: context.customTheme.primary500,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                context.l10n.loading,
                style: AppTextStyle.bodyMedium12.copyWith(
                  color: context.customTheme.textText2Inverse,
                ),
              ),
            ],
          ),
        ),
      );
    } else if (failure != null && items.isEmpty) {
      child = Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FailureTextWidget(
                failure: failure,
                textAlign: TextAlign.center,
                textStyle: AppTextStyle.bodyMedium12.copyWith(
                  color: context.customTheme.textText2Inverse,
                ),
              ),
              SizedBox(height: 12.h),
              TextButton(
                onPressed: onRetry, // callback
                child: Text(context.l10n.tryAgain),
              ),
            ],
          ),
        ),
      );
    } else if (items.isEmpty) {
      child = Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Center(
          child: Text(
            emptyText ?? context.l10n.noItemsAvailable,
            style: AppTextStyle.bodyMedium12.copyWith(
              color: context.customTheme.textText2Inverse,
            ),
          ),
        ),
      );
    } else {
      child = ListView.builder(
        shrinkWrap: true,
        addAutomaticKeepAlives: false,
        addRepaintBoundaries: false,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        itemBuilder: (context, index) {
          final item = items.elementAt(index);
          final isSelected = item == selectItem;
          return TextButton(
            onPressed: () {
              hideMenu();
              if (!isSelected) {
                onSelect(item);
              }
            },
            style: ButtonStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: horizontalPadding ?? 32.w),
              ),
              alignment: Alignment.centerLeft,
              shape: const WidgetStatePropertyAll(
                RoundedRectangleBorder(
                  // ignore: avoid_redundant_argument_values
                  borderRadius: BorderRadius.zero,
                ),
              ),
            ),
            child: itemsWidget?.call(item) ??
                Text(
                  itemText(item),
                  style: AppTextStyle.bodyMedium12.copyWith(
                    color: context.customTheme.textText2Inverse,
                  ),
                ),
          );
        },
        itemCount: items.length,
      );
    }
    return Container(
      constraints: BoxConstraints(
        minWidth: buttonWidth,
        maxWidth: buttonWidth,
        maxHeight: 220.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.sp),
        color: context.customTheme.dropdownBackground,
      ),
      clipBehavior: Clip.hardEdge,
      child: child,
    );
  }
}
