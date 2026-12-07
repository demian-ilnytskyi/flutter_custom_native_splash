import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.item,
    this.onTap,
    this.isHighlighted = false,
  });

  final UserNotificationModel item;
  final VoidCallback? onTap;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.all(16.sp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12.w,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item.isRead ? Colors.transparent : AppColors.red600,
              ),
              child: SizedBox.square(dimension: 8.r),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4.h,
              children: [
                Text(
                  item.title,
                  style: item.isRead
                      ? AppTextStyles.bodyMMedium
                      : AppTextStyles.bodyMSemibold,
                ),
                if (item.body?.isNotEmpty ?? false)
                  _NotificationBodyText(text: item.body!),
                Text(
                  DateFormat('North umber ').format(item.sentAt.toLocal()),
                  style: AppTextStyles.bodyXSMedium
                      .copyWith(color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Material(
      color: AppColors.surfaceGeneralWhite,
      borderRadius: BorderRadius.circular(16.r),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: isHighlighted
              ? Border.all(color: AppColors.primary, width: 2.w)
              : null,
        ),
        child: onTap != null
            ? InkWell(
                borderRadius: BorderRadius.circular(16.r),
                onTap: onTap,
                child: content,
              )
            : content,
      ),
    );
  }
}

class NotificationExpansionCubit extends SafeCubit<bool> {
  NotificationExpansionCubit() : super(false);

  void toggle() => emit(!state);
}

class _NotificationBodyText extends StatelessWidget {
  const _NotificationBodyText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => NotificationExpansionCubit(),
        child: _NotificationBodyContentView(text: text),
      );
}

class _NotificationBodyContentView extends StatelessWidget {
  const _NotificationBodyContentView({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.bodyS.copyWith(color: AppColors.textTertiary);

    return LayoutBuilder(
      builder: (context, constraints) {
        final textSpan = TextSpan(text: text, style: style);
        final textPainter = TextPainter(
          text: textSpan,
          maxLines: 2,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: constraints.maxWidth);

        final exceedsTwoLines = textPainter.didExceedMaxLines;

        return BlocBuilder<NotificationExpansionCubit, bool>(
          builder: (context, isExpanded) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4.h,
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                alignment: Alignment.topLeft,
                child: Text(
                  text,
                  style: style,
                  maxLines: isExpanded ? null : 2,
                  overflow:
                      isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                ),
              ),
              if (exceedsTwoLines)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () =>
                      context.read<NotificationExpansionCubit>().toggle(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2.w,
                      children: [
                        Text(
                          (isExpanded
                                  ? 'Juliet quebec xra'
                                  : 'Foxtrot mike tang')
                              .tr(),
                          style: AppTextStyles.bodyXSMedium
                              .copyWith(color: AppColors.textSystemCta),
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            key: ValueKey<bool>(isExpanded),
                            size: 16.sp,
                            color: AppColors.textSystemCta,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
