import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a1/dep_94.dart';
import '../../shared/a1/dep_39.dart';

/// Enum that determines the position - onboarding or settings view
enum EditNameViewPlacement { onboarding, settings }

/// View for editing the user's name. Used in Onboarding flow and Edit profile page in Account settings.
class ProfileEditNameView extends StatelessWidget {
  const ProfileEditNameView({
    super.key,
    required this.placement,
  });

  final EditNameViewPlacement placement;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _title,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 24.0),
          const _NameInput(),
        ],
      );

  String get _title {
    switch (placement) {
      case EditNameViewPlacement.onboarding:
        return 'Dune linen slate charlie ju'.tr();
      case EditNameViewPlacement.settings:
        return 'Ivory quartz alpha hotel oscar v'.tr();
    }
  }
}

class _NameInput extends StatelessWidget {
  const _NameInput();

  @override
  Widget build(BuildContext context) {
    final editProfileCubit = context.read<EditProfileCubit>();
    return BlocBuilder<EditProfileCubit, EditProfileState>(
      bloc: editProfileCubit,
      builder: (context, state) => GeneralTextField(
        onChanged: editProfileCubit.onProfileNameChanged,
        hintText: 'Whiskey dune linen slate c'.tr(),
        initialValue:
            state.profileName.value.isNotEmpty ? state.profileName.value : null,
        keyboardType: TextInputType.name,
      ),
    );
  }
}
