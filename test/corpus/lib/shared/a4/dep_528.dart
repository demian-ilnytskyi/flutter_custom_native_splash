// ignore_for_file: lines_longer_than_80_chars, flutter_style_todos

import 'dep_527.dart';
import 'dep_525.dart';
import 'dep_529.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

class CreateDeckSubmissionBody extends StatefulWidget {
  const CreateDeckSubmissionBody({
    super.key,
    this.showQnAOption = true,
  });

  final bool showQnAOption;

  @override
  State<CreateDeckSubmissionBody> createState() =>
      _CreateDeckSubmissionBodyState();
}

class _CreateDeckSubmissionBodyState extends State<CreateDeckSubmissionBody> {
  final ScrollController _pageScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CreateDeckSubmissionBloc>().add(
            const CreateDeckSubmissionEvent.loadData(),
          );
    });
  }

  @override
  void dispose() {
    _pageScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = context.customTheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return BlocListener<CreateDeckSubmissionBloc, CreateDeckSubmissionState>(
      listenWhen: (p, c) => p.formState != c.formState,
      listener: (context, state) {
        if (state.formState.isSuccess) {
          context.goNamed(KRoute.profile.name);
        }
      },
      child: BlocBuilder<CreateDeckSubmissionBloc, CreateDeckSubmissionState>(
        builder: (context, state) {
          final isSubmitting = state.formState.processing;

          final isLoadingUniversities = state.universityLoadingStatus.isLoading;
          final universityTitles = state.searchUniversities;

          final selectedUniversity = state.university.value;
          
          // TODO
          // final isLoadingPricing = state.isLoadingPricing;
          // final pricingOptions = state.pricingOptions;
          // final selectedPrice = state.pricing.value;

          return Stack(
            children: [
              CustomScrollView(
                controller: _pageScrollController,
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.only(
                      left: 16.w,
                      right: 16.w,
                      top: 24.h,
                      bottom: (bottomInset > 0 ? bottomInset + 20.h : 120.h),
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate(
                        [
                          Text(
                            context.l10n.chooseUniversityOptional,
                            style: AppTextStyle.bodySemi18,
                          ),
                          SizedBox(height: 12.h),
                          AppDropDownTextField<String>(
                            isLoading: isLoadingUniversities,
                            items: universityTitles,
                            selectItem: selectedUniversity.isEmpty
                                ? null
                                : selectedUniversity,
                            itemText: (value) => value,
                            failure: state.universityFailure,
                            hintText: isLoadingUniversities
                                ? context.l10n.loadingUniversities
                                : context.l10n.universityNameHint,
                            fillColor: isDark ? theme.accentBG2 : null,
                            textStyle: isDark
                                ? AppTextStyle.bodyRegular14.copyWith(
                                    color: theme.accentWhite,
                                  )
                                : null,
                            hintStyle: isDark
                                ? AppTextStyle.bodyRegular14.copyWith(
                                    color: theme.textText3Inverse,
                                  )
                                : null,
                            onSelect: (value) => context
                                .read<CreateDeckSubmissionBloc>()
                                .add(
                                  CreateDeckSubmissionEvent.universityChanged(
                                    value,
                                  ),
                                ),
                            onChanged: (value) => context
                                .read<CreateDeckSubmissionBloc>()
                                .add(
                                  CreateDeckSubmissionEvent.searchUniversity(
                                    value,
                                  ),
                                ),
                            itemsWidget: (item) {
                              final isSelected = item == selectedUniversity;
                              return Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item ?? '',
                                      style: AppTextStyle.bodySemi14.copyWith(
                                        color: context
                                            .customTheme.textText1Inverse,
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Symbols.check,
                                      size: 18.sp,
                                      color:
                                          context.customTheme.textText1Inverse,
                                    ),
                                ],
                              );
                            },
                            showErrorText: state.formState.isInvalid,
                            error: (context) =>
                                state.university.error?.value(context),
                            readOnly: state.formState.processing,
                          ),
                          SizedBox(height: 20.h),
                          Text(
                            context.l10n.aboutLabel,
                            style: AppTextStyle.bodySemi18,
                          ),
                          SizedBox(height: 12.h),
                          TextFieldWidget(
                            onChanged: (value) => context
                                .read<CreateDeckSubmissionBloc>()
                                .add(
                                  CreateDeckSubmissionEvent.aboutChanged(value),
                                ),
                            error: (context) =>
                                state.about.error?.value(context),
                            showErrorText: state.formState.isInvalid,
                            hintText: context.l10n.deckExplanationHint,
                            fillColor: isDark ? theme.accentBG2 : null,
                            textStyle: isDark
                                ? AppTextStyle.bodyRegular14.copyWith(
                                    color: theme.accentWhite,
                                  )
                                : null,
                            hintStyle: isDark
                                ? AppTextStyle.bodyRegular14.copyWith(
                                    color: theme.textText3Inverse,
                                  )
                                : null,
                            readOnly: false,
                            keyboardType: TextInputType.multiline,
                            minLines: 4,
                            maxLines: 6,
                            maxLength: 500,
                          ),
                          SizedBox(height: 24.h),
                          if (widget.showQnAOption) ...[
                            Text(
                              context.l10n.testFeatureOptional,
                              style: AppTextStyle.bodySemi18,
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              context.l10n.qnaTestFeatureDescription,
                              style: AppTextStyle.bodyMedium12.copyWith(
                                color: context.customTheme.textText3Inverse,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            AppBannerSwitcher(
                              title: context.l10n.createQnATestCards,
                              value: state.isQnAEnabled,
                              onChanged: (value) => context
                                  .read<CreateDeckSubmissionBloc>()
                                  .add(
                                    CreateDeckSubmissionEvent.qnaToggled(value),
                                  ),
                              icon: Icon(
                                Symbols.help,
                                size: 18.sp,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 24.h),
                          ],
                          // TODO
                          //   Text(
                          //     context.l10n.monetizationLabel,
                          //     style: AppTextStyle.bodySemi18,
                          //   ),
                          //   SizedBox(height: 12.h),
                          //   AppBannerSwitcher(
                          //     title: context.l10n.monetizeToggle,
                          //     value: state.isMonetized,
                          //     onChanged: (value) {
                          //       context.read<CreateDeckSubmissionBloc>().add(
                          //             CreateDeckSubmissionEvent
                          //                 .monetizationToggled(
                          //               value,
                          //             ),
                          //           );
                          //       if (value) {
                          //         WidgetsBinding.instance
                          //             .addPostFrameCallback((_) {
                          //           if (!_pageScrollController.hasClients) {
                          //             return;
                          //           }
                          //           _pageScrollController.animateTo(
                          //             _pageScrollController
                          //                 .position.maxScrollExtent,
                          //             duration: const Duration(milliseconds: 250),
                          //             curve: Curves.easeOut,
                          //           );
                          //         });
                          //       }
                          //     },
                          //     icon: Icon(
                          //       Symbols.attach_money,
                          //       size: 18.sp,
                          //       color: Colors.white,
                          //     ),
                          //   ),
                          //   if (state.showPrice) ...[
                          //     SizedBox(height: 12.h),
                          //     AppDropDownTextField<String>(
                          //       isLoading: isLoadingPricing,
                          //       items: pricingOptions,
                          //       selectItem:
                          //           selectedPrice.isEmpty ? null : selectedPrice,
                          //       itemText: (value) => value,
                          //       hintText: isLoadingPricing
                          //           ? context.l10n.loadingPrices
                          //           : context.l10n.selectPriceHint,
                          //       onSelect: (value) => context
                          //           .read<CreateDeckSubmissionBloc>()
                          //           .add(
                          //             CreateDeckSubmissionEvent.pricingChanged(
                          //               value,
                          //             ),
                          //           ),
                          //       itemsWidget: (item) {
                          //         final isSelected = item == selectedPrice;
                          //         return Row(
                          //           children: [
                          //             Expanded(
                          //               child: Text(
                          //                 item ?? '',
                          //                 style: AppTextStyle.bodySemi14.copyWith(
                          //                   color: context
                          //                       .customTheme.textText1Inverse,
                          //                 ),
                          //               ),
                          //             ),
                          //             if (isSelected)
                          //               Icon(
                          //                 Symbols.check,
                          //                 size: 18.sp,
                          //                 color: context
                          //                     .customTheme.textText1Inverse,
                          //               ),
                          //           ],
                          //         );
                          //       },
                          //       showErrorText: state.formState.isInvalid,
                          //       error: (context) =>
                          //           state.pricing.error?.value(context),
                          //       readOnly: true,
                          //       keyboardType: TextInputType.none,
                          //     ),
                          //   ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 16.w,
                right: 16.w,
                bottom: 1.h,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SendingTextWidget(
                      failure: state.failure,
                      failureText:
                          state.failure == SomeFailure.creationLimitReached
                              ? state.failure!.message
                              : (state.failure != null
                                  ? context.l10n.errorCreatingDeck
                                  : null),
                      sendingText: context.l10n.changesSendInProgress,
                      successText: context.l10n.dataIsUpdatedSuccess,
                      showSuccessText:
                          state.formState == CreateDeckSubmissionEnum.success,
                      showSendingText: state.formState ==
                          CreateDeckSubmissionEnum.saveInProgress,
                    ),
                    SizedBox(height: 8.h),
                    NextPrimaryButton(
                      label: context.l10n.submit,
                      isLoading: isSubmitting,
                      onPressed: isSubmitting
                          ? null
                          : () {
                              context.read<CreateDeckSubmissionBloc>().add(
                                    const CreateDeckSubmissionEvent.submitted(),
                                  );
                            },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
