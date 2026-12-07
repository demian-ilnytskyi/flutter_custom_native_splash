import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class TicketLocation extends StatelessWidget {
  const TicketLocation(
      {super.key,
      required this.name,
      required this.time,
      required this.alignment});

  final String name;
  final String time;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            name,
            style: AppTextStyles.bodyXSMedium
                .copyWith(color: AppColors.textTertiary),
            textAlign: alignment == CrossAxisAlignment.end
                ? TextAlign.end
                : TextAlign.start,
          ),
          Text(
            time,
            style: AppTextStyles.bodyXSMedium
                .copyWith(color: AppColors.textTertiary),
            textAlign: alignment == CrossAxisAlignment.end
                ? TextAlign.end
                : TextAlign.start,
          ),
        ],
      );
}

class TicketChip extends StatelessWidget {
  const TicketChip({super.key, required this.icon, required this.label});

  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceGeneralLight25,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                icon,
                width: 20.w,
                height: 20.h,
                colorFilter: const ColorFilter.mode(
                    AppColors.textTertiary, BlendMode.srcIn),
              ),
              SizedBox(width: 6.w),
              Text(
                label,
                style: AppTextStyles.bodyXSMedium
                    .copyWith(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      );
}

class TicketNotchClipper extends CustomClipper<Path> {
  TicketNotchClipper(
      {required this.radius,
      required this.notchRadius,
      required this.notchBottomOffset});

  final double radius;
  final double notchRadius;
  final double notchBottomOffset;

  @override
  Path getClip(Size size) {
    final notchY = size.height - notchBottomOffset;
    final cardPath = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(radius)));
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, notchY), radius: notchRadius))
      ..addOval(Rect.fromCircle(
          center: Offset(size.width, notchY), radius: notchRadius));
    return Path.combine(PathOperation.difference, cardPath, notches);
  }

  @override
  bool shouldReclip(covariant TicketNotchClipper oldClipper) =>
      oldClipper.radius != radius ||
      oldClipper.notchRadius != notchRadius ||
      oldClipper.notchBottomOffset != notchBottomOffset;
}
