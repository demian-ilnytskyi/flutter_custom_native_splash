import 'dep_522.dart';
import 'dep_523.dart';
import 'dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_symbols_icons/symbols.dart';

class AccountSetUpBody extends StatelessWidget {
  const AccountSetUpBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = context.customTheme;
    return CustomScrollView(
      physics: const ScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(right: 16.w, left: 16.w, top: 24.h),
          sliver: BlocBuilder<AccountSetUpBloc, AccountSetUpState>(
            buildWhen: (previous, current) =>
                previous.formState != current.formState,
            builder: (context, state) {
              return SliverMainAxisGroup(
                slivers: [
                  SliverList.list(
                    children: [
                      Text(
                        context.l10n.accountSetUpTitle,
                        style: AppTextStyle.headingsDisplayMedium32,
                      ),
                      SizedBox(height: 24.h),
                      TextFieldWidget(
                        onChanged: (String value) =>
                            context.read<AccountSetUpBloc>().add(
                                  AccountSetUpEvent.firstNameUpdated(
                                    value,
                                  ),
                                ),
                        error: (context) =>
                            state.firstName.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        hintText: context.l10n.enterYourFirstName,
                        keyboardType: TextInputType.name,
                        title: context.l10n.firstName,
                        readOnly: state.formState.isUpdating,
                        fillColor: isDark ? theme.accentBG2 : null,
                        prefixIcon: Icon(
                          Symbols.person,
                          size: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      TextFieldWidget(
                        onChanged: (String value) =>
                            context.read<AccountSetUpBloc>().add(
                                  AccountSetUpEvent.lastNameUpdated(
                                    value,
                                  ),
                                ),
                        error: (context) => state.lastName.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        hintText: context.l10n.enterYourLastName,
                        keyboardType: TextInputType.name,
                        title: context.l10n.lastName,
                        readOnly: state.formState.isUpdating,
                        fillColor: isDark ? theme.accentBG2 : null,
                        prefixIcon: Icon(
                          Symbols.person,
                          size: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      TextFieldWidget(
                        onChanged: (String value) =>
                            context.read<AccountSetUpBloc>().add(
                                  AccountSetUpEvent.userNameUpdated(
                                    value,
                                  ),
                                ),
                        error: (context) => state.userName.error.value(context),
                        showErrorText: state.formState.isInvalid,
                        hintText: context.l10n.chooseUsername,
                        keyboardType: TextInputType.name,
                        title: context.l10n.username,
                        readOnly: state.formState.isUpdating,
                        fillColor: isDark ? theme.accentBG2 : null,
                        prefixIcon: Icon(
                          Symbols.person,
                          size: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SendingTextWidget(
                          failure: state.failure,
                          sendingText: context.l10n.passwordResetCodeSending,
                          successText: null,
                          showSendingText: state.formState.isUpdating,
                        ),
                        SizedBox(
                          height: 16.h,
                        ),
                        AppButton(
                          isLoading: state.formState.isUpdating,
                          text: context.l10n.save,
                          onPressed: () {
                            context.read<AccountSetUpBloc>().add(
                                  const AccountSetUpEvent.submitted(),
                                );
                            context.read<SubscribeCubit>().purchaseRequested();
                          },
                        ),
                        const FormBottomPaddingWidget(),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
