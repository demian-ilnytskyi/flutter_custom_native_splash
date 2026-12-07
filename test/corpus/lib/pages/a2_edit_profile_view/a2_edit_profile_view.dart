import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/a2/dep_280.dart';
import '../../shared/a2/dep_350.dart';
import '../../shared/a2/dep_354.dart';
import '../../shared/a2/dep_356.dart';
import '../../shared/a2/dep_345.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_330.dart';
import '../../shared/a2/dep_313.dart';
import '../../shared/a2/dep_310.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EditProfileBlocProvider(
      child: AppScaffold(
        appBar: CustomAppBar(
          path: null,
          padding: EdgeInsets.zero,
          children: [
            BlocSelector<EditProfileBloc, EditProfileState, bool>(
              selector: (state) => state.status.isSending,
              builder: (context, isLoading) {
                return ActionBarButton(
                  onPressed: isLoading
                      ? null
                      : () {
                          context.goNamed(AppRoutes.profile.name);
                        },
                  text: context.l10n.cancel,
                );
              },
            ),
            Expanded(
              child:
                  BlocSelector<
                    EditProfileBloc,
                    EditProfileState,
                    ({String? name, bool isLoading})
                  >(
                    selector: (state) => (
                      name: state.originalProfile?.firstName,
                      isLoading: state.loadingStatus.isLoading,
                    ),
                    builder: (context, state) {
                      return SkeletonizerWidget(
                        isLoading: state.isLoading,
                        child: AppText(
                          state.name ?? context.l10n.anonymous,
                          style: TextStyles.font22w500,
                          textColor: appColorBlack,
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
                  ),
            ),
            BlocBuilder<NetworkCubit, NetworkState>(
              builder: (context, networkState) {
                return BlocSelector<EditProfileBloc, EditProfileState, bool?>(
                  selector: (state) =>
                      networkState.status.isOffline ||
                          state.loadingStatus.isLoading
                      ? null
                      : state.status.isSending,
                  builder: (context, isLoading) => Opacity(
                    opacity: isLoading == null ? 0 : 1,
                    child: ActionBarButton(
                      isLoading: isLoading ?? false,
                      onPressed: isLoading == null
                          ? null
                          : () {
                              context.read<EditProfileBloc>().add(
                                const EditProfileEvent.submitted(),
                              );
                              context.read<LocationAutocompleteBloc>().add(
                                // ignore: lines_longer_than_80_chars
                                const LocationAutocompleteEvent.checkValidation(),
                              );
                            },
                      text: context.l10n.done,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        bottomSafeArea: false,
        body: const EditProfileBody(),
      ),
    );
  }
}
