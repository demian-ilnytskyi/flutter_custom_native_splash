// ignore_for_file: lines_longer_than_80_chars

import 'package:flutter/material.dart' hide Orientation;
import 'dep_355.dart';
import 'dep_280.dart';
import 'dep_350.dart';
import 'dep_357.dart';
import 'dep_358.dart';
import 'dep_319.dart';
import 'dep_359.dart';
import 'dep_360.dart';
import 'dep_302.dart';

class EditProfileBody extends StatelessWidget {
  const EditProfileBody({super.key});

  @override
  Widget build(BuildContext context) {
    return EditProfileBlocListener(
      child: BlocSelector<UserWatcherBloc, UserWatcherState, UserSetting>(
        selector: (state) {
          return state.userSetting;
        },
        builder: (context, userSetting) {
          final preferedSmallUnit = userSetting.preferedSmallUnit;
          final preferedBigUnit = userSetting.preferedBigUnit;
          return DefaultTabController(
            length: 2,
            child: Column(
              children: [
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: SizedBox(
                      height: 36.h,
                      child: TabBar(
                        tabs: [
                          Tab(text: context.l10n.edit),
                          Tab(text: context.l10n.preview),
                        ],
                        labelStyle: TextStyles.font15w500,
                        unselectedLabelColor: Colors.white,
                        labelPadding: EdgeInsets.zero,
                        dividerHeight: 0,
                        labelColor: Colors.black,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        padding: EdgeInsets.all(4.r),
                        indicatorColor: Colors.transparent,
                        indicatorWeight: 0,
                        dividerColor: Colors.transparent,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Expanded(
                  child: TabBarView(
                    children: [
                      BlocBuilder<
                        LocationAutocompleteBloc,
                        LocationAutocompleteState
                      >(
                        buildWhen: (previous, current) =>
                            previous.selectionStatus != current.selectionStatus,
                        builder: (context, cityState) {
                          return BlocBuilder<EditProfileBloc, EditProfileState>(
                            buildWhen: (previous, current) =>
                                previous.status != current.status ||
                                previous.loadingStatus !=
                                    current.loadingStatus ||
                                current.originalProfile !=
                                    previous.originalProfile ||
                                previous.fromCache != current.fromCache,
                            builder: (context, state) {
                              if (state.loadingStatus.isLoading) {
                                return const AppLoadingIndicator();
                              }
                              if (state.loadingStatus.isError) {
                                return TryAgainWidget(
                                  title: context.l10n.couldntFindYourProfile,
                                  failure: state.failure,
                                  onPressed: () => context
                                      .read<EditProfileBloc>()
                                      .add(const EditProfileEvent.started()),
                                );
                              }
                              final formSaving =
                                  state.status.isSending ||
                                  cityState.selectionStatus.isLoading;
                              return EditProfileFieldsPart(
                                formSaving: formSaving,
                                preferedSmallUnit: preferedSmallUnit,
                                preferedBigUnit: preferedBigUnit,
                                state: state,
                              );
                            },
                          );
                        },
                      ),

                      BlocSelector<
                        LocationAutocompleteBloc,
                        LocationAutocompleteState,
                        ({String? city, String? country})
                      >(
                        selector: (state) {
                          return state.selectedItem == null
                              ? (city: null, country: null)
                              : (
                                  city: state.selectedItem?.title,
                                  country: state.selectedItem?.description,
                                );
                        },
                        builder: (context, cityState) {
                          return BlocBuilder<
                            SubscriptionWatcherBloc,
                            SubscriptionWatcherState
                          >(
                            builder: (context, subscriptionState) {
                              final isPaid =
                                  subscriptionState.subscription.isPaid;
                              return BlocSelector<
                                UserPlaceCubit,
                                UserPlaceState,
                                String?
                              >(
                                selector: (state) {
                                  return state.place;
                                },
                                builder: (context, place) =>
                                    BlocBuilder<
                                      EditProfileBloc,
                                      EditProfileState
                                    >(
                                      builder: (context, state) {
                                        if (state.loadingStatus.isLoading) {
                                          return ProfileShimmer(
                                            orientation: Orientation.right,
                                            preferedBigUnit: preferedBigUnit,
                                            preferedSmallUnit:
                                                preferedSmallUnit,
                                            isPaid: isPaid,
                                            isPremiumPlus: subscriptionState
                                                .subscription
                                                .isPremiumPlus,
                                          );
                                        }
                                        if (state.loadingStatus.isError) {
                                          return TryAgainWidget(
                                            title: context
                                                .l10n
                                                .couldntFindYourProfile,
                                            failure: state.failure,
                                            onPressed: () => context
                                                .read<EditProfileBloc>()
                                                .add(
                                                  const EditProfileEvent.started(),
                                                ),
                                          );
                                        }
                                        return SafeArea(
                                          child: ProfilePreviewWidget(
                                            orientation: Orientation.right,
                                            images: state.images.value.values
                                                .map((e) => e.value)
                                                .toList(),
                                            bio: state.biography.value,
                                            genderVisible:
                                                state.gender.isVisible,
                                            name: state
                                                .firstName
                                                .visibleValue
                                                ?.value,
                                            ageVisiable: state.isAgeVisible,
                                            vouchedCount:
                                                state
                                                    .originalProfile
                                                    ?.vouchedCount ??
                                                0,
                                            distance:
                                                place ??
                                                (state.isPlaceOfBirthVisible
                                                    ? cityState.city == null
                                                          ? state.placeOfBirth
                                                          : '${cityState.city}, ${cityState.country}'
                                                    : null),
                                            location: null,
                                            loveLanguages: state
                                                .loveLanguages
                                                .visibleValue
                                                ?.value,
                                            isPaid: isPaid,
                                            isDobVisible: state.isDobVisible,
                                            relationshipGoal: state
                                                .relationshipGoal
                                                .visibleValue
                                                ?.value,
                                            smoking: state
                                                .smoking
                                                .visibleValue
                                                ?.value,
                                            relationshipType: state
                                                .relationshipType
                                                .visibleValue
                                                ?.value,
                                            drinking: state
                                                .drinking
                                                .visibleValue
                                                ?.value,
                                            familyPlans: state
                                                .familyPlan
                                                .visibleValue
                                                ?.value,
                                            drugs:
                                                state.drugs.visibleValue?.value,
                                            height: state
                                                .height
                                                .visibleValue
                                                ?.value,
                                            dob: state.dob.value,
                                            gender: state.gender.variable.value,
                                            placeOfBirth:
                                                state.isPlaceOfBirthVisible
                                                ? (cityState.city ??
                                                      state.placeOfBirth)
                                                : null,
                                            match: 0,
                                            sexuality: state
                                                .sexuality
                                                .visibleValue
                                                ?.value,
                                            children: state
                                                .children
                                                .visibleValue
                                                ?.value,
                                            showActionsButtons: false,
                                            profileStatus: state
                                                .originalProfile
                                                ?.profileStatus,
                                            isNew:
                                                state.originalProfile?.isNew ??
                                                true,
                                            preferedBigUnit: preferedBigUnit,
                                            preferedSmallUnit:
                                                preferedSmallUnit,
                                            isPremiumPlus: subscriptionState
                                                .subscription
                                                .isPremiumPlus,
                                            userId: state.originalProfile?.id,
                                            upcomingEventsCount:
                                                state.isUpcomingPlansVisible
                                                ? state
                                                      .originalProfile
                                                      ?.upcomingEventsCount
                                                : null,
                                          ),
                                        );
                                      },
                                    ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
