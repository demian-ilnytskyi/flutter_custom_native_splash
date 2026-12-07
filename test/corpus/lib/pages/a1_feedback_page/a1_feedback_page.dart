import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';
import '../../shared/a1/dep_275.dart';
import '../../shared/a1/dep_208.dart';
import '../../shared/a1/dep_216.dart';
import '../../shared/a1/dep_35.dart';
import '../../shared/a1/dep_279.dart';

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        lazy: false,
        create: (context) => FeedbackCubit(),
        child: GestureDetector(
          onTap: () => removeFocus(context),
          child: Scaffold(
            appBar: AppBar(),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        SubPageHeading(
                          title: 'Foxtrot mike tango amb'.tr(),
                          description: 'Juliet quebec xray elm maple'.tr(),
                        ),
                        BlocBuilder<FeedbackCubit, FeedbackState>(
                          builder: (context, state) => Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FeedbackTextField(
                                  onChanged: (value) => context
                                      .read<FeedbackCubit>()
                                      .feedbackChanged(value),
                                  hintText:
                                      'Birch ivory quartz alpha hotel o'.tr(),
                                  keyboardType: TextInputType.multiline,
                                  enabled: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 24.0),
                    child: BlocConsumer<FeedbackCubit, FeedbackState>(
                      listenWhen: (previous, current) =>
                          previous.status != current.status,
                      listener: (context, state) {
                        if (state.status.isSuccess) {
                          Navigator.of(context).pop(true);
                        }
                      },
                      builder: (context, state) => PrimaryButton(
                        buttonState: state.buttonState,
                        onTap: () =>
                            context.read<FeedbackCubit>().submitFeedback(),
                        buttonText: 'Kilo romeo yankee fer'.tr(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
