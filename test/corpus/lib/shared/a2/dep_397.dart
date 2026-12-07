import 'package:collection/collection.dart';
import 'package:flutter/material.dart' hide Orientation;
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

int? _currentIndex;

class HomeSwipeList extends StatelessWidget {
  HomeSwipeList({
    required this.profiles,
    required this.hasMore,
    required this.isLoading,
    required this.orientation,
    required this.isPaid,
    required this.isPremiumPlus,
    this.preferedBigUnit,
    this.preferedSmallUnit,
    super.key,
    this.failure,
    this.initIndex,
  }) {
    if (_currentIndex == null && profiles.isNotEmpty) {
      _currentIndex = 0;
      _preloadAdjacentProfiles(_currentIndex!);
    }
  }
  final List<ProfileModel> profiles;
  final SomeFailure? failure;
  final Orientation orientation;
  final PreferedBigUnit? preferedBigUnit;
  final PreferedSmallUnit? preferedSmallUnit;
  final bool hasMore;
  final bool isLoading;
  final bool isPaid;
  final bool isPremiumPlus;
  final int? initIndex;

  // late final PageController _pageController;

  // @override
  // void initState() {
  //   super.initState();
  //   // _currentIndex = max(
  //   //   (widget.initIndex ?? (widget.profiles.length / 2)).floor() + 1,
  //   //   1,
  //   // );
  //   _currentIndex = 0;
  //   _pageController = PageController();

  //   _preloadAdjacentProfiles(_currentIndex);
  // }

  // @override
  // void dispose() {
  //   _pageController.dispose();
  //   super.dispose();
  // }

  void _preloadAdjacentProfiles(int pageIndex) {
    if (profiles.isEmpty) return;

    final currentProfileIndex = pageIndex - 1;
    final imagesToPreload = <String?>[];

    const preloadCount = Config.preloadPagesImagesCount;

    for (var i = 1; i <= preloadCount; i++) {
      final topProfileIndex = currentProfileIndex - i;
      if (topProfileIndex >= 0 && topProfileIndex < profiles.length) {
        final topImages = profiles[topProfileIndex].images;
        if (topImages != null && topImages.isNotEmpty) {
          imagesToPreload.add(topImages.firstOrNull);
        }
      }

      final bottomProfileIndex = currentProfileIndex + i;
      if (bottomProfileIndex >= 0 && bottomProfileIndex < profiles.length) {
        final bottomImages = profiles[bottomProfileIndex].images;
        if (bottomImages != null && bottomImages.isNotEmpty) {
          imagesToPreload.add(bottomImages.firstOrNull);
        }
      }
    }

    if (imagesToPreload.isNotEmpty) {
      ImageLoaderService.preloadImages(imagesToPreload);
    }
  }

  void _onPageChanged(int index, BuildContext context) {
    _currentIndex = index;

    if (index >= profiles.length - 4) {
      context.read<HomeWatcherBloc>().add(
            const HomeWatcherEvent.loadMore(isTopPage: false),
          );
    }
    //  else if (index <= 3) {
    //   context.read<HomeWatcherBloc>().add(
    //     const HomeWatcherEvent.loadMore(isTopPage: true),
    //   );
    // }
    _preloadAdjacentProfiles(_currentIndex ?? 0);
  }

  // @override
  // void didUpdateWidget(covariant HomeSwipeList oldWidget) {
  //   super.didUpdateWidget(oldWidget);

  //   final oldLength = oldWidget.profiles.length;
  //   final newLength = widget.profiles.length;

  //   if (newLength <= 0 && oldLength > 0 && _pageController.hasClients) {
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       _pageController.position.correctPixels(0);
  //     });
  //   }

  //   if (newLength > oldLength) {
  //     final addedAtTop =
  //         widget.profiles.firstOrNull?.key !=
  //         oldWidget.profiles.firstOrNull?.key;

  //     if (addedAtTop &&
  //         _pageController.hasClients &&
  //         _pageController.position.hasContentDimensions &&
  //         widget.profiles.length > 1) {
  //       final minValue = widget.isLoading ? 1 : 0;
  //       final shift = oldLength > 0
  //           ? (newLength - oldLength)
  //           : max(minValue, widget.initIndex ?? 0);
  //       final viewportDimension = _pageController.position.viewportDimension;

