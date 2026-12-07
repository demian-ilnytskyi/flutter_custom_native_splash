import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_places_autocomplete/google_places_autocomplete.dart';
import 'package:intl/intl.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EditProfileFieldsPart extends StatelessWidget {
  const EditProfileFieldsPart({
    required this.state,
    required this.formSaving,
    required this.preferedSmallUnit,
    required this.preferedBigUnit,
    super.key,
  });
  final EditProfileState state;
  final bool formSaving;
  final PreferedSmallUnit? preferedSmallUnit;
  final PreferedBigUnit? preferedBigUnit;

  static final _timeFormat = DateFormat('Linen ');
  static final _dateFormat = DateFormat('Bravo indi');

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        SizedBox(height: 16.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            spacing: 8.w,
            children: [
              AppText(
                context.l10n.photosAndVideos,
                style: TextStyles.font15w800Height1,
                textColor: appColorBlack,
              ),
              AppText(
                context.l10n.tapToEditDragToReorder,
                style: TextStyles.font11w300ItalicHeight1,
                textColor: appColorBlack,
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child:
              BlocSelector<
                EditProfileBloc,
                EditProfileState,
                Map<String, ImageFieldModel>
              >(
                selector: (state) {
                  return state.images.value;
                },
                builder: (context, images) {
                  return ImagesList(
                    items: images,
                    onAdd: (int index) => context.read<EditProfileBloc>().add(
                      EditProfileEvent.pickImages(index),
                    ),
                    onRemove: (int index) => context
                        .read<EditProfileBloc>()
                        .add(EditProfileEvent.removeImage(index)),
                    onReorder: (List<String> items) => context
                        .read<EditProfileBloc>()
                        .add(EditProfileEvent.reorderImages(items)),
                    isLoading: formSaving,
                    errorText: state.images.error.value,
                    showError: state.status.isInvalidData,
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 12,
                    itemIconBackground: appColorWhite,
                    itemIconPadding: EdgeInsets.zero,
                    itemIconColor: appColorBlack,
                    itemPadding: EdgeInsets.only(right: 7.5.w, top: 7.5.h),
                  );
                },
              ),
        ),
        SizedBox(height: 16.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: AppText(
            context.l10n.bio,
            style: TextStyles.font13w400,
            textColor: appColorBlack,
          ),
        ),
        SizedBox(height: 8.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: FormTextFieldWidget(
            maxLines: 5,
            hintText: context.l10n.writeAboutYourself,
            maxLength: state.bioMaxLength,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            initialValue: () => state.biography.value,
            onChanged: (value) => context.read<EditProfileBloc>().add(
              EditProfileEvent.updatedBiography(value),
            ),
            error: state.biography.error.value,
            showErrorText: state.status.isInvalidData,
            hideHint: true,
            readOnly: formSaving,
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleTextField<EditProfileBloc, EditProfileState>(
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleFirstNameVisibility(),
          ),
          title: context.l10n.firstName,
          visiableEnable: false,
          subtitle: state.firstName.variable.value,
          onChanged: (value) => context.read<EditProfileBloc>().add(
            EditProfileEvent.firstNameChanged(value),
          ),
          visibleSelector: (state) => state.firstName.isVisible,
          error: state.firstName.variable.error.value,
          showErrorText: state.status.isInvalidData,
          isLoading: formSaving,
        ),
        SizedBox(height: 8.h),
        FormVisibleTextField<EditProfileBloc, EditProfileState>(
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleLastNameVisibility(),
          ),
          title: context.l10n.lastName,
          subtitle: state.lastName.variable.value,
          onChanged: (value) => context.read<EditProfileBloc>().add(
            EditProfileEvent.lastNameChanged(value),
          ),
          visibleSelector: (state) => state.lastName.isVisible,
          error: state.lastName.variable.error.value,
          showErrorText: state.status.isInvalidData,
          isLoading: formSaving,
          visiableEnable: false,
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          BirthDateFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.age,
          selector: (state) => FieldWithVisibility(
            variable: state.dob,
            isVisible: state.isAgeVisible,
          ),
          valueToText: (value) => value.age.toString(),
          onPressed: null,
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleAgeVisibility(),
          ),
          error: state.dob.error.value,
          showErrorText: state.status.isInvalidData,
          isLoading: formSaving,
          addArrow: false,
          visiableEnable: false,
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          GenderFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.gender,
          selector: (state) => state.gender,
          valueToText: (value) =>
              value.value == null ? '' : value.value!.value(context),
          error: state.gender.variable.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () {
            final state = context.read<EditProfileBloc>().state;
            _selectDialogOpen(
              context: context,
              items: Gender.values,
              itemToString: (value) => value.value(context),
              listTitle: context.l10n.gender,
              selectedValue: state.gender.variable.value,
              onSelected: (value) => context.read<EditProfileBloc>().add(
                EditProfileEvent.genderChanged(value),
              ),
              listWidget: ListSelectedGroupDialog(
                items: Gender.groupValues,
                itemToString: (value) => value.value(context),
                selectedValue: state.gender.variable.value,
                title: context.l10n.gender,
              ),
            );
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleGenderVisibility(),
          ),
          isLoading: formSaving,
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          SexualityFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.sexuality,
          selector: (state) => state.sexuality,
          valueToText: (value) =>
              value.value == null ? '' : value.value!.value(context),
          error: state.sexuality.variable.error.value,
          showErrorText: state.status.isInvalidData,
          isLoading: formSaving,
          onPressed: () {
            final state = context.read<EditProfileBloc>().state;
            _selectDialogOpen(
              context: context,
              items: Sexuality.values,
              itemToString: (value) => value.value(context),
              listTitle: context.l10n.sexuality,
              selectedValue: state.sexuality.variable.value,
              onSelected: (value) => context.read<EditProfileBloc>().add(
                EditProfileEvent.sexualityChanged(value),
              ),
            );
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleSexualityVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          HeightFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.height,
          selector: (state) => state.height,
          isLoading: formSaving,
          valueToText: (value) => value.value == null
              ? ''
              : preferedSmallUnit?.formatHeight(context, value.value!) ??
                    '${value.value} ${context.l10n.cm}',
          error: state.height.variable.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () async {
            final result = await HeightContainer.show(
              context: context,
              selectedHeight: state.height.variable.value,
              preferedSmallUnit: preferedSmallUnit,
            );
            if (result != null && context.mounted) {
              context.read<EditProfileBloc>().add(
                EditProfileEvent.heightChanged(result),
              );
            }
          },
          visiableEnable: false,
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleHeightVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          BirthDateFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.dateOfBirth,
          isLoading: formSaving,
          selector: (state) => FieldWithVisibility(
            variable: state.dob,
            isVisible: state.isDobVisible,
          ),
          valueToText: (value) =>
              value.value == null ? '' : _dateFormat.format(value.value!),
          error: state.dob.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () async {
            final result = await SelectDateOfBirth.show(
              context: context,
              dateOfBirth: state.dob.value,
            );
            if (result != null && context.mounted) {
              context.read<EditProfileBloc>().add(
                EditProfileEvent.dobChanged(result),
              );
            }
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleDobVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          BirthDateFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.timeOfBirth,
          visiableEnable: false,
          isLoading: formSaving,
          selector: (state) => FieldWithVisibility(
            variable: state.dob,
            isVisible: state.isTobVisible,
          ),
          valueToText: (value) =>
              value.value == null ? '' : _timeFormat.format(value.value!),
          error: null,
          showErrorText: state.status.isInvalidData,
          onPressed: () async {
            final editProfileBloc = context.read<EditProfileBloc>()
              ..add(const EditProfileEvent.generateBirthTime());
            final cityBloc = context.read<LocationAutocompleteBloc>()
              ..add(const LocationAutocompleteEvent.getDetail());
            final result = await SelectTimeOfBirth.show(
              context: context,
              timeOfBirth:
                  editProfileBloc.state.dob.value ?? state.originalProfile?.dob,
              location: editProfileBloc.state.originalProfile?.bornLocation,
              selectedLocation: cityBloc.stream
                  .firstWhere(
                    (state) =>
                        state.selectionStatus !=
                        LocationAutocompleteEnum.geting,
                  )
                  .timeout(
                    const Duration(seconds: 5),
                    onTimeout: () => const LocationAutocompleteState(),
                  )
                  .then((value) {
                    final location = value.itemDetail?.location;
                    if (location != null) {
                      return LocationModel(
                        latitude: location.lat,
                        longitude: location.lng,
                      );
                    }
                    return null;
                  }),
            );
            if (result != null && context.mounted) {
              editProfileBloc.add(EditProfileEvent.dobChanged(result));
            }
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleTobVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        BlocBuilder<LocationAutocompleteBloc, LocationAutocompleteState>(
          buildWhen: (previous, current) =>
              previous.status != current.status ||
              previous.selectionStatus != current.selectionStatus ||
              previous.selectedItem != current.selectedItem,
          builder: (context, stateCity) {
            return FormVisibleDropDownTextField<
              Prediction,
              EditProfileBloc,
              EditProfileState
            >(
              onVisiblePressed: () => context.read<EditProfileBloc>().add(
                const EditProfileEvent.togglePlaceOfBirthVisibility(),
              ),
              title: context.l10n.placeOfBirth,
              visibleSelector: (state) => state.isPlaceOfBirthVisible,
              subtitle: () => state.placeOfBirth,
              hintText: context.l10n.placeOfBirthHint,
              emptyText: context.l10n.noCityWithThisName,
              onChanged: (value) => context
                  .read<LocationAutocompleteBloc>()
                  .add(LocationAutocompleteEvent.search(value)),
              showErrorText:
                  stateCity.selectionStatus ==
                  LocationAutocompleteEnum.invalidData,
              autofillHints: const [AutofillHints.addressCity],
              textCapitalization: TextCapitalization.sentences,
              error: (context) =>
                  stateCity.place.error.value(context) ??
                  (stateCity.itemDetail == null
                      ? context.l10n.locationNotFound
                      : null),
              onSelect: (item) => context.read<LocationAutocompleteBloc>().add(
                LocationAutocompleteEvent.select(item),
              ),
              itemsWidget: (Prediction? item) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(item?.title ?? '', style: TextStyles.font14w400),
                  Padding(
                    padding: EdgeInsetsGeometry.only(left: 4.w),
                    child: AppText(
                      item?.description ?? '',
                      style: TextStyles.font12w400,
                      textColor: textdarkgrey,
                    ),
                  ),
                ],
              ),
              horizontalPadding: 16.w,
              itemText: (Prediction value) => value.title ?? '',
              items: stateCity.items,
              selectItem: stateCity.selectedItem,
              isLoading: stateCity.status.isLoading,
              failure: stateCity.failure,
              readOnly: formSaving,
              onRetry: () {
                final bloc = context.read<LocationAutocompleteBloc>();
                bloc.add(
                  LocationAutocompleteEvent.search(bloc.state.place.value),
                );
              },
            );
          },
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          RelationshipGoalFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.relationshipGoals,
          isLoading: formSaving,
          selector: (state) => state.relationshipGoal,
          valueToText: (value) =>
              value.value == null ? '' : value.value!.value(context),
          error: state.relationshipGoal.variable.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () {
            final state = context.read<EditProfileBloc>().state;
            _selectDialogOpen(
              context: context,
              items: RelationshipGoal.values,
              itemToString: (value) => value.value(context),
              listTitle: context.l10n.relationshipGoal,
              selectedValue: state.relationshipGoal.variable.value,
              onSelected: (value) => context.read<EditProfileBloc>().add(
                EditProfileEvent.relationshipGoalChanged(value),
              ),
            );
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleRelationshipGoalVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          RelationshipTypeFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.relationshipType,
          isLoading: formSaving,
          selector: (state) => state.relationshipType,
          valueToText: (value) =>
              value.value == null ? '' : value.value!.value(context),
          error: state.relationshipType.variable.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () {
            final state = context.read<EditProfileBloc>().state;
            _selectDialogOpen(
              context: context,
              items: RelationshipType.values,
              itemToString: (value) => value.value(context),
              listTitle: context.l10n.relationshipType,
              selectedValue: state.relationshipType.variable.value,
              onSelected: (value) => context.read<EditProfileBloc>().add(
                EditProfileEvent.relationshipTypeChanged(value),
              ),
            );
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleRelationshipTypeVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          ChildrenFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.children,
          isLoading: formSaving,
          selector: (state) => state.children,
          valueToText: (value) =>
              value.value == null ? '' : value.value!.value(context),
          error: state.children.variable.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () {
            final state = context.read<EditProfileBloc>().state;
            _selectDialogOpen(
              context: context,
              items: Children.values,
              itemToString: (value) => value.value(context),
              listTitle: context.l10n.children,
              selectedValue: state.children.variable.value,
              onSelected: (value) => context.read<EditProfileBloc>().add(
                EditProfileEvent.childrenChanged(value),
              ),
            );
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleChildrenVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          FamilyPlanFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.familyPlans,
          isLoading: formSaving,
          selector: (state) => state.familyPlan,
          valueToText: (value) =>
              value.value == null ? '' : value.value!.value(context),
          error: state.familyPlan.variable.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () {
            final state = context.read<EditProfileBloc>().state;
            _selectDialogOpen(
              context: context,
              items: FamilyPlan.values,
              itemToString: (value) => value.value(context),
              listTitle: context.l10n.familyPlans,
              selectedValue: state.familyPlan.variable.value,
              onSelected: (value) => context.read<EditProfileBloc>().add(
                EditProfileEvent.familyPlanChanged(value),
              ),
            );
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleFamilyPlanVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          SmokingFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.smoking,
          isLoading: formSaving,
          selector: (state) => state.smoking,
          valueToText: (value) =>
              value.value == null ? '' : value.value!.value(context),
          error: state.smoking.variable.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () {
            final state = context.read<EditProfileBloc>().state;
            _selectDialogOpen(
              context: context,
              items: Smoke.values,
              itemToString: (value) => value.value(context),
              listTitle: context.l10n.smoking,
              selectedValue: state.smoking.variable.value,
              onSelected: (value) => context.read<EditProfileBloc>().add(
                EditProfileEvent.smokingChanged(value),
              ),
            );
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleSmokingVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          DrinkingFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.drinking,
          isLoading: formSaving,
          selector: (state) => state.drinking,
          valueToText: (value) =>
              value.value == null ? '' : value.value!.value(context),
          error: state.drinking.variable.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () {
            final state = context.read<EditProfileBloc>().state;
            _selectDialogOpen(
              context: context,
              items: Drinking.values,
              itemToString: (value) => value.value(context),
              listTitle: context.l10n.drinking,
              selectedValue: state.drinking.variable.value,
              onSelected: (value) => context.read<EditProfileBloc>().add(
                EditProfileEvent.drinkingChanged(value),
              ),
            );
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleDrinkingVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        FormVisibleAutoUpdateButton<
          DrugsFieldModel,
          EditProfileBloc,
          EditProfileState
        >(
          title: context.l10n.drugs,
          isLoading: formSaving,
          selector: (state) => state.drugs,
          valueToText: (value) =>
              value.value == null ? '' : value.value!.value(context),
          error: state.drugs.variable.error.value,
          showErrorText: state.status.isInvalidData,
          onPressed: () {
            final state = context.read<EditProfileBloc>().state;
            _selectDialogOpen(
              context: context,
              items: Drugs.values,
              itemToString: (value) => value.value(context),
              listTitle: context.l10n.drugs,
              selectedValue: state.drugs.variable.value,
              onSelected: (value) => context.read<EditProfileBloc>().add(
                EditProfileEvent.drugsChanged(value),
              ),
            );
          },
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleDrugsVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        BlocSelector<
          EditProfileBloc,
          EditProfileState,
          FieldWithVisibility<LoveLanguagesFieldModel>
        >(
          selector: (state) {
            return state.loveLanguages;
          },
          builder: (context, loveLanguages) {
            return FormVisibleButton<EditProfileBloc, EditProfileState>(
              title: context.l10n.loveLanguages,
              isVisible: loveLanguages.isVisible,
              error: state.loveLanguages.variable.error.value,
              isLoading: formSaving,
              showErrorText: state.status.isInvalidData,
              subtitle: (loveLanguages.variable.value ?? [])
                  .map((e) => e.shortValue(context))
                  .join(', '),
              onPressed: () async {
                final result = await Navigator.push<List<LoveLanguages>>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MultiListSelectedDialog(
                      selectedValue:
                          loveLanguages.variable.value ?? <LoveLanguages>[],
                      items: LoveLanguages.values,
                      itemToString: (value) => value.value(context),
                      allItem: LoveLanguages.preferNotToSay,
                      title: context.l10n.loveLanguagesTop2,
                      maxValues: 2,
                      itemTextWidget: (item) {
                        final isAll = item == LoveLanguages.preferNotToSay;
                        final texts = isAll
                            ? null
                            : [
                                TextSpan(
                                  text: ' (${context.l10n.displayedAs}',
                                  style:
                                      TextStyles.font15w400Height13Spacing041W,
                                ),
                                TextSpan(
                                  text: ' ${item.shortValue(context)}',
                                  style: TextStyles
                                      .font15w600Height13Spacing041W
                                      .copyWith(fontStyle: FontStyle.italic),
                                ),
                                TextSpan(
                                  text: ')',
                                  style:
                                      TextStyles.font15w400Height13Spacing041W,
                                ),
                              ];
                        return Text.rich(
                          TextSpan(
                            text: item.value(context),
                            style: TextStyles.font15w600Height13Spacing041W,
                            children: texts,
                          ),
                        );
                      },
                    ),
                  ),
                );
                if (result != null && context.mounted) {
                  context.read<EditProfileBloc>().add(
                    EditProfileEvent.loveLanguagesChanged(result),
                  );
                }
              },
              onVisiblePressed: () => context.read<EditProfileBloc>().add(
                const EditProfileEvent.toggleLoveLanguagesVisibility(),
              ),
            );
          },
        ),
        SizedBox(height: 8.h),
        FormVisibleButton<EditProfileBloc, EditProfileState>(
          title: context.l10n.upcomingPlans,
          isVisible: state.isUpcomingPlansVisible,
          isLoading: formSaving,
          error: null,
          visiableEnable: false,
          showErrorText: state.status.isInvalidData,
          subtitle: '',
          subtitleWidget: BlocBuilder<EditProfileBloc, EditProfileState>(
            buildWhen: (previous, current) {
              return previous.upcomingEventsCountLoadingStatus !=
                  current.upcomingEventsCountLoadingStatus;
            },
            builder: (context, upcState) {
              return SkeletonizerWidget(
                isLoading:
                    upcState.upcomingEventsCountLoadingStatus ==
                    LoadingStatus.loading,
                child: AppText(
                  (upcState.upcomingEventsCountLoadingStatus ==
                              LoadingStatus.initial
                          ? (state.originalProfile?.upcomingEventsCount ?? 0)
                          : upcState.originalProfile?.upcomingEventsCount ?? 0)
                      .toString(),
                  style: TextStyles.font14w400,
                  maxLines: 1,
                  textColor: appColorBlack,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            },
          ),
          onPressed: () async {
            await context.pushNamed(AppRoutes.events.name);
          },
          visibleSelector: (state) => state.isUpcomingPlansVisible,
          onVisiblePressed: () => context.read<EditProfileBloc>().add(
            const EditProfileEvent.toggleUpcomingPlansVisibility(),
          ),
        ),
        SizedBox(height: 8.h),
        SendingTextWidget(
          failure: state.failure,
          sendingText: context.l10n.saving,
          successText: context.l10n.profileUpdated,
          showSendingText: state.status.isSending,
          showSuccessText: state.status.isSuccess,
        ),
        SafeArea(top: false, child: SizedBox(height: 16.h)),
      ],
    );
  }

  Future<void> _selectDialogOpen<T>({
    required BuildContext context,
    required List<T> items,
    required String Function(T) itemToString,
    required String listTitle,
    required T? selectedValue,
    required void Function(T) onSelected,
    Widget? listWidget,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await Navigator.push<T>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            listWidget ??
            ListSelectedDialog<T>(
              selectedValue: selectedValue,
              items: items,
              itemToString: itemToString,
              title: listTitle,
            ),
      ),
    );
    if (result != null) {
      onSelected(result);
    }
  }
}
