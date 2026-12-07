import 'dart:async';
import '../../shared/a4/dep_617.dart';
import '../../shared/a4/dep_621.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

class EditDeckScreen extends StatelessWidget {
  const EditDeckScreen({
    required this.deckId,
    super.key,
  });

  final int deckId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.I<EditDeckBloc>()..add(EditDeckEvent.started(deckId)),
      child: BlocConsumer<EditDeckBloc, EditDeckState>(
        listener: (context, state) {
          if (state.status == EditDeckStatus.success) {
            context.goNamed(
              KRoute.profile.name,
              extra: DateTime.now().millisecondsSinceEpoch,
            );
          } else if (state.status == EditDeckStatus.failure) {
            context.pop();
          }
        },
        builder: (context, state) {
          final isStep2 = state.step == 2;
          return AppScaffold(
            appBar: CustomAppBar(
              pathName: KRoute.profile.name,
              title: context.l10n.editDeck,
              onBack: () async {
                final bloc = context.read<EditDeckBloc>();
                if (isStep2) {
                  bloc.add(const EditDeckEvent.previousStep());
                  return;
                }

                if (state.hasUnsavedChanges) {
                  var proceed = false;
                  await context.dialog.agreeDialog(
                    confirmButtonText: context.l10n.proceed,
                    cancelButtonText: context.l10n.cancel,
                    title: context.l10n.manualTabUnsavedTitle,
                    description: context.l10n.manualTabUnsavedSubtitle,
                    onConfirm: () => proceed = true,
                    onCancel: () => proceed = false,
                  );
                  if (proceed && context.mounted) {
                    context.pop();
                  }
                } else {
                  context.pop();
                }
              },
              action: AppCircleButton(
                backgroundColor: context.customTheme.accentOpacityColors10,
                onPressed: () {
                  context.dialog.agreeDialog(
                    confirmButtonText: context.l10n.delete,
                    title: context.l10n.deleteTheDeck,
                    description: context.l10n.deleteDeckConfirmation,
                    cancelButtonText: context.l10n.cancel,
                    onConfirm: () {
                      unawaited(
                        showDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => const LoadingOverlay(),
                        ),
                      );
                      context
                          .read<EditDeckBloc>()
                          .add(const EditDeckEvent.delete());
                    },
                  );
                },
                child: Icon(
                  Symbols.delete,
                  size: 24.w,
                ),
              ),
            ),
            body: EditDeckBody(state: state, deckId: deckId),
          );
        },
      ),
    );
  }
}
