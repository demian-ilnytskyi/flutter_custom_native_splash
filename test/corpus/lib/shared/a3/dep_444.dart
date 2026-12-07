import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CardDetailsCardSliver extends StatelessWidget {
  const CardDetailsCardSliver({
    required this.cardId,
    required this.card,
    required this.detailsState,
    required this.editState,
    required this.bucketColor,
    required this.bucketIconUrl,
    required this.textColor,
    required this.isCleared,
    required this.footerBottom,
    super.key,
  });

  final int cardId;
  final CardModel card;
  final CardDetailsState detailsState;
  final EditCardState editState;
  final Color bucketColor;
  final String bucketIconUrl;
  final Color textColor;
  final bool isCleared;
  final double footerBottom;

  @override
  Widget build(BuildContext context) {
    final isEditing = editState.isEditing;
    final isLoading = detailsState.status.isLoading;

    final readOnlyFooter = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 16.w,
      children: [
        Skeleton.replace(
          child: AppButton(
            text: '',
            expand: false,
            iconSpacing: 0,
            padding: EdgeInsets.all(8.r),
            background: Colors.transparent,
            enable: card.imageUrl != null &&
                card.imageUrl!.isNotEmpty &&
                !FilePickerType.fromExtension(
                  extension: card.imageUrl?.fileExtension ?? '',
                ).isAudio,
            onPressed: () async {
              final bloc = context.read<CardDetailsBloc>();
              final deleted = await FileViewerDialog.show(
                context,
                cardId: cardId,
                imageUrl: card.imageUrl!,
                fileType: FilePickerType.fromExtension(
                  extension: card.imageUrl?.fileExtension ?? '',
                ),
                fileName: (card.title?.isNotEmpty ?? false)
                    ? card.title!
                    : card.organizationName,
              );
              if (deleted ?? false) {
                bloc.add(const CardDetailsEvent.fileDeleted());
              }
            },
            icon: SvgImageWidget(
              KIconPath.folder,
              size: 40.r,
              color: textColor,
            ),
          ),
        ),
        Skeleton.replace(
          child: CardDetailsDeleteButton(
            state: detailsState,
            textColor: textColor,
          ),
        ),
        Skeleton.replace(
          child: CardDetailsBellButton(
            state: detailsState,
            textColor: textColor,
            isCardCleared: isCleared,
          ),
        ),
        Skeleton.replace(
          child: CardDetailsClearButton(
            state: detailsState,
            textColor: textColor,
            isCleared: isCleared,
          ),
        ),
      ],
    );

    final displayCard = isEditing ? (editState.card ?? card) : card;

    final cardWidget = CardWidget(
      card: displayCard,
      backgroundColor: bucketColor,
      headerIconUrl: bucketIconUrl.isNotEmpty ? bucketIconUrl : null,
      contentPadding: EdgeInsets.zero,
      verticalPadding: 12.h,
      titleMaxLines: isEditing ? 2 : 3,
      isEditing: isEditing,
      showErrors: editState.formState.isInvalid,
      cardTitle: editState.cardTitle,
      cardOrganization: editState.cardOrganization,
      cardAmount: editState.cardAmount,
      cardDate: editState.cardDate,
      cardPolicy: editState.cardPolicy,
      cardAppointment: editState.cardAppointment,
      cardPhone: editState.cardPhone,
      cardEmail: editState.cardEmail,
      cardMinimumDue: editState.cardMinimumDue,
      cardInterestRate: editState.cardInterestRate,
      cardRenewalDate: editState.cardRenewalDate,
      onTitleChanged: (v) => context.read<EditCardCubit>().titleChanged(v),
      onOrganizationChanged: (v) =>
          context.read<EditCardCubit>().organizationChanged(v),
      onAmountChanged: (v) => context.read<EditCardCubit>().amountChanged(v),
      onDateChanged: (v) => context.read<EditCardCubit>().dueDateChanged(v),
      onPolicyChanged: (v) => context.read<EditCardCubit>().policyChanged(v),
      onAppointmentChanged: (v) =>
          context.read<EditCardCubit>().appointmentChanged(v),
      onPhoneChanged: (v) => context.read<EditCardCubit>().phoneChanged(v),
      onEmailChanged: (v) => context.read<EditCardCubit>().emailChanged(v),
      onMinimumDueChanged: (v) =>
          context.read<EditCardCubit>().minimumDueChanged(v),
      onInterestRateChanged: (v) =>
          context.read<EditCardCubit>().interestRateChanged(v),
      onRenewalDateChanged: (v) =>
          context.read<EditCardCubit>().renewalDateChanged(v),
      additionalFields: editState.additionalFields,
      onAddAdditionalField: () =>
          context.read<EditCardCubit>().addAdditionalField(),
      onRemoveAdditionalField: (i) =>
          context.read<EditCardCubit>().removeAdditionalField(i),
      onAdditionalFieldTitleChanged: (i, v) =>
          context.read<EditCardCubit>().additionalFieldTitleChanged(i, v),
      onAdditionalFieldInfoChanged: (i, v) =>
          context.read<EditCardCubit>().additionalFieldInfoChanged(i, v),
      footerWidget: isEditing
          ? null
          : Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: footerBottom,
                  top: 16.h,
                ),
                child: readOnlyFooter,
              ),
            ),
    );

    return isEditing
        ? SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: cardWidget,
          )
        : SkeletonizerWidget(
            isLoading: isLoading,
            child: cardWidget,
          );
  }
}
