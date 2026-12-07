// ignore_for_file: lines_longer_than_80_chars, flutter_style_todos

import 'dep_617.dart';
import 'dep_622.dart';
import 'dep_623.dart';
import 'dep_525.dart';
import 'dep_529.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_symbols_icons/symbols.dart';

class EditDeckBody extends StatelessWidget {
  const EditDeckBody({required this.state, required this.deckId, super.key});
  final EditDeckState state;
  final int deckId;

  @override
  Widget build(BuildContext context) {
    if (state.cards.isEmpty) {
      if (state.loadingStatus.isLoading) {
        return const Center(child: CircularProgressIndicator());
      } else if (state.loadingStatus == LoadingStatus.error) {
        return TryAgainWidget(
          failure: state.failure,
          onPressed: () => context.read<EditDeckBloc>().add(
                EditDeckEvent.started(deckId),
              ),
        );
      }
    }
    if (state.step == 1) {
      return _Step1Body(state: state);
    }
    return _Step2Body(state: state);
  }
}

class _Step1Body extends StatelessWidget {
  const _Step1Body({required this.state});
  final EditDeckState state;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    return Stack(
      children: [
        Column(
          children: [
            SizedBox(height: 32.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: AppManualFlowTextField(
                title: context.l10n.fileNameLabel,
                hintText: context.l10n.fileNameHint,
                initialValue: state.fileName.value,
                isInitiallyValid: state.fileName.isValid,
                maxLength: Config.kMaxFileNameLength,
                showCounter: true,
                error: (context) => state.fileName.isNotValid
                    ? state.fileName.error?.value(context)
                    : null,
                showErrorText: state.fileName.isNotValid,
                onChanged: (value) => context.read<EditDeckBloc>().add(
                      EditDeckEvent.manualFileNameChanged(value),
                    ),
                prefixIcon: Padding(
                  padding: EdgeInsets.only(left: 16.w, right: 4.w),
                  child: SvgImageWidget(
                    KIconPath.fileName,
                    color: theme.textText1Inverse,
                    size: 20.w,
                  ),
                ),
              ),
            ),
            SizedBox(height: 24.h),
            Expanded(
              child: state.cards.isEmpty
                  ? EmptyListWidget(
                      message: context.l10n.emptyList,
                    )
                  : CardListWidget(
                      cards: state.cards,
                      hasMoreCards: state.hasMoreCards,
                      hasError: state.loadingStatus.isError,
                      failure: state.failure,
                    ),
            ),
          ],
        ),
        Positioned(
          right: 16.w,
          bottom: 80.h,
          child: AppFloatingButton(
            onPressed: () => AddEditCardBottomSheet.show(context),
          ),
        ),
        Positioned(
          left: 16.w,
          right: 16.w,
          bottom: 1.h,
          child: NextPrimaryButton(
            label: context.l10n.nextPrimaryButton,
            onPressed: () => context
                .read<EditDeckBloc>()
                .add(const EditDeckEvent.nextStep()),
            isEnabled: state.cards.isNotEmpty && state.fileName.isValid,
          ),
        ),
      ],
    );
  }
}

class _Step2Body extends StatefulWidget {
  const _Step2Body({required this.state});
  final EditDeckState state;

  @override
  State<_Step2Body> createState() => _Step2BodyState();
}

