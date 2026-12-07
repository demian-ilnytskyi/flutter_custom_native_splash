import 'package:flutter/material.dart';
import 'dep_280.dart';
import 'dep_313.dart';
import 'dep_307.dart';
import 'dep_311.dart';
import 'dep_325.dart';

class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SearchAppBar({
    required this.textFieldWrapper,
    required this.onSort,
    required this.selectedSort,
    super.key,
    this.onChanged,
  });
  final Widget Function({
    required Widget Function({
      required LoadingStatus status,
      required LoadingStatus searchStatus,
    })
    builder,
  })
  textFieldWrapper;
  final void Function({required String value, required BuildContext context})?
  onChanged;
  final void Function({required SortEnum value, required BuildContext context})?
  onSort;
  final SortEnum? Function(BuildContext context) selectedSort;

  @override
  Widget build(BuildContext context) {
    return CustomAppBar(
      path: null,
      addBottomLine: false,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      children: [
        Expanded(
          child: textFieldWrapper(
            builder: ({required searchStatus, required status}) =>
                TextFieldWidget(
                  hintText: context.l10n.search,
                  onChanged: (value) =>
                      onChanged?.call(value: value, context: context),
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(4.sp),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: searchStatus.isLoading
                          ? SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: const CircularProgressIndicator(),
                            )
                          : SvgImageWidget(
                              'assets/a2_chats_view_82.svg',
                              color: backgroundlight,
                              size: 20.sp,
                              fit: BoxFit.none,
                            ),
                    ),
                  ),
                  prefixIconConstraints: BoxConstraints(
                    maxHeight: 34,
                    maxWidth: 32.w,
                  ),
                  fillColor: searchFieldColor,
                  contentPadding: EdgeInsets.zero,
                ),
          ),
        ),
        SizedBox(width: 10.w),
        _SortByButton(
          onSort: (value) => onSort?.call(value: value, context: context),
          selectedSort: selectedSort,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size(double.infinity, kToolbarHeight);
}

class _SortByButton extends StatelessWidget {
  const _SortByButton({this.onSort, this.selectedSort});
  final void Function(SortEnum value)? onSort;
  final SortEnum? Function(BuildContext context)? selectedSort;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: ButtonStyle(
        padding: WidgetStateProperty.all(
          EdgeInsets.symmetric(horizontal: 28.w, vertical: 14.h),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        ),
      ),
      onPressed: () async {
        final result = await context.dialog.selectBottomDialog(
          items: SortEnum.values,
          itemText: (item) => item.value(context),
          clearElement: SortEnum.none,
          title: context.l10n.sortBy,
          selectedElement: selectedSort?.call(context),
          premiumPlusItems: [SortEnum.reliability],
        );
        if (result != null && context.mounted) {
          onSort?.call(result);
        }
      },
      child: Text(
        context.l10n.sort,
        style: TextStyles.font16w600.copyWith(
          color: newappcolor,
          height: 1,
          letterSpacing: -0.3.w,
        ),
      ),
    );
  }
}
