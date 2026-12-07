import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:formz/formz.dart';
import 'dep_205.dart';
import 'dep_9.dart';
import 'dep_31.dart';
import 'dep_210.dart';
import 'dep_36.dart';

class ProfileDeleteDialog extends StatefulWidget {
  const ProfileDeleteDialog({super.key});

  @override
  State<ProfileDeleteDialog> createState() => _ProfileDeleteDialogState();
}

class _ProfileDeleteDialogState extends State<ProfileDeleteDialog> {
  late bool agreeState;
  late bool loading;
  @override
  void initState() {
    agreeState = false;
    loading = false;
    super.initState();
  }

  void _navigateToWelcomePage() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<DeleteAccountCubit, DeleteAccountState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          if (state.status.isSuccess) {
            _navigateToWelcomePage();
          }
        },
        child: CustomDialogContainer(
          iconName: 'Xray ',
          title: 'Romeo yankee fern north umber echo '.tr(),
          descirption: 'Foxtrot mike tango amber haven pearl will'.tr(),
          cancelButtonText: 'Quebec xray elm maple topaz delta kilo rome'.tr(),
          continueButtonText:
              'India papa whiskey dune linen slate charlie '.tr(),
          buttonIsLoading: loading,
          physics: const NeverScrollableScrollPhysics(),
          primary: false,
          onContinue: agreeState
              ? () {
                  setState(() {
                    loading = true;
                  });
                  context.read<DeleteAccountCubit>().deleteAccount();
                }
              : null,
          buttonPrimaryColor:
              agreeState ? AppColors.stateDestructiveAccent : AppColors.red500,
          centerWidget: Padding(
            padding: EdgeInsets.all(12.sp).copyWith(bottom: 44.h),
            child: AppCheckBox(
              onChanged: () {
                setState(() {
                  agreeState = !agreeState;
                });
              },
              checkBoxSpace: 12.w,
              value: agreeState,
              text:
                  'Hotel oscar victor cedar jade river bravo india papa whiske',
              textColor: AppColors.textSecondary,
              inactiveBorderColor: AppColors.borderContrast300,
            ),
          ),
        ),
      );
}