class _Step2BodyState extends State<_Step2Body> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = context.customTheme;

    final state = widget.state;

    final isSubmitting = state.status == EditDeckStatus.inProgress;
    final selectedUniversity = state.university.value;
    // TODO
    // final selectedPrice = state.pricing.value;

    return Stack(
      children: [
        CustomScrollView(
          controller: _scrollController,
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
                      isLoading: state.universityLoadingStatus.isLoading,
                      items: state.searchUniversities,
                      onChanged: (value) => context.read<EditDeckBloc>().add(
                            EditDeckEvent.searchUniversity(value),
                          ),
                      selectItem: selectedUniversity.isEmpty
                          ? null
                          : selectedUniversity,
                      itemText: (value) => value,
                      failure: state.universityFailure,
                      hintText: state.universityLoadingStatus.isLoading
                          ? context.l10n.loadingUniversities
                          : context.l10n.universityNameHint,
                      onSelect: (value) => context.read<EditDeckBloc>().add(
                            EditDeckEvent.universityChanged(value),
                          ),
                      itemsWidget: (item) {
                        final isSelected = item == selectedUniversity;
                        return Row(
                          children: [
                            Expanded(
                              child: Text(
                                item ?? '',
                                style: AppTextStyle.bodySemi14.copyWith(
                                  color: theme.textText1Inverse,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Icon(
                                Symbols.check,
                                size: 18.sp,
                                color: theme.textText1Inverse,
                              ),
                          ],
                        );
                      },
                      showErrorText: state.status == EditDeckStatus.failure,
                      error: (context) =>
                          state.university.error?.value(context),
                      readOnly: state.status == EditDeckStatus.inProgress,
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      context.l10n.aboutLabel,
                      style: AppTextStyle.bodySemi18,
                    ),
                    SizedBox(height: 12.h),
                    TextFieldWidget(
                      onChanged: (value) => context.read<EditDeckBloc>().add(
                            EditDeckEvent.aboutChanged(value),
                          ),
                      error: (context) => state.about.error?.value(context),
                      showErrorText: state.status == EditDeckStatus.failure,
                      hintText: context.l10n.deckExplanationHint,
                      initValue: () => state.about.value,
                      readOnly: false,
                      keyboardType: TextInputType.multiline,
                      minLines: 4,
                      maxLines: 6,
                      maxLength: 500,
                    ),
                    SizedBox(height: 24.h),
                    // TODO
                    // Text(
                    //   context.l10n.monetizationLabel,
                    //   style: AppTextStyle.bodySemi18,
                    // ),
                    // SizedBox(height: 12.h),
                    // AppBannerSwitcher(
                    //   title: context.l10n.monetizeToggle,
                    //   value: state.isMonetized,
                    //   onChanged: (value) {
                    //     context.read<EditDeckBloc>().add(
                    //           EditDeckEvent.monetizationToggled(
                    //             value: value,
                    //           ),
                    //         );
                    //     if (value) {
                    //       WidgetsBinding.instance.addPostFrameCallback((_) {
                    //         if (!_scrollController.hasClients) return;
                    //         _scrollController.animateTo(
                    //           _scrollController.position.maxScrollExtent,
                    //           duration: const Duration(milliseconds: 250),
                    //           curve: Curves.easeOut,
                    //         );
                    //       });
                    //     }
                    //   },
                    //   icon: Icon(
                    //     Symbols.attach_money,
                    //     size: 18.sp,
                    //     color: Colors.white,
                    //   ),
                    // ),
                    // if (state.showPrice) ...[
                    //   SizedBox(height: 12.h),
                    //   AppDropDownTextField<String>(
                    //     isLoading: state.isLoadingPricing,
                    //     items: state.pricingOptions,
                    //     selectItem:
                    //         selectedPrice.isEmpty ? null : selectedPrice,
                    //     itemText: (value) => value,
                    //     hintText: state.isLoadingPricing
                    //         ? context.l10n.loadingPrices
                    //         : context.l10n.selectPriceHint,
                    //     onSelect: (value) => context
                    //         .read<EditDeckBloc>()
                    //         .add(EditDeckEvent.pricingChanged(value)),
                    //     itemsWidget: (item) {
                    //       final isSelected = item == selectedPrice;
                    //       return Row(
                    //         children: [
                    //           Expanded(
                    //             child: Text(
                    //               item ?? '',
                    //               style: AppTextStyle.bodySemi14.copyWith(
                    //                 color: theme.textText1Inverse,
                    //               ),
                    //             ),
                    //           ),
                    //           if (isSelected)
                    //             Icon(
                    //               Symbols.check,
                    //               size: 18.sp,
                    //               color: theme.textText1Inverse,
                    //             ),
                    //         ],
                    //       );
                    //     },
                    //     showErrorText: state.status == EditDeckStatus.failure,
                    //     error: (context) =>
                    //         state.pricing.error?.value(context),
                    //     readOnly: true,
                    //     keyboardType: TextInputType.none,
                    //   ),
                    // ],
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
                sendingText: context.l10n.changesSendInProgress,
                successText: context.l10n.dataIsUpdatedSuccess,
                showSuccessText: state.status == EditDeckStatus.success,
                showSendingText: state.status == EditDeckStatus.inProgress,
              ),
              SizedBox(height: 8.h),
              NextPrimaryButton(
                label: context.l10n.save,
                isLoading: isSubmitting,
                onPressed: isSubmitting
                    ? null
                    : () => context
                        .read<EditDeckBloc>()
                        .add(const EditDeckEvent.submit()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
