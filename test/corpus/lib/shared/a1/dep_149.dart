import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class AnimatedCollapsibleSection<T> extends StatelessWidget {
  const AnimatedCollapsibleSection({
    super.key,
    required this.section,
    required this.items,
    required this.itemBuilder,
    this.initialLimit = 2,
  });

  final IndustrySectionType section;
  final List<T> items;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final int initialLimit;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<IndustryPageCubit, IndustryPageState, bool>(
        selector: (state) => state.isSectionExpanded(section),
        builder: (context, isExpanded) {
          final total = items.length;
          final needsCollapse = total > initialLimit;
          final initialItems = items.take(initialLimit).toList();
          final extraItems =
              needsCollapse ? items.skip(initialLimit).toList() : <T>[];

          return DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              children: [
                ListView.separated(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: initialItems.length,
                  separatorBuilder: (context, index) => Container(
                    color: AppColors.borderLight25,
                    height: 1.h,
                  ),
                  itemBuilder: (context, index) =>
                      itemBuilder(context, initialItems[index]),
                ),
                if (needsCollapse) ...[
                  ClipRect(
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOutCubic,
                      alignment: Alignment.topCenter,
                      child: isExpanded
                          ? Column(
                              children: [
                                Container(
                                    color: AppColors.borderLight25,
                                    height: 1.h),
                                ListView.separated(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: extraItems.length,
                                  separatorBuilder: (context, index) =>
                                      Container(
                                    color: AppColors.borderLight25,
                                    height: 1.h,
                                  ),
                                  itemBuilder: (context, index) =>
                                      itemBuilder(context, extraItems[index]),
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  Container(color: AppColors.borderLight25, height: 1.h),
                  InkWell(
                    onTap: () => context
                        .read<IndustryPageCubit>()
                        .toggleSectionExpanded(section),
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(16.r)),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 4.w,
                        children: [
                          Text(
                            (isExpanded
                                    ? 'Fern north umber'
                                    : 'Birch ivory quar')
                                .tr(),
                            style: AppTextStyles.bodySMedium
                                .copyWith(color: AppColors.textSystemCta),
                          ),
                          AnimatedRotation(
                            turns: isExpanded ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOutCubic,
                            child: Icon(
                              Icons.keyboard_arrow_down,
                              size: 20.w,
                              color: AppColors.textSystemCta,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      );
}
