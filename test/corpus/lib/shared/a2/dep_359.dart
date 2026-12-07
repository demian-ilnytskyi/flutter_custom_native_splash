import 'package:flutter/material.dart' hide Orientation;
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:material_symbols_icons/symbols.dart';

class ProfilePreviewWidget extends StatelessWidget {
  const ProfilePreviewWidget({
    required this.loveLanguages,
    required this.images,
    required this.bio,
    required this.name,
    required this.vouchedCount,
    required this.location,
    required this.relationshipGoal,
    required this.smoking,
    required this.relationshipType,
    required this.drinking,
    required this.familyPlans,
    required this.drugs,
    required this.height,
    required this.dob,
    required this.gender,
    required this.placeOfBirth,
    required this.sexuality,
    required this.children,
    required this.ageVisiable,
    required this.isNew,
    required this.match,
    required this.profileStatus,
    required this.isDobVisible,
    required this.orientation,
    required this.isPaid,
    required this.isPremiumPlus,
    required this.userId,
    required this.upcomingEventsCount,
    this.preferedBigUnit,
    this.preferedSmallUnit,
    this.nameVerified = true,
    this.showActionsButtons = true,
    this.animation = true,
    super.key,
    this.distance,
    this.likeOnPressed,
    this.moreOnPressed,
    this.likeParentWidget,
    this.isLoading = false,
    this.filterOnpressed,
    this.dislikeOnPressed,
    this.likeIconName = 'Yank',
    this.likeActiveColor = appColorred,
    this.genderVisible,
  });
  final List<ImageFromFile> images;
  final String bio;
  final String? name;
  final int vouchedCount;
  final LocationModel? location;
  final String? distance;
  final RelationshipGoal? relationshipGoal;
  final Smoke? smoking;
  final RelationshipType? relationshipType;
  final bool animation;
  final Drinking? drinking;
  final FamilyPlan? familyPlans;
  final Drugs? drugs;
  final int? height;
  final DateTime? dob;
  final Gender? gender;
  final bool? genderVisible;
  final String? placeOfBirth;
  final Sexuality? sexuality;
  final Children? children;
  final bool showActionsButtons;
  final bool ageVisiable;
  final bool isNew;
  final bool nameVerified;
  final double match;
  final void Function()? filterOnpressed;
  final void Function()? dislikeOnPressed;
  final void Function()? likeOnPressed;
  final void Function()? moreOnPressed;
  final ProfileStatus? profileStatus;
  final Widget Function({
    required Widget Function({required bool? isLiked}) icon,
  })? likeParentWidget;
  final bool isDobVisible;
  final Orientation orientation;
  final PreferedBigUnit? preferedBigUnit;
  final PreferedSmallUnit? preferedSmallUnit;
  final bool isLoading;
  final bool isPaid;
  final bool isPremiumPlus;
  final List<LoveLanguages>? loveLanguages;
  final String? userId;
  final int? upcomingEventsCount;
  final String likeIconName;
  final Color? likeActiveColor;

