// ignore_for_file: flutter_style_todos

import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Square extends StatelessWidget {
  const Square({
    required this.category,
    required this.amount,
    required this.price,
    required this.priceValueCents,
    required this.color,
    required this.onTap,
    this.onTileTap,
    this.actionLabel,
    this.showPrice = true,
    this.showActionButton = true,
    this.centerContent = false,
    this.titleStyle,
    this.titleMaxLines = 2,
    this.enableTileTap = false,
    this.isFollowing = false,
    this.status = CourseStatus.active,
    super.key,
  });

  static const double baseWidth = 176;
  static const double baseHeight = 200;
  static const double aspectRatio = baseWidth / baseHeight;

  final String category;
  final int amount;
  final String price;
  final int priceValueCents;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onTileTap;
  final String? actionLabel;
  final bool showPrice;
  final bool showActionButton;
  final bool centerContent;
  final TextStyle? titleStyle;
  final int titleMaxLines;
  final bool enableTileTap;
  final bool isFollowing;
  final CourseStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    final gradientStart = Color.lerp(color, theme.blackPrimary, 0.09) ??
        color.withValues(alpha: 0.9);
    final gradientEnd = Color.lerp(color, theme.blackPrimary, 0.09) ??
        color.withValues(alpha: 0.85);
    final isFree = priceValueCents == 0;
    final buttonLabel = actionLabel ??
        (isFollowing
            ? context.l10n.unfollow
            : (isFree ? context.l10n.follow : context.l10n.buy));
    final resolvedTitleStyle = titleStyle ??
        TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: (status.isActive || status.isError) && enableTileTap
            ? (onTileTap ?? onTap)
            : null,
        splashColor: theme.accentWhite.withValues(alpha: 0.12),
        highlightColor: theme.accentWhite.withValues(alpha: 0.05),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: Opacity(
            opacity: status.isActive ? 1.0 : 0.7, // Visual hint for non-active
            child: SizedBox(
              width: baseWidth.w,
              height: baseHeight.h,
              child: Stack(
                children: [
                  Container(color: color),
                  Positioned(
                    top: -40.h,
                    right: -75.w,
                    child: Transform.rotate(
                      angle: 0.6,
                      child: _GradientOval(
                        width: 210.w,
                        height: 120.h,
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                        startColor: gradientStart,
                        endColor: gradientEnd,
                        opacity: 1.9,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -40.h,
                    left: -75.w,
                    child: Transform.rotate(
                      angle: 0.8,
                      child: _GradientOval(
                        width: 210.w,
                        height: 120.h,
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        startColor: gradientEnd,
                        endColor: gradientStart,
                        opacity: 1.9,
                      ),
                    ),
                  ),
                  if (!status.isActive)
                    Container(
                      color:
                          Colors.black.withValues(alpha: 0.4), // Darker overlay
                    ),
                  if (centerContent)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        child: Text(
                          category,
                          maxLines: titleMaxLines,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: resolvedTitleStyle,
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: EdgeInsets.all(12.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category,
                            maxLines: titleMaxLines,
                            overflow: TextOverflow.ellipsis,
                            style: resolvedTitleStyle,
                          ),
                          // TODO
                          // if (showPrice)
                          //   Text(
                          //     isFree ? context.l10n.free : price,
                          //     style: TextStyle(
                          //       fontSize: 16.sp,
                          //       color: Colors.white.withValues(alpha: 0.6),
                          //     ),
                          //   ),
                          const Spacer(),
                          if (showActionButton && status.isActive)
                            GestureDetector(
                              onTap: onTap,
                              // behavior: HitTestBehavior.opaque,
                              child: Container(
                                width: 80.w,
                                height: 32.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.12),
                                      blurRadius: 8.r,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    buttonLabel,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (!status.isActive)
                            Container(
                              height: 32.h,
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (status.isProcessing)
                                    SizedBox(
                                      width: 12.w,
                                      height: 12.w,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white.withValues(alpha: 0.9),
                                        ),
                                      ),
                                    )
                                  else if (status.isError)
                                    Icon(
                                      Icons.close,
                                      color: theme.semanticError300,
                                      size: 16.w,
                                    ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    status.isProcessing
                                        ? context.l10n.processingStatus
                                        : context.l10n.failedStatus,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientOval extends StatelessWidget {
  const _GradientOval({
    required this.width,
    required this.height,
    required this.begin,
    required this.end,
    required this.startColor,
    required this.endColor,
    this.opacity = 0.4,
  });

  final double width;
  final double height;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;
  final Color startColor;
  final Color endColor;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(
          Radius.elliptical(width / 2, height / 2),
        ),
        gradient: LinearGradient(
          begin: begin,
          end: end,
          colors: [
            startColor.withValues(alpha: opacity),
            endColor.withValues(alpha: opacity),
          ],
          stops: const [0.0, 0.7],
        ),
      ),
    );
  }
}
