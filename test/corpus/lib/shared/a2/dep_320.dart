import 'dart:math' show pi;

import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class FilterWidget extends StatelessWidget {
  const FilterWidget({
    required this.isLoading,
    required this.bloc,
    super.key,
    this.onFilter,
    this.onSort,
  });
  final Widget Function({
    required Widget Function({required FiltersModel filters}) builder,
  })
  bloc;
  final void Function(FilterEnum item)? onFilter;
  final void Function()? onSort;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58.sp,
      child: bloc(
        builder: ({required filters}) {
          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.sp),
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final hasSort = filters.sort != SortEnum.none;
              if (index == 0 && hasSort) {
                return FilterButton(
                  isActive: true,
                  title:
                      '${context.l10n.sort}: '
                      '${filters.sort.value(context)}',
                  onPressed: onSort,
                  buttonChild: (title) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SizedBox(width: 8.sp),
                        title,
                        SizedBox(width: 8.sp),
                        Transform.rotate(
                          angle: filters.sortDesc ? 0 : pi,
                          child: const SvgImageWidget(
                            'assets/a2_chats_view_78.svg',
                            size: 10,
                            color: appColorWhite,
                          ),
                        ),
                      ],
                    );
                  },
                );
              }
              final item = FilterEnum.values.elementAt(
                index - (hasSort ? 1 : 0),
              );
              final isActive = filters.filter == item;
              return FilterButton(
                isActive: isActive,
                title: item.value(context),
                onPressed: isLoading ? null : () => onFilter?.call(item),
              );
            },
            separatorBuilder: (context, index) {
              return SizedBox(width: 5.sp);
            },
            itemCount:
                FilterEnum.values.length +
                (filters.sort != SortEnum.none ? 1 : 0),
          );
        },
      ),
    );
  }
}
