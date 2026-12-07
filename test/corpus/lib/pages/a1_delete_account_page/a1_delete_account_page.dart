import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import '../../shared/a1/dep_205.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_215.dart';
import '../../shared/a1/dep_216.dart';
import '../../shared/a1/dep_217.dart';
import '../../shared/a1/dep_35.dart';
import '../../shared/a1/dep_219.dart';
import '../../shared/a1/dep_222.dart';

class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({super.key});

  static MaterialPageRoute<void> route() => MaterialPageRoute<void>(
        builder: (_) => const DeleteAccountPage(),
      );

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  void _toggleDeleteCheckbox(bool? value, BuildContext context) {
    final deleteAccountCubit = context.read<DeleteAccountCubit>();
    // ignore: cascade_invocations
    deleteAccountCubit.toggleDeleteConfirmationCheck(value ?? false);
  }

  void _toggleDeleteDataCheckbox(bool? value, BuildContext context) {
    final deleteAccountCubit = context.read<DeleteAccountCubit>();
    // ignore: cascade_invocations
    deleteAccountCubit.toggleDeleteDataConfirmationCheck(value ?? false);
  }

  Future<void> _openDeleteAccountDialog(BuildContext context) async {
    final deleteAccountCubit = context.read<DeleteAccountCubit>();
    final result = await showDeleteAccountConfirmationDialog(context);

    if (result == DialogResult.confirm) {
      await deleteAccountCubit.deleteAccount();
    }
  }

  void _navigateToWelcomePage() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => const WelcomePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider<DeleteAccountCubit>(
        create: (context) => DeleteAccountCubit(),
        child: Scaffold(
          appBar: AppBar(),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      SubPageHeading(
                        title: 'Juliet quebec xray elm maple'.tr(),
                        description: 'Umber echo lima sierra zulu grove '.tr(),
                      ),
                      BlocBuilder<DeleteAccountCubit, DeleteAccountState>(
                        builder: (context, state) => Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxTile(
                              value: state.deleteConfirmationCheck,
                              onChanged: (value) =>
                                  _toggleDeleteCheckbox(value, context),
                              title:
                                  'Echo lima sierra zulu grove olive vale foxt'
                                      .tr(),
                            ),
                            CheckboxTile(
                              value: state.deleteDataConfirmationCheck,
                              onChanged: (value) =>
                                  _toggleDeleteDataCheckbox(value, context),
                              title:
                                  'Quartz alpha hotel oscar victor cedar jade river'
                                      .tr(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 24.0),
                  child: BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
                    listenWhen: (previous, current) =>
                        previous.status != current.status,
                    listener: (context, state) {
                      if (state.status.isSuccess) {
                        _navigateToWelcomePage();
                      }
                    },
                    builder: (context, state) => PrimaryButton(
                      buttonState: state.buttonState,
                      onTap: () => _openDeleteAccountDialog(context),
                      buttonText: 'Topaz delta kilo romeo ya'.tr(),
                      backgroundColor: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