  static const _figmaShadow = [
    Shadow(blurRadius: 3, color: Color(0x99002125)),
    Shadow(blurRadius: 3, color: Color(0x99002125)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ImagesBgSlider(
            images: images,
            animation: animation,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                ).copyWith(right: 8.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: isPremiumPlus && userId != null
                          ? () {
                              context.pushNamed(
                                AppRoutes.profilePoints.name,
                                queryParameters: {UrlParameters.userId: userId},
                              );
                            }
                          : null,
                      child: Padding(
                        padding: EdgeInsets.only(top: 8.h, right: 8.w),
                        child: AvatarWidget(
                          image: images.firstOrNull,
                          size: 64.r,
                          profileStatus: profileStatus,
                          isLoading: isLoading,
                          isPaid: isPaid,
                        ),
                      ),
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: isPremiumPlus && userId != null
                            ? () {
                                context.pushNamed(
                                  AppRoutes.profilePoints.name,
                                  queryParameters: {
                                    UrlParameters.userId: userId,
                                  },
                                );
                              }
                            : null,
                        child: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              UserNameWidget(
                                name: name,
                                age: ageVisiable ? dob?.age : null,
                                nameVerified: nameVerified,
                                shadow: _figmaShadow,
                              ),
                              if (isNew) ...[
                                SizedBox(height: 4.h),
                                const NewUserBanner(),
                              ],
                              if (vouchedCount > 0)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Symbols.group,
                                      size: 14.sp,
                                      color: appColorWhite,
                                      shadows: _figmaShadow,
                                      fill: 1,
                                    ),
                                    SizedBox(width: 4.w),
                                    Flexible(
                                      child: Text(
                                        '$vouchedCount '
                                        // ignore: lines_longer_than_80_chars
                                        '${vouchedCount == 1 ? context.l10n.person : context.l10n.people}'
                                        ' ${context.l10n.vouched}'
                                        // ignore: lines_longer_than_80_chars
                                        '${gender == null ? '' : ' ${context.l10n.forText} '}'
                                        // ignore: lines_longer_than_80_chars
                                        '${gender?.possessivePronoun(context) ?? ''}',
                                        style: TextStyles.font14w600Height13
                                            .copyWith(
                                          shadows: _figmaShadow,
                                          height: 1.3,
                                          color: appColorWhite,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              if (location != null || distance != null)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Symbols.location_on,
                                      size: 12.sp,
                                      color: appColorWhite,
                                      shadows: _figmaShadow,
                                      fontWeight: FontWeight.w900,
                                    ),
                                    SizedBox(width: 4.h),
                                    Flexible(
                                      child: _DistanceWidget(
                                        location: location,
                                        distance: distance,
                                        shadow: _figmaShadow,
                                        preferedBigUnit: preferedBigUnit,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 20.w),
                    if (filterOnpressed != null)
                      Align(
                        alignment: AlignmentGeometry.centerRight,
                        child: IconButton(
                          style: ButtonStyle(
                            padding: WidgetStatePropertyAll(
                              EdgeInsets.all(8.h),
                            ),
                          ),
                          icon: Icon(
                            Symbols.page_info,
                            size: 24.h,
                            color: appColorWhite,
                            fontWeight: FontWeight.w400,
                            shadows: _figmaShadow,
                          ),
                          onPressed: filterOnpressed,
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
              if (showActionsButtons)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: orientation == Orientation.right
                      ? _buttons(context)
                      : _buttons(context).reversed.toList(),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 160.sp,
          child: Padding(
            padding: EdgeInsets.only(
              left: 16.w,
              right: 16.w,
              bottom: 8.sp,
              top: 16.sp,
            ),
            child: PersonInfoSlider(
              bio: bio,
              relationshipGoal: relationshipGoal,
              smoking: smoking,
              relationshipType: relationshipType,
              drinking: drinking,
              familyPlans: familyPlans,
              drugs: drugs,
              height: height,
              dob: isDobVisible ? dob : null,
              gender: (genderVisible ?? true) ? gender : null,
              placeOfBirth: placeOfBirth,
              sexuality: sexuality,
              loveLanguages: loveLanguages,
              children: children,
              preferedSmallUnit: preferedSmallUnit,
              upcomingEventsCount: upcomingEventsCount,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buttons(BuildContext context) => [
        Padding(
          padding: EdgeInsets.only(
            left: orientation == Orientation.right ? 16.w : 0,
            right: orientation == Orientation.left ? 16.w : 0,
            bottom: 16.h,
          ),
          child: ScoreCircle(
            score: match,
            size: 72.sp,
            progressColor: newappcolor,
            backgroundColor: Colors.transparent,
            textShadow: _figmaShadow,
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: orientation == Orientation.right ? 16.w : 0,
              left: orientation == Orientation.left ? 16.w : 0,
              bottom: 16.h,
            ),
            child: Column(
              crossAxisAlignment: orientation == Orientation.right
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              spacing: 16.h,
              children: [
                IconButton(
                  style: const ButtonStyle(
                    padding: WidgetStatePropertyAll(EdgeInsets.zero),
                  ),
                  icon: likeParentWidget?.call(icon: likeIcon) ??
                      likeIcon(isLiked: true),
                  onPressed: likeOnPressed,
                ),
                IconButton(
                  style: const ButtonStyle(
                    padding: WidgetStatePropertyAll(EdgeInsets.zero),
                  ),
                  icon: Image.asset(
                    'assets/a2_edit_profile_view_84.png',
                    width: 48.sp,
                    height: 48.sp,
                  ),
                  onPressed: dislikeOnPressed,
                ),
                IconButton(
                  style: const ButtonStyle(
                    padding: WidgetStatePropertyAll(EdgeInsets.zero),
                  ),
                  icon: Image.asset('assets/a2_edit_profile_view_85.png',
                      width: 48.h, height: 48.h),
                  onPressed: userId != null
                      ? () => context.read<UrlCubit>().shareProfile(userId!)
                      : null,
                ),
                if (moreOnPressed != null)
                  IconButton(
                    style: const ButtonStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                    ),
                    icon: Image.asset(
                      'assets/a2_edit_profile_view_86.png',
                      width: 48.h,
                      height: 48.h,
                    ),
                    onPressed: moreOnPressed,
                  ),
              ],
            ),
          ),
        ),
      ];

  Widget likeIcon({required bool? isLiked}) => Image.asset(
        'assets/$likeIconName.png',
        width: 48.sp,
        height: 48.sp,
        color: (isLiked ?? false) ? likeActiveColor : null,
      );
}

class _DistanceWidget extends StatelessWidget {
  const _DistanceWidget({
    required this.location,
    this.distance,
    this.shadow,
    this.preferedBigUnit,
  });
  final LocationModel? location;
  final String? distance;
  final List<Shadow>? shadow;
  final PreferedBigUnit? preferedBigUnit;

  @override
  Widget build(BuildContext context) {
    if (distance != null) {
      return textWidget(text: distance!, context: context, shadow: shadow);
    }
    if (location == null) {
      return const SizedBox.shrink();
    }
    return BlocBuilder<LocationWatcherBloc, LocationWatcherState>(
      builder: (context, state) {
        if (state.location == null) {
          return textWidget(text: '-', context: context);
        }
        final distanceMeters = Geolocator.distanceBetween(
          state.location?.latitude ?? 0,
          state.location?.longitude ?? 0,
          location?.latitude ?? 0,
          location?.longitude ?? 0,
        );

        String distanceText;
        if (preferedBigUnit != null) {
          distanceText = preferedBigUnit!.formatDistance(
            context,
            distanceMeters,
          );
        } else {
          if (distanceMeters < 1000) {
            distanceText = '${distanceMeters.toInt()}'
                ' ${context.l10n.meters}';
          } else {
            distanceText = '${(distanceMeters / 1000).toInt()}'
                ' ${context.l10n.kilometers}';
          }
        }

        return textWidget(text: distanceText, context: context, shadow: shadow);
      },
    );
  }

  Widget textWidget({
    required String text,
    required BuildContext context,
    List<Shadow>? shadow,
  }) =>
      Text(
        text,
        style: TextStyles.font14w600Height13.copyWith(
          shadows: shadow,
          color: appColorWhite,
          height: 1.3,
        ),
        overflow: TextOverflow.ellipsis,
      );
}
