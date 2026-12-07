import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CourseDescriptionSection extends StatefulWidget {
  const CourseDescriptionSection({
    required this.description,
    super.key,
  });

  final String description;

  @override
  State<CourseDescriptionSection> createState() =>
      _CourseDescriptionSectionState();
}

class _CourseDescriptionSectionState extends State<CourseDescriptionSection> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.aboutTheCourse,
            style: AppTextStyle.bodySemi18.copyWith(
              color: context.customTheme.textText1Inverse,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            widget.description,
            maxLines: isExpanded ? null : 3,
            overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: AppTextStyle.bodyRegular14.copyWith(
              color: context.customTheme.textText2Inverse,
            ),
          ),
          if (!isExpanded && widget.description.length > 100) ...[
            SizedBox(height: 4.h),
            GestureDetector(
              onTap: () => setState(() => isExpanded = true),
              child: Text(
                context.l10n.readMore,
                style: AppTextStyle.bodySemi14.copyWith(
                  color: context.customTheme.primary500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
