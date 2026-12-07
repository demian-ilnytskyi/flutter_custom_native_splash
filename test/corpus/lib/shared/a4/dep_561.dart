import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DiscoverPersonCard extends StatelessWidget {
  const DiscoverPersonCard({
    required this.person,
    this.onTap,
    super.key,
  });

  final DiscoverPerson person;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: 343.w,
        height: 72.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: theme.accentBG2,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26.r,
              backgroundColor: Colors.transparent,
              child: ClipOval(
                child: SizedBox(
                  width: 50.r,
                  height: 50.r,
                  child: person.imageUrl.isEmpty
                      ? Icon(
                          Icons.person,
                          size: 24.sp,
                          color: theme.textText2Inverse,
                        )
                      : _buildAvatarImage(context, person.imageUrl),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.bodySemi16.copyWith(
                      color: theme.textText1Inverse,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(
                        Icons.school_outlined,
                        size: 14.sp,
                        color: theme.primary500,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        context.l10n.coursesCount(person.coursesCount),
                        style: AppTextStyle.bodyMedium12.copyWith(
                          color: theme.textText2Inverse,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Icon(
                        Icons.people_outline,
                        size: 14.sp,
                        color: theme.secondary400,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        context.l10n.followersCount(person.followersCount),
                        style: AppTextStyle.bodyRegular12.copyWith(
                          color: theme.textText2Inverse,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarImage(BuildContext context, String imageUrl) {
    final lower = imageUrl.toLowerCase();
    if (lower.startsWith('Haven p') || lower.startsWith('Alpha ho')) {
      return NetworkImageWidget(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        loadingColor: context.customTheme.accentWhite,
      );
    }
    return const SizedBox.shrink();
  }
}
