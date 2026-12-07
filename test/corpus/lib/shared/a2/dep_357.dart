import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EditProfileBlocListener extends StatelessWidget {
  const EditProfileBlocListener({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LocationAutocompleteBloc, LocationAutocompleteState>(
          listenWhen: (previous, current) =>
              previous.selectionStatus != current.selectionStatus,
          listener: (context, state) {
            if (state.selectionStatus == LocationAutocompleteEnum.invalidData) {
              if (context.read<EditProfileBloc>().state.status !=
                  EditProfileEnum.invalidData) {
                context.dialog.showSnackBarTextDialog(
                  '${context.l10n.placeOfBirth}:'
                  // ignore: lines_longer_than_80_chars
                  ' ${state.place.error?.value(context) ?? (state.items.isEmpty ? context.l10n.locationNotFound : null)}',
                  textColor: appColorred,
                );
              }
            } else if (state.selectionStatus ==
                LocationAutocompleteEnum.success) {
              if (context.read<EditProfileBloc>().state.status ==
                  EditProfileEnum.generatedBirthTime) {
                return;
              }
              context.read<EditProfileBloc>().add(
                    EditProfileEvent.submitted(
                      placeOfBirth: state.itemDetail,
                      fromCitySelection: true,
                    ),
                  );
            }
          },
        ),
        BlocListener<EditProfileBloc, EditProfileState>(
          listener: (context, state) {
            if (state.cameraFailure == SomeFailure.cameraPermissionDenied) {
              context.dialog.cameraOpenSettingsDialog();
            } else {
              context.dialog.showErrorDialog(error: state.cameraFailure);
            }
          },
          listenWhen: (previous, current) =>
              previous.cameraFailure != current.cameraFailure,
        ),
        BlocListener<NetworkCubit, NetworkState>(
          listener: (context, state) {
            if (!state.status.isOffline) {
              if (state.inited) {
                context.read<EditProfileBloc>().add(
                      const EditProfileEvent.started(),
                    );
              }
            }
          },
        ),
        BlocListener<EditProfileBloc, EditProfileState>(
          listenWhen: (previous, current) =>
              previous.loadingStatus != current.loadingStatus,
          listener: (context, state) {
            if (state.loadingStatus == LoadingStatus.loaded ||
                state.loadingStatus == LoadingStatus.error) {
              context.read<LocationAutocompleteBloc>().add(
                    LocationAutocompleteEvent.search(state.placeOfBirth),
                  );
            }
          },
        ),
        BlocListener<EditProfileBloc, EditProfileState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            switch (state.status) {
              case EditProfileEnum.valid:
                context.read<LocationAutocompleteBloc>().add(
                      const LocationAutocompleteEvent.getDetail(),
                    );
              case EditProfileEnum.resetUnmidified:
              case EditProfileEnum.initial:
              case EditProfileEnum.generatedBirthTime:
              case EditProfileEnum.validReset:
                break;
              case EditProfileEnum.error:
                context.dialog.showErrorDialog(error: state.failure);
              case EditProfileEnum.inProgress:
                break;
              case EditProfileEnum.sending:
                context.dialog.showSnackBarTextDialog(context.l10n.saving);
              case EditProfileEnum.success:
                context.dialog.showSnackBarTextDialog(
                  context.l10n.profileUpdated,
                );
                context.goNamed(AppRoutes.profile.name);
              case EditProfileEnum.unmodified:
                context.goNamed(AppRoutes.profile.name);
              case EditProfileEnum.invalidData:
                final fields = <GeneralFieldModel<Object?>>[
                  state.biography,
                  state.firstName.variable,
                  state.lastName.variable,
                  state.gender.variable,
                  state.sexuality.variable,
                  state.height.variable,
                  state.dob,
                  state.relationshipGoal.variable,
                  state.relationshipType.variable,
                  state.children.variable,
                  state.familyPlan.variable,
                  state.smoking.variable,
                  state.drinking.variable,
                  state.drugs.variable,
                  state.loveLanguages.variable,
                ];

                for (final field in fields) {
                  if (!field.isValid) {
                    context.dialog.showSnackBarTextDialog(
                      '${field.fieldName.value(context)}:'
                      ' ${field.error?.value(context)}',
                      textColor: appColorred,
                    );
                    break;
                  }
                }
            }
          },
        ),
      ],
      child: child,
    );
  }
}
