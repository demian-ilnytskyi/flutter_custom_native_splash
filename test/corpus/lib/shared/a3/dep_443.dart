import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_442.dart';
import 'dep_444.dart';
import 'dep_445.dart';
import 'dep_446.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';

class CardDetailsBody extends StatelessWidget {
  const CardDetailsBody({
    required this.cardId,
    this.initialCardColor,
    super.key,
  });

  final int cardId;
  final Color? initialCardColor;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final footerBottom = bottomInset + 12.h;

    return MultiBlocListener(
      listeners: [
        BlocListener<CardDetailsBloc, CardDetailsState>(
          listenWhen: (prev, current) =>
              current.muteStatus.isError &&
              prev.muteStatus != current.muteStatus,
          listener: (context, state) => context.dialog.showSnackBarTextDialog(
            state.muteFailure?.value(context),
          ),
        ),
        BlocListener<CardDetailsBloc, CardDetailsState>(
          listenWhen: (prev, current) =>
              prev.deleteStatus != current.deleteStatus,
          listener: (context, state) {
            if (state.deleteStatus.isLoaded) {
              context.pop(true);
            } else if (state.deleteStatus.isError) {
              context.dialog.showSnackBarTextDialog(
                state.deleteFailure?.value(context),
              );
            }
          },
        ),
        BlocListener<CardDetailsBloc, CardDetailsState>(
          listenWhen: (prev, current) =>
              current.clearStatus.isError &&
              prev.clearStatus != current.clearStatus,
          listener: (context, state) => context.dialog.showSnackBarTextDialog(
            state.clearFailure?.value(context),
          ),
        ),
        BlocListener<EditCardCubit, EditCardState>(
          listenWhen: (prev, current) =>
              prev.savedCard != current.savedCard && current.savedCard != null,
          listener: (context, editState) => context
              .read<CardDetailsBloc>()
              .add(CardDetailsEvent.cardUpdated(editState.savedCard!)),
        ),
        BlocListener<EditCardCubit, EditCardState>(
          listenWhen: (prev, current) =>
              prev.failure != current.failure && current.failure != null,
          listener: (context, state) => context.dialog.showSnackBarTextDialog(
            state.failure?.value(context),
          ),
        ),
      ],
      child: BlocBuilder<CardDetailsBloc, CardDetailsState>(
        builder: (context, state) {
          if (state.status.isError) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomAppBar(path: null, onBack: () => context.pop()),
                SizedBox(height: 8.h),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: TryAgainWidget(
                      failure: state.failure,
                      onPressed: () => context
                          .read<CardDetailsBloc>()
                          .add(const CardDetailsEvent.retried()),
                    ),
                  ),
                ),
              ],
            );
          }

          final isLoading = state.status.isLoading;

          return BlocBuilder<EditCardCubit, EditCardState>(
            builder: (context, editState) {
              final isEditing = editState.isEditing;
              final isSaving = editState.formState == EditCardStatus.saving;
              final card = (isEditing ? editState.card : null) ??
                  state.card ??
                  editState.savedCard ??
                  (isLoading
                      ? CardModel.mock(id: cardId)
                      : CardModel(id: cardId));

              final bucketColor = card.bucketColorValue ??
                  initialCardColor ??
                  context.customTheme.cleanWhite;
              final bucketIconUrl = card.bucketIconUrlValue;
              final textColor = bucketColor.getOnColor(
                isDark: card.bucketColor?.isDark ??
                    ((initialCardColor?.computeLuminance() ?? 1.0) <= 0.179),
                defaultColor: context.customTheme.vividBlack,
              );
              final isCleared = card.aiStatus == CardBucketStatus.clear;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomAppBar(
                    path: null,
                    onBack: () => isEditing
                        ? context.read<EditCardCubit>().toggle(card)
                        : context.pop(),
                    action: CardDetailsOptionsButton(
                      card: card,
                      isLoading: isLoading,
                      isEditing: isEditing,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  if (isEditing)
                    Padding(
                      padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 8.h),
                      child: CardDetailsEditActions(
                        card: card,
                        isSaving: isSaving,
                      ),
                    ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: CardDetailsCardSliver(
                        cardId: cardId,
                        card: card,
                        detailsState: state,
                        editState: editState,
                        bucketColor: bucketColor,
                        bucketIconUrl: bucketIconUrl,
                        textColor: textColor,
                        isCleared: isCleared,
                        footerBottom: footerBottom,
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
