import 'dart:async';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class DeckDetailHeader extends StatelessWidget {
  const DeckDetailHeader({
    required this.isOwner,
    this.course,
    super.key,
  });

  final CourseModelDetails? course;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    final backgroundColor = course?.color ?? theme.secondary500;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(KSize.kRadius24.r),
            bottomRight: Radius.circular(KSize.kRadius24.r),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              DeckDetailTopBar(
                onBack: () {
                  final state = context.read<DeckDetailBloc>().state;
                  context.pop(state.course?.isFollowing);
                },
                onMore: isOwner ? () => _showActionSheet(context) : null,
              ),
              SizedBox(height: 16.h),
              DeckDetailTitle(
                title: course?.title ?? '',
              ),
              SizedBox(height: 12.h),
              DeckDetailStatsRow(
                studentsCount: course?.studentsCount ?? 0,
                cardsCount: course?.cardsCount ?? 0,
                onShare: () => _handleShare(context),
              ),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  void _handleShare(BuildContext context) {
    if (course == null) return;
    context.read<UrlCubit>().share('${Config.deepLinkUrl}decks/${course!.id}');
  }

  void _showActionSheet(BuildContext context) {
    showModalBottomSheet<DeckActionType>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder: (context) => DeckActionSheet(
        isOwner: isOwner,
        status: course?.status ?? CourseStatus.active,
      ),
    ).then((value) {
      if (!context.mounted) return;
      if (value == DeckActionType.edit && course != null) {
        context.pushNamed(
          KRoute.editDeck.name,
          pathParameters: {UrlParameters.deckId: course?.id.toString() ?? ''},
        );
      } else if (value == DeckActionType.delete && course != null) {
        unawaited(
          context.dialog.agreeDialog(
            confirmButtonText: context.l10n.delete,
            cancelButtonText: context.l10n.cancel,
            title: context.l10n.deleteTheDeck,
            description: context.l10n.deleteDeckConfirmation,
            onConfirm: () async {
              unawaited(
                showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const LoadingOverlay(),
                ),
              );
              context
                  .read<DeckDetailBloc>()
                  .add(const DeckDetailEvent.delete());
            },
          ),
        );
      }
    });
  }
}