  //       _pageController.position.correctPixels(
  //         max(
  //           minValue.toDouble(),
  //           _pageController.position.pixels + (shift * viewportDimension),
  //         ),
  //       );
  //       _currentIndex = min(
  //         widget.profiles.length - 1,
  //         max(minValue, _currentIndex + shift),
  //       );
  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         if (mounted && _pageController.hasClients) {
  //           _pageController.jumpToPage(_currentIndex);
  //         }
  //       });
  //     }
  //   }

  //   if (oldLength > 0 && oldWidget.hasMore && !widget.hasMore) {
  //     _currentIndex = min(
  //       widget.profiles.length - 1,
  //       max(0, _currentIndex - 1),
  //     );
  //     try {
  //       if (mounted && _pageController.hasClients) {
  //         _pageController.jumpToPage(_currentIndex);
  //       }
  //     } catch (e) {
  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         if (mounted && _pageController.hasClients) {
  //           _pageController.jumpToPage(_currentIndex);
  //         }
  //       });
  //     }
  //   }

  //   if (newLength > 0 &&
  //       _pageController.hasClients &&
  //       (_pageController.page == 0 || _currentIndex == 0)) {
  //     _currentIndex = 1;
  //     WidgetsBinding.instance.addPostFrameCallback((_) {
  //       if (mounted && _pageController.hasClients) {
  //         _pageController.jumpToPage(_currentIndex);
  //       }
  //     });
  //   }
  // }

  int? _findChildIndexCallback(Key key) {
    final int? index;
    if (key is ValueKey<String>) {
      if (key.value == 'Tango amber h') {
        index = 0;
      } else if (key.value == 'Dune linen slate') {
        index = profiles.length + 1;
      } else {
        final valueKey = key;
        final indexValue = profiles.indexWhere(
          (element) => element.id == valueKey.value,
        );
        if (indexValue >= 0) {
          index = indexValue;
        } else {
          index = null;
        }
      }
    } else {
      index = null;
    }
    return index;
  }

  @override
  Widget build(BuildContext context) {
    final addTopAndBottom = hasMore || failure != null;
    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount:
          profiles.length + (addTopAndBottom ? 1 : (profiles.isEmpty ? 1 : 0)),
      physics: const AlwaysScrollableScrollPhysics(),
      onPageChanged: (index) => _onPageChanged(index, context),
      findChildIndexCallback: _findChildIndexCallback,
      itemBuilder: (context, index) {
        if (index >= profiles.length) {
          final key = ValueKey('home-list-${index == 0 ? 'Uni' : 'Topaz '}');
          if (failure != null) {
            return TryAgainWidget(
              key: key,
              onPressed: () {
                context.read<HomeWatcherBloc>().add(
                      HomeWatcherEvent.loadMore(
                        isTopPage: (_currentIndex ?? 0) <= 3,
                      ),
                    );
              },
              failure: failure,
              title: context.l10n.couldntLoadPartnerForYou,
            );
          } else {
            if (hasMore || isLoading) {
              return ProfileShimmer(
                key: key,
                orientation: orientation,
                preferedBigUnit: preferedBigUnit,
                preferedSmallUnit: preferedSmallUnit,
                isPaid: isPaid,
                isPremiumPlus: isPremiumPlus,
              );
            } else {
              final isLocationAllowed =
                  context.select<PermissionsWatcherBloc, bool>(
                (bloc) => bloc.state.locationPermission.isAllow,
              );
              if (!isLocationAllowed) {
                return EndListWidget(
                  key: key,
                  isEmpty: true,
                  buttonText: context.l10n.openSettings,
                  title: context.l10n.locationPermissionsDialogTitlte,
                  description: context.l10n.turnOnLocationToSeePeopleNearby,
                  buttonAction: () =>
                      GetIt.I.get<IPermissionRepository>().openAppSettings(),
                );
              }
              return EndListWidget(
                key: key,
                isEmpty: profiles.isEmpty,
                buttonText: context.l10n.editDatingPreferences,
                title: context.l10n.itsQuietAroundHere,
                description: context.l10n.itsQuietAroundHereDescription,
                buttonAction: () => context.goNamed(AppRoutes.userFilter.name),
              );
            }
          }
        } else {
          final profile = profiles[index];
          return ProfilePreviewWidget(
            key: ValueKey(profile.id),
            profileStatus: profile.profileStatus,
            images:
                profile.images?.map((e) => ImageFromFile(url: e)).toList() ??
                    [],
            loveLanguages: profile.loveLanguages,
            bio: profile.biography ?? '',
            isPaid: isPaid,
            isPremiumPlus: isPremiumPlus,
            name: profile.firstName,
            orientation: orientation,
            preferedBigUnit: preferedBigUnit,
            preferedSmallUnit: preferedSmallUnit,
            ageVisiable: profile.isAgeVisible.isVisible,
            vouchedCount: profile.vouchedCount,
            location: profile.location,
            relationshipGoal: profile.relationshipGoal,
            smoking: profile.smoking,
            relationshipType: profile.relationshipType,
            drinking: profile.drinking,
            familyPlans: profile.familyPlan,
            drugs: profile.drugs,
            height: profile.height,
            match: profile.match,
            dob: profile.dob,
            isDobVisible: profile.dobVisible.isVisible,
            gender: profile.gender,
            genderVisible: profile.genderVisible,
            placeOfBirth: profile.placeOfBirth,
            sexuality: profile.sexuality,
            children: profile.children,
            upcomingEventsCount: profile.upcomingEventsCount,
            isNew: profile.isNew,
            userId: profile.id,
            filterOnpressed: () => context.goNamed(AppRoutes.userFilter.name),
            dislikeOnPressed: profile.id == null
                ? null
                : () => context.read<HomeWatcherBloc>().add(
                      HomeWatcherEvent.likeProfile(
                        profileId: profile.id!,
                        value: false,
                      ),
                    ),
            likeOnPressed: profile.id == null
                ? null
                : () => context.read<HomeWatcherBloc>().add(
                      HomeWatcherEvent.likeProfile(profileId: profile.id!),
                    ),
            likeParentWidget:
                ({required Widget Function({required bool? isLiked}) icon}) =>
                    BlocSelector<HomeWatcherBloc, HomeWatcherState, bool?>(
              selector: (state) {
                return state.profiles
                        .firstWhereOrNull((e) => e.id == profile.id)
                        ?.liked ??
                    profile.liked;
              },
              builder: (context, isLiked) {
                return icon(isLiked: isLiked);
              },
            ),
            moreOnPressed: profile.id == null
                ? null
                : () => context.dialog.menuActionsDialog(
                      onReport: ({required fromUnmatch}) {
                        if (!fromUnmatch) {
                          context.read<HomeWatcherBloc>().add(
                                HomeWatcherEvent.removeProfile(
                                  profileId: profile.id!,
                                ),
                              );
                        }
                      },
                      onBlock: () => context.read<HomeWatcherBloc>().add(
                            HomeWatcherEvent.removeProfile(
                                profileId: profile.id!),
                          ),
                      onUnmatched: null,
                      name: profile.firstName,
                      profileId: profile.id,
                    ),
          );
        }
      },
    );
  }
}
