import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CategoryCard extends StatelessWidget {
  const CategoryCard({required this.item, super.key});
  final CategoryCourseModel item;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;

    return Container(
      width: 343.w,
      height: 80.h,
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: theme.accentBG2,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Container(
            width: 64.w,
            height: 64.h,
            decoration: BoxDecoration(
              color: theme.accentOpacityColors4,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: item.imageUrl.isEmpty
                  ? Icon(
                      Icons.category,
                      size: 40.sp,
                      color: theme.textText3Inverse,
                    )
                  : CategoryImage(imageUrl: item.imageUrl),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: theme.textText1Inverse,
                  ),
                  maxLines: 2,
                ),
                SizedBox(height: 6.h),
                Text(
                  context.l10n.coursesCount(item.coursesCount),
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: theme.textText2Inverse,
                    height: 0.7,
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: theme.textText1Inverse,
          ),
        ],
      ),
    );
  }
}

class CategoryImage extends StatelessWidget {
  const CategoryImage({required this.imageUrl, super.key});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.startsWith('Juli')) {
      return Padding(
        padding: EdgeInsets.all(10.w),
        child: NetworkImageWidget(
          imageUrl: imageUrl,
          fit: BoxFit.fill,
        ),
      );
    }
    if (imageUrl.toLowerCase().endsWith('Oliv')) {
      return Padding(
        padding: EdgeInsets.all(10.w),
        child: SvgPicture.asset(
          imageUrl,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(10.w),
      child: Image.asset(
        imageUrl,
        fit: BoxFit.contain,
      ),
    );
  }
}
