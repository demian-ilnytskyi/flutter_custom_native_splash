import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class CourseAuthorSection extends StatelessWidget {
  const CourseAuthorSection({
    required this.photo,
    required this.autobiography,
    required this.userName,
    required this.userId,
    super.key,
  });

  final String userName;
  final String? photo;
  final String? autobiography;
  final String userId;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = context.customTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.courseAuthor,
            style: AppTextStyle.bodySemi18.copyWith(
              color: context.customTheme.textText1Inverse,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 24.w),
            decoration: BoxDecoration(
              color: context.customTheme.accentOpacityColors8,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildAvatar(context),
                SizedBox(height: 4.h),
                Text(
                  userName,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.bodySemi18.copyWith(
                    color: context.customTheme.textText1Inverse,
                  ),
                ),
                if (autobiography != null && autobiography!.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Text(
                    autobiography!,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.bodyRegular14.copyWith(
                      color: context.customTheme.textText2Inverse,
                    ),
                  ),
                ],
                SizedBox(height: 16.h),
                SizedBox(
                  width: 160.w,
                  height: 30.h,
                  child: AppButton(
                    text: context.l10n.seeFullProfile,
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      context.pushNamed(
                        KRoute.profilePublic.name,
                        pathParameters: {UrlParameters.userId: userId},
                      );
                    },
                    textStyle: AppTextStyle.bodySemi14,
                    background: isDark ? Colors.transparent : theme.accentWhite,
                    textColor: isDark ? theme.accentWhite : theme.blackPrimary,
                    borderColor: isDark
                        ? theme.accentWhite.withValues(alpha: 0.8)
                        : null,
                    borderWidth: isDark ? 1.w : 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    final theme = context.customTheme;
    final hasPhoto = photo != null && photo!.isNotEmpty;
    return NetworkImageWidget(
      imageUrl: photo,
      imageBuilder: ({
        required context,
        required imageProvider,
        required isLoading,
      }) =>
          CircleAvatar(
        radius: 36.r,
        backgroundColor: theme.accentWhite,
        backgroundImage: hasPhoto ? imageProvider : null,
        child: !hasPhoto
            ? Icon(
                Icons.person,
                size: 36.sp,
                color: theme.secondary500,
              )
            : null,
      ),
    );
  }
}
