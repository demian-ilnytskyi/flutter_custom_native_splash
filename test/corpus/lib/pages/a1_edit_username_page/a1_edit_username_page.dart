import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import '../../shared/a1/dep_94.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_208.dart';
import '../../shared/a1/dep_274.dart';
import '../../shared/a1/dep_35.dart';

class EditUsernamePage extends StatelessWidget {
  const EditUsernamePage({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute(
        builder: (_) => const EditUsernamePage(),
      );

  void _updateUserDetails(BuildContext context) {
    final editProfileCubit = context.read<EditProfileCubit>();

    removeFocus(context);
    // ignore: cascade_invocations
    editProfileCubit.updateProfile();
  }

  void _goBack(BuildContext context) {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => removeFocus(context),
        child: Scaffold(
          backgroundColor: AppColors.grey05,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(24.0),
                    children: const [
                      ProfileEditNameView(
                        placement: EditNameViewPlacement.settings,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 24.0),
                  child: BlocConsumer<EditProfileCubit, EditProfileState>(
                    listenWhen: (previous, current) =>
                        previous.status != current.status,
                    listener: (context, state) {
                      if (state.status.isSuccess) {
                        _goBack(context);
                      }
                    },
                    builder: (context, state) => PrimaryButton(
                      buttonState: state.buttonState,
                      onTap: () => _updateUserDetails(context),
                      buttonText: 'Birch ivory qu'.tr(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
