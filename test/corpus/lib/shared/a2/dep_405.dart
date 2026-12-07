import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class LikesProfileItem extends StatelessWidget {
  const LikesProfileItem({
    required this.photo,
    required this.firstName,
    required this.match,
    super.key,
    this.isLoadingValue = false,
    this.id,
    this.onBlocked,
  });
  final String? id;
  final String photo;
  final String firstName;
  final double match;
  final bool isLoadingValue;
  final VoidCallback? onBlocked;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: id != null
          ? () async {
              final result = await context.pushNamed<bool>(
                AppRoutes.likesDetails.name,
                pathParameters: {UrlParameters.userId: id!},
              );
              if (result ?? false) {
                onBlocked?.call();
              }
            }
          : null,
      child: NetworkImageWidget(
        imageUrl: photo,
        imageBuilder:
            ({required context, required imageProvider, required isLoading}) =>
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.r),
                    image: DecorationImage(
                      image: imageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: isLoading || isLoadingValue
                      ? null
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                const Color(0xFF002125).withValues(alpha: 0),
                                const Color(0xFF002125),
                              ],
                            ),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(10),
                              bottomRight: Radius.circular(10),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 6.h,
                              horizontal: 8.w,
                            ),
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: Row(
                                spacing: 4.w,
                                children: [
                                  Flexible(
                                    child: AppText(
                                      firstName,
                                      style: TextStyles
                                          .font16w600Height125Spacing03W
                                          .copyWith(color: appColorWhite),
                                      maxLines: 1,
                                      textColor: appColorWhite,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SvgImageWidget(
                                    'assets/a2_likes_view_89.svg',
                                    size: 14.sp,
                                    color: appColorWhite,
                                  ),
                                  PercentageBar(
                                    percentage: match,
                                    textColor: appColorWhite,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
      ),
    );
  }
}
