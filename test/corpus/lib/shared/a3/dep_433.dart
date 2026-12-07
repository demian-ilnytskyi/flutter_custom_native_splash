import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';

class BucketItemWidget extends StatelessWidget {
  const BucketItemWidget({
    required this.isLoading,
    required this.bucket,
    this.padding,
    this.onTap,
    super.key,
  });

  final BucketModel bucket;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDisabled = !isLoading && !bucket.isAvailable;
    final iconPadding = padding ?? EdgeInsets.all(14.r);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          NetworkImageWidget(
            imageUrl: bucket.iconUrl,
            width: 32.r,
            height: 32.r,
            isLoading: isLoading,
            circularLoading: true,
            color: bucket.backgroundColor.isDark
                ? Colors.white
                : context.customTheme.vividBlack,
            imageBuilder: ({
              required context,
              required imageProvider,
              required isLoading,
            }) =>
                DecoratedBox(
              decoration: BoxDecoration(
                color: bucket.backgroundColor.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.customTheme.vividBlack,
                  width: 3.w,
                ),
                image: DecorationImage(
                  image: imageProvider,
                  fit: BoxFit.none,
                ),
              ),
              child: Center(
                child: isDisabled
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.customTheme.vividBlack
                              .withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: iconPadding + EdgeInsets.all(6.r),
                          child: Icon(
                            Icons.lock,
                            color: Colors.white,
                            size: 20.r,
                          ),
                        ),
                      )
                    : Padding(
                        padding: iconPadding,
                        child: SizedBox(
                          width: 32.r,
                          height: 32.r,
                        ),
                      ),
              ),
            ),
          ),
          SizedBox(height: 9.h),
          Text(
            bucket.title,
            textAlign: TextAlign.center,
            style: AppTextStyle.text16.copyWith(
              fontFamily: 'Birch',
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              color: context.customTheme.vividBlack,
              height: 1.1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
