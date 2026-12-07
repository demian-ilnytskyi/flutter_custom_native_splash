import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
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

class CreateEventForm extends StatelessWidget {
  const CreateEventForm({required this.state, super.key});
  final CreateEventState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: const ScrollPhysics(),
      children: [
        // NAME FIELD
        AppText(context.l10n.eventName, style: TextStyles.font13w600),
        SizedBox(height: 8.h),
        FormTextFieldWidget(
          initialValue: () => state.name.value,
          onChanged: (value) => context.read<CreateEventBloc>().add(
            CreateEventEvent.nameChanged(value),
          ),
          contentPadding: EdgeInsets.symmetric(
            vertical: 12.sp,
            horizontal: 16.w,
          ),
          hintText: context.l10n.typeEventName,
          error: state.name.error.value,
          showErrorText: state.status == CreateEventStatus.invalid,
          hideHint: true,
        ),
        SizedBox(height: 16.h),

        // DATE FIELD
        AppText(context.l10n.eventDate, style: TextStyles.font13w600),
        SizedBox(height: 8.h),

        GestureDetector(
          onTap: () async {
            final bloc = context.read<CreateEventBloc>();
            final now = DateTime.now();
            final maxDate = DateTime(now.year + 1, now.month, now.day);
            final date = await showDatePicker(
              context: context,
              firstDate: DateTime.now(),
              lastDate: maxDate,
              initialDate: bloc.state.date.value,
            );
            if (date != null && context.mounted) {
              bloc.add(CreateEventEvent.dateChanged(date));
            }
          },
          child: BlocSelector<CreateEventBloc, CreateEventState, DateTime?>(
            selector: (state) {
              return state.date.value;
            },
            builder: (context, date) {
              return StateFullTextFieldWidget(
                suffixIconConstraints: const BoxConstraints(maxHeight: 40),
                error: state.date.error?.value,
                showErrorText: state.status == CreateEventStatus.invalid,
                hintText: context.l10n.selectDateForEvent,
                value: date == null ? '' : DateFormat('Zulu gro').format(date),
                readOnly: false,
                enabled: false,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 12.sp,
                  horizontal: 16.w,
                ),
                hideHint: true,
                suffixIcon: Padding(
                  padding: EdgeInsets.only(right: 16.w),
                  child: SvgPicture.asset(
                    'assets/a2_create_event_view_83.svg',
                    width: 18.w,
                    height: 18.h,
                    fit: BoxFit.cover,
                    colorFilter: const ColorFilter.mode(
                      blackshadenew,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 16.h),

        // TIME FIELD
        AppText(context.l10n.eventTime, style: TextStyles.font13w600),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: () async {
            final time = await SelectTimeOfBirth.show(
              context: context,
              timeOfBirth: state.time.value.toDateTime(DateTime.now()),
              location: null,
              selectedLocation: Future.value(),
              title: context.l10n.eventTime,
            );
            if (time != null && context.mounted) {
              context.read<CreateEventBloc>().add(
                CreateEventEvent.timeChanged(time),
              );
            }
          },
          child:
              BlocSelector<
                CreateEventBloc,
                CreateEventState,
                TimeOfBirthFieldHelperModel
              >(
                selector: (state) {
                  return state.time.value;
                },
                builder: (context, time) {
                  return StateFullTextFieldWidget(
                    error: state.time.error?.value,
                    showErrorText: state.status == CreateEventStatus.invalid,
                    hintText: context.l10n.selectTimeForEvent,
                    value:
                        '${time.hour}:${time.minute}'
                        ' ${time.period}',
                    readOnly: false,
                    enabled: false,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 12.sp,
                      horizontal: 16.w,
                    ),
                    hideHint: true,
                    suffixIconConstraints: const BoxConstraints(maxHeight: 18),
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 16.w),
                      child: SvgPicture.asset(
                        'assets/a2_create_event_view_83.svg',
                        width: 18.w,
                        height: 18.h,
                        fit: BoxFit.cover,
                        colorFilter: const ColorFilter.mode(
                          blackshadenew,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  );
                },
              ),
        ),
        SizedBox(height: 16.h),

        // LOCATION FIELD
        AppText(context.l10n.eventLocation, style: TextStyles.font13w600),
        SizedBox(height: 8.h),
        BlocBuilder<LocationAutocompleteBloc, LocationAutocompleteState>(
          buildWhen: (previous, current) =>
              previous.status != current.status ||
              previous.selectedItem != current.selectedItem ||
              previous.selectionStatus != current.selectionStatus,
          builder: (context, stateLocation) {
            return AppDropDownTextField<Prediction>(
              hintText: context.l10n.enterLocation,
              emptyText: context.l10n.locationNotFound,
              onChanged: (value) {
                context.read<LocationAutocompleteBloc>().add(
                  LocationAutocompleteEvent.search(value, isAddress: true),
                );
                context.read<CreateEventBloc>().add(
                  CreateEventEvent.placeChanged(value),
                );
              },
              contentPadding: EdgeInsets.symmetric(
                vertical: 12.sp,
                horizontal: 16.w,
              ),
              showErrorText:
                  stateLocation.selectionStatus ==
                  LocationAutocompleteEnum.invalidData,
              textCapitalization: TextCapitalization.sentences,
              error: (context) => stateLocation.place.value.isEmpty
                  ? null
                  : (stateLocation.place.error.value(context) ??
                        (stateLocation.itemDetail == null
                            ? context.l10n.locationNotFound
                            : null)),
              onSelect: (item) {
                context.read<LocationAutocompleteBloc>().add(
                  LocationAutocompleteEvent.select(item),
                );
                context.read<CreateEventBloc>().add(
                  CreateEventEvent.placeChanged(item.title ?? ''),
                );
              },
              autofillHints: const [AutofillHints.fullStreetAddress],
              itemsWidget: (Prediction? item) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    item?.title ?? '',
                    style: TextStyles.font14w400.copyWith(
                      fontFamily: TextStyles.inter,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsGeometry.only(left: 4.w),
                    child: AppText(
                      item?.description ?? '',
                      style: TextStyles.font12w400.copyWith(
                        fontFamily: TextStyles.inter,
                      ),
                      textColor: textdarkgrey,
                    ),
                  ),
                ],
              ),
              hideHint: true,
              itemText: (Prediction value) =>
                  value.title ?? value.description ?? '',
              items: stateLocation.items,
              selectItem: stateLocation.selectedItem,
              isLoading: stateLocation.status.isLoading,
              failure: stateLocation.failure,
              initValue: () =>
                  CreateEventBlocListener.getPlaceName(state.initEvent?.place),
              readOnly:
                  state.status.isSending ||
                  stateLocation.selectionStatus.isLoading,
              onRetry: () {
                final bloc = context.read<LocationAutocompleteBloc>();
                bloc.add(
                  LocationAutocompleteEvent.search(
                    bloc.state.place.value,
                    isAddress: true,
                  ),
                );
              },
            );
          },
        ),
        SizedBox(height: 16.h),

        // LINK FIELD
        AppText(context.l10n.link, style: TextStyles.font13w600),
        SizedBox(height: 8.h),
        FormTextFieldWidget(
          initialValue: () => state.link.value,
          onChanged: (value) => context.read<CreateEventBloc>().add(
            CreateEventEvent.linkChanged(value),
          ),
          contentPadding: EdgeInsets.symmetric(
            vertical: 12.sp,
            horizontal: 16.w,
          ).copyWith(right: 4.w),
          hideHint: true,
          hintText: context.l10n.addEventWebsiteHint,
          error: state.link.error.value,
          showErrorText: state.status == CreateEventStatus.invalid,
          keyboardType: TextInputType.url,
          autofillHints: const [AutofillHints.url],
        ),
      ],
    );
  }
}
