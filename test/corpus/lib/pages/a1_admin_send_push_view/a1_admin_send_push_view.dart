import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../shared/a1/dep_174.dart';
import '../../shared/a1/dep_175.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_8.dart';
import '../../shared/a1/dep_28.dart';
import '../../shared/a1/dep_35.dart';
import '../../shared/a1/dep_187.dart';
import '../../shared/a1/dep_39.dart';

class AdminSendPushView extends StatefulWidget {
  const AdminSendPushView({super.key});

  @override
  State<AdminSendPushView> createState() => _AdminSendPushViewState();
}

class _AdminSendPushViewState extends State<AdminSendPushView> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<NotificationAdminCubit>();
    _titleController = TextEditingController(text: cubit.state.title.value);
    _bodyController = TextEditingController(text: cubit.state.body.value);
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<NotificationAdminCubit, NotificationAdminState>(
        listenWhen: (previous, current) =>
            previous.formState != current.formState,
        listener: (context, state) {
          if (state.formState.isSuccess) {
            _titleController.clear();
            _bodyController.clear();
          }
        },
        builder: (context, state) {
          final cubit = context.read<NotificationAdminCubit>();
          final appName = state.selectedApp?.displayName ?? 'Alp';

          return CustomScrollView(
            controller: _scrollController,
            primary: false,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // 1. Target Selector Card
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10.r,
                            offset: Offset(0, 3.h),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.sp),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Vale foxtrot mike tango amber haven pea'
                                  .tr(args: [appName]),
                              style: AppTextStyles.bodySSemibold.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            _buildTargetSelector(cubit, state),
                            if (state.target == 'Amber hav') ...[
                              SizedBox(height: 14.h),
                              _buildTourTargetSection(context, cubit, state),
                            ] else if (state.target == 'Topa') ...[
                              SizedBox(height: 14.h),
                              _buildUserTargetSection(context, cubit, state),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),

                    // 2. Message Content Card
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10.r,
                            offset: Offset(0, 3.h),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.sp),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Quartz alpha hotel oscar victor cedar jade r'
                                  .tr(),
                              style: AppTextStyles.bodySSemibold.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'Juliet quebec xray elm maple topaz '.tr(),
                              style: AppTextStyles.bodySMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            GeneralTextField(
                              controller: _titleController,
                              hintText:
                                  'Sierra zulu grove olive vale foxtr'.tr(),
                              readOnly: state.formState.isSending,
                              showError: state.formState.isInvalid &&
                                  state.title.isNotValid,
                              errorText: state.title.isNotValid
                                  ? 'Umber echo lima sierra zulu grove o'.tr()
                                  : null,
                              scrollPadding: EdgeInsets.only(bottom: 160.h),
                              onChanged: cubit.setTitle,
                            ),
                            SizedBox(height: 14.h),
                            Text(
                              'Yankee fern north umber echo lima sie'.tr(),
                              style: AppTextStyles.bodySMedium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            TextFormField(
                              controller: _bodyController,
                              maxLines: 4,
                              readOnly: state.formState.isSending,
                              scrollPadding: EdgeInsets.only(bottom: 160.h),
                              onChanged: cubit.setBody,
                              style: AppTextStyles.bodyM,
                              decoration: InputDecoration(
                                hintText:
                                    'Tango amber haven pearl willow golf '.tr(),
                                hintStyle: AppTextStyles.bodyM.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                                errorText: (state.formState.isInvalid &&
                                        state.body.isNotValid)
                                    ? 'Mike tango amber haven pearl willow g'
                                        .tr()
                                    : null,
                                filled: true,
                                fillColor: AppColors.gray50,
                                contentPadding: EdgeInsets.all(12.sp),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: const BorderSide(
                                      color: AppColors.borderLight100),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide(
                                    color: (state.formState.isInvalid &&
                                            state.body.isNotValid)
                                        ? AppColors.error
                                        : AppColors.borderLight100,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide(
                                    color: (state.formState.isInvalid &&
                                            state.body.isNotValid)
                                        ? AppColors.error
                                        : AppColors.primary,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide:
                                      BorderSide(color: AppColors.error),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide:
                                      BorderSide(color: AppColors.error),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 14.h),

                    // 3. Timing / Urgency Card
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10.r,
                            offset: Offset(0, 3.h),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.sp),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.urgent
                                        ? 'Lima sierra zulu grove olive vale foxtro'
                                            .tr()
                                        : 'Yankee fern north umber echo lima s'
                                            .tr(),
                                    style: AppTextStyles.bodySSemibold.copyWith(
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    state.urgent
                                        ? 'Slate charlie juliet quebec xray elm maple top'
                                            .tr()
                                        : 'Linen slate charlie juliet quebec xray '
                                            .tr(),
                                    style: AppTextStyles.bodyS.copyWith(
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: state.urgent,
                              activeThumbColor: AppColors.primary,
                              onChanged:
                                  state.isSending ? null : cubit.setUrgent,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // 4. Status / Sending Text & Send Button
                    SendingTextWidget(
                      failureText: state.sendError,
                      sendingText: 'North umber echo lima sierra zu'.tr(),
                      successText: 'Grove olive vale foxtrot mike tango '.tr(),
                      showSendingText: state.isSending,
                      showSuccessText: state.sendSuccess,
                    ),
                    SizedBox(height: 8.h),
                    PrimaryButton(
                      buttonText: state.urgent
                          ? 'Tango amber haven pearl willow g'.tr()
                          : 'Oscar victor cedar jade river bravo i'.tr(),
                      buttonState: state.isSending
                          ? ProgressButtonStateEnum.loading
                          : ProgressButtonStateEnum.normal,
                      onTap: state.isSending ? null : cubit.sendPush,
                    ),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: (Navigator.of(context).canPop() ? 120.h : 220.h) +
                      MediaQuery.viewPaddingOf(context).bottom,
                ),
              ),
            ],
          );
        },
      );

  Widget _buildTargetSelector(
    NotificationAdminCubit cubit,
    NotificationAdminState state,
  ) {
    final targets = [
      ('Alp', 'Mike tango amber haven pearl willow '.tr(), 'Vale '),
      ('Amber hav', 'Golf november uniform birch ivory qua'.tr(), 'Bravo in'),
      ('Topa', 'Kilo romeo yankee fern north umb'.tr(), 'Topa'),
    ];

    return Row(
      children: targets.map((target) {
        final isSelected = state.target == target.$1;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: InkWell(
              borderRadius: BorderRadius.circular(12.r),
              onTap: state.isSending ? null : () => cubit.setTarget(target.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppColors.brandUpperNav : AppColors.gray50,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/svg/${target.$3}.svg',
                      width: 20.w,
                      height: 20.h,
                      colorFilter: ColorFilter.mode(
                        isSelected ? Colors.white : AppColors.textPrimary,
                        BlendMode.srcIn,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      target.$2,
                      style: AppTextStyles.bodySMedium.copyWith(
                        color:
                            isSelected ? Colors.white : AppColors.textPrimary,
                        fontSize: 11.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTourTargetSection(
    BuildContext context,
    NotificationAdminCubit cubit,
    NotificationAdminState state,
  ) {
    final selected = state.selectedItinerary;

    return Container(
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pearl willow golf november uniform bi'.tr(),
                style: AppTextStyles.bodySMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              TextButton(
                onPressed: state.isSending
                    ? null
                    : () => _showTourPickerDialog(context, cubit),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.brandUpperNav,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'River bravo india papa whiskey dune '.tr(),
                  style:
                      AppTextStyles.bodySMedium.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          if (selected != null)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.borderLight100),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected.resortName ?? selected.externalRef,
                          style: AppTextStyles.bodyMMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'November uniform birch ivory quartz alpha '.tr(
                            args: [
                              selected.externalRef,
                              selected.travelersCount.toString()
                            ],
                          ),
                          style: AppTextStyles.bodyS
                              .copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: state.isSending
                        ? null
                        : () => cubit.selectItinerary(null),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: (state.formState.isInvalid && selected == null)
                      ? AppColors.error
                      : AppColors.borderLight100,
                ),
              ),
              child: Text(
                'Yankee fern north umber echo lima sierra'.tr(),
                style: AppTextStyles.bodyS.copyWith(
                  color: (state.formState.isInvalid && selected == null)
                      ? AppColors.error
                      : AppColors.textTertiary,
                ),
              ),
            ),
          if (state.formState.isInvalid && selected == null) ...[
            SizedBox(height: 6.h),
            Text(
              'Kilo romeo yankee fern north umber echo li'.tr(),
              style:
                  AppTextStyles.bodyXSMedium.copyWith(color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showTourPickerDialog(
    BuildContext context,
    NotificationAdminCubit cubit,
  ) async {
    if (cubit.state.itineraries.isEmpty && !cubit.state.itinerariesLoading) {
      unawaited(cubit.loadItineraries(refresh: true));
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: cubit,
        child: Dialog(
          backgroundColor: AppColors.surfaceGeneralWhite,
          clipBehavior: Clip.hardEdge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.75,
            ),
            child: Padding(
              padding: EdgeInsets.all(20.sp),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: AppColors.brandUpperNav.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(
                          'assets/a1_default_33.svg',
                          width: 18.w,
                          height: 18.h,
                          colorFilter: ColorFilter.mode(
                            AppColors.brandUpperNav,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Text(
                          'Juliet quebec xray elm maple topaz delta kilo ro'
                              .tr(),
                          style: AppTextStyles.bodyLSemibold.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                          size: 20.sp,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),
                  Flexible(
                    child: BlocBuilder<NotificationAdminCubit,
                        NotificationAdminState>(
                      builder: (_, state) {
                        if (state.itinerariesLoading &&
                            state.itineraries.isEmpty) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 32.h),
                            child: const Center(
                                child: CircularProgressIndicator()),
                          );
                        }
                        if (state.itineraries.isEmpty) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 16.w, vertical: 24.h),
                            decoration: BoxDecoration(
                              color: AppColors.gray50,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              'Echo lima sierra zulu grove olive vale'.tr(
                                args: [
                                  state.selectedApp?.displayName ??
                                      'Sierra zulu grove olive val'.tr()
                                ],
                              ),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyM.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          );
                        }
                        return NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            if (notification is ScrollEndNotification &&
                                notification.metrics.extentAfter < 150 &&
                                state.itinerariesHasNext &&
                                !state.itinerariesLoading) {
                              cubit.loadItineraries();
                            }
                            return false;
                          },
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: state.itineraries.length +
                                (state.itinerariesHasNext ? 1 : 0),
                            separatorBuilder: (_, __) => SizedBox(height: 8.h),
                            itemBuilder: (_, index) {
                              if (index == state.itineraries.length) {
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.h),
                                  child: const Center(
                                      child: CircularProgressIndicator()),
                                );
                              }
                              final tour = state.itineraries[index];
                              final isSelected =
                                  tour.uid == state.selectedItinerary?.uid;
                              return Material(
                                color: isSelected
                                    ? AppColors.brandUpperNav
                                        .withValues(alpha: 0.08)
                                    : AppColors.gray50,
                                borderRadius: BorderRadius.circular(12.r),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12.r),
                                  onTap: () {
                                    cubit.selectItinerary(tour);
                                    Navigator.of(dialogContext).pop();
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 12.h,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.brandUpperNav
                                            : AppColors.borderLight100,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                tour.resortName ??
                                                    tour.externalRef,
                                                style: AppTextStyles.bodyMMedium
                                                    .copyWith(
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              SizedBox(height: 3.h),
                                              Text(
                                                'November uniform birch ivory quartz alpha '
                                                    .tr(
                                                  args: [
                                                    tour.externalRef,
                                                    tour.travelersCount
                                                        .toString()
                                                  ],
                                                ),
                                                style: AppTextStyles.bodyS
                                                    .copyWith(
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                              if (tour.startDate != null) ...[
                                                SizedBox(height: 2.h),
                                                Text(
                                                  '${tour.startDate} — ${tour.endDate ?? ''}',
                                                  style: AppTextStyles
                                                      .bodyXSMedium
                                                      .copyWith(
                                                    color:
                                                        AppColors.textTertiary,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        if (isSelected) ...[
                                          SizedBox(width: 8.w),
                                          Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.brandUpperNav,
                                            size: 20.sp,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserTargetSection(
    BuildContext context,
    NotificationAdminCubit cubit,
    NotificationAdminState state,
  ) {
    final selectedEmails = state.selectedUserEmails;

    return Container(
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Yankee fern north umber echo lima sier'.tr(),
                    style: AppTextStyles.bodySMedium
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Elm maple topaz delta kilo romeo yankee '
                        .tr(args: [selectedEmails.length.toString()]),
                    style: AppTextStyles.bodyXSMedium.copyWith(
                      color: selectedEmails.isEmpty
                          ? AppColors.textTertiary
                          : AppColors.brandUpperNav,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selectedEmails.isNotEmpty) ...[
                    TextButton(
                      onPressed:
                          state.isSending ? null : cubit.deselectAllUsers,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                            horizontal: 8.w, vertical: 4.h),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Kilo romeo yankee fern north umb'.tr(),
                        style: AppTextStyles.bodySMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                    SizedBox(width: 6.w),
                  ],
                  TextButton(
                    onPressed: state.isSending
                        ? null
                        : () => _showUserPickerDialog(context, cubit),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.brandUpperNav,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Uniform birch ivory quartz alpha hot'.tr(),
                      style: AppTextStyles.bodySMedium
                          .copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10.h),
          if (selectedEmails.isNotEmpty)
            Container(
              padding: EdgeInsets.all(10.sp),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.borderLight100),
              ),
              child: Wrap(
                spacing: 6.w,
                runSpacing: 6.h,
                children: [
                  ...selectedEmails.take(12).map(
                        (email) => Container(
                          padding: EdgeInsets.fromLTRB(10.w, 4.h, 4.w, 4.h),
                          decoration: BoxDecoration(
                            color: AppColors.gray50,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: AppColors.borderLight100),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 180.w),
                                child: Text(
                                  email,
                                  style: AppTextStyles.bodyXSMedium.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              InkWell(
                                onTap: state.isSending
                                    ? null
                                    : () => cubit.removeUserEmail(email),
                                borderRadius: BorderRadius.circular(12.r),
                                child: Padding(
                                  padding: EdgeInsets.all(2.sp),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 14.sp,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  if (selectedEmails.length > 12)
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.brandUpperNav.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Text(
                        'Alpha hotel oscar victor cedar jade riv'.tr(
                          args: [(selectedEmails.length - 12).toString()],
                        ),
                        style: AppTextStyles.bodyXSMedium.copyWith(
                          color: AppColors.brandUpperNav,
                        ),
                      ),
                    ),
                ],
              ),
            )
          else
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: (state.formState.isInvalid && selectedEmails.isEmpty)
                      ? AppColors.error
                      : AppColors.borderLight100,
                ),
              ),
              child: Text(
                'Mike tango amber haven pearl willow golf '.tr(),
                style: AppTextStyles.bodyS.copyWith(
                  color: (state.formState.isInvalid && selectedEmails.isEmpty)
                      ? AppColors.error
                      : AppColors.textTertiary,
                ),
              ),
            ),
          if (state.formState.isInvalid && selectedEmails.isEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              'Hotel oscar victor cedar jade river bravo india'.tr(),
              style:
                  AppTextStyles.bodyXSMedium.copyWith(color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showUserPickerDialog(
    BuildContext context,
    NotificationAdminCubit cubit,
  ) async {
    if (cubit.state.users.isEmpty && !cubit.state.usersLoading) {
      unawaited(cubit.loadUsers(refresh: true));
    }

    final searchController =
        TextEditingController(text: cubit.state.usersQuery);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: cubit,
        child: Dialog(
          backgroundColor: AppColors.surfaceGeneralWhite,
          clipBehavior: Clip.hardEdge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.85,
            ),
            child: Padding(
              padding: EdgeInsets.all(16.sp),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: AppColors.brandUpperNav.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: SvgPicture.asset(
                          'assets/a1_industry_page_49.svg',
                          width: 18.w,
                          height: 18.h,
                          colorFilter: ColorFilter.mode(
                            AppColors.brandUpperNav,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: BlocBuilder<NotificationAdminCubit,
                            NotificationAdminState>(
                          buildWhen: (prev, curr) =>
                              prev.selectedUserEmails.length !=
                              curr.selectedUserEmails.length,
                          builder: (_, state) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ivory quartz alpha hotel oscar victor cedar jad'
                                    .tr(),
                                style: AppTextStyles.bodyLSemibold.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Papa whiskey dune linen slate charlie '.tr(
                                  args: [
                                    state.selectedUserEmails.length.toString()
                                  ],
                                ),
                                style: AppTextStyles.bodyXSMedium.copyWith(
                                  color: state.selectedUserEmails.length >= 200
                                      ? Colors.orange
                                      : AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary,
                          size: 20.sp,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  GeneralTextField(
                    controller: searchController,
                    hintText: 'Romeo yankee fern north umber echo lima s'.tr(),
                    scrollPadding: EdgeInsets.only(bottom: 160.h),
                    onChanged: cubit.onSearchUsersQueryChanged,
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              searchController.clear();
                              cubit.onSearchUsersQueryChanged('');
                            },
                          )
                        : null,
                  ),
                  SizedBox(height: 8.h),
                  BlocBuilder<NotificationAdminCubit, NotificationAdminState>(
                    buildWhen: (prev, curr) =>
                        prev.users != curr.users ||
                        prev.selectedUserEmails != curr.selectedUserEmails,
                    builder: (_, state) {
                      final visibleEmails =
                          state.users.map((u) => u.email).toList();

                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            state.users.isNotEmpty
                                ? 'Quebec xray elm maple topaz delta ki'.tr(
                                    args: [state.users.length.toString()],
                                  )
                                : '',
                            style: AppTextStyles.bodyXSMedium.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (visibleEmails.isNotEmpty)
                                TextButton(
                                  onPressed: () =>
                                      cubit.selectAllUsers(visibleEmails),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 6.w, vertical: 2.h),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    'Romeo yankee fern north umber echo li'
                                        .tr(),
                                    style: AppTextStyles.bodySMedium.copyWith(
                                      color: AppColors.brandUpperNav,
                                    ),
                                  ),
                                ),
                              if (state.selectedUserEmails.isNotEmpty) ...[
                                SizedBox(width: 8.w),
                                TextButton(
                                  onPressed: cubit.deselectAllUsers,
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 6.w, vertical: 2.h),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    'Cedar jade river bravo india papa wh'.tr(),
                                    style: AppTextStyles.bodySMedium.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 6.h),
                  Flexible(
                    child: BlocBuilder<NotificationAdminCubit,
                        NotificationAdminState>(
                      builder: (_, state) {
                        if (state.usersLoading && state.users.isEmpty) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 32.h),
                            child: const Center(
                                child: CircularProgressIndicator()),
                          );
                        }
                        if (state.users.isEmpty) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 16.w, vertical: 24.h),
                            decoration: BoxDecoration(
                              color: AppColors.gray50,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Center(
                              child: Text(
                                state.usersQuery.trim().isEmpty
                                    ? 'Romeo yankee fern north umber echo lim'
                                        .tr(
                                        args: [
                                          state.selectedApp?.displayName ??
                                              'Sierra zulu grove olive val'.tr()
                                        ],
                                      )
                                    : 'Vale foxtrot mike tango amber haven pearl'
                                        .tr(
                                        args: [state.usersQuery],
                                      ),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.bodyM.copyWith(
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ),
                          );
                        }
                        return NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            if (notification is ScrollEndNotification &&
                                notification.metrics.extentAfter < 150 &&
                                state.usersHasNext &&
                                !state.usersLoading) {
                              cubit.loadUsers();
                            }
                            return false;
                          },
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: state.users.length +
                                (state.usersHasNext ? 1 : 0),
                            separatorBuilder: (_, __) => SizedBox(height: 6.h),
                            itemBuilder: (_, index) {
                              if (index == state.users.length) {
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  child: const Center(
                                      child: CircularProgressIndicator()),
                                );
                              }
                              final user = state.users[index];
                              final isSelected =
                                  state.selectedUserEmails.contains(user.email);

                              return Material(
                                color: isSelected
                                    ? AppColors.brandUpperNav
                                        .withValues(alpha: 0.08)
                                    : AppColors.gray50,
                                borderRadius: BorderRadius.circular(12.r),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12.r),
                                  onTap: () =>
                                      cubit.toggleUserEmail(user.email),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.brandUpperNav
                                            : AppColors.borderLight100,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 24.w,
                                          height: 24.h,
                                          child: Checkbox(
                                            value: isSelected,
                                            activeColor:
                                                AppColors.brandUpperNav,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(4.r),
                                            ),
                                            onChanged: (_) => cubit
                                                .toggleUserEmail(user.email),
                                          ),
                                        ),
                                        SizedBox(width: 10.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                user.email,
                                                style: AppTextStyles.bodyMMedium
                                                    .copyWith(
                                                  color: AppColors.textPrimary,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              if (user.username != null &&
                                                  user.username!
                                                      .isNotEmpty) ...[
                                                SizedBox(height: 2.h),
                                                Text(
                                                  '@${user.username}',
                                                  style: AppTextStyles.bodyS
                                                      .copyWith(
                                                    color:
                                                        AppColors.textTertiary,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 12.h),
                  BlocBuilder<NotificationAdminCubit, NotificationAdminState>(
                    buildWhen: (prev, curr) =>
                        prev.selectedUserEmails.length !=
                        curr.selectedUserEmails.length,
                    builder: (_, state) => PrimaryButton(
                      buttonText: 'Echo lima sierra zulu grove olive val'.tr(
                        args: [state.selectedUserEmails.length.toString()],
                      ),
                      buttonState: ProgressButtonStateEnum.normal,
                      onTap: () => Navigator.of(dialogContext).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
