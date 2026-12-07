import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';

class CardDetailsEditActions extends StatelessWidget {
  const CardDetailsEditActions({
    required this.card,
    required this.isSaving,
    super.key,
  });

  final CardModel card;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12.w,
      children: [
        Expanded(
          child: AppButton(
            text: context.l10n.cancel.toUpperCase(),
            background: context.customTheme.softLavender,
            textColor: context.customTheme.vividBlack,
            onPressed: isSaving
                ? null
                : () => context.read<EditCardCubit>().toggle(card),
          ),
        ),
        Expanded(
          child: AppButton(
            text: isSaving
                ? context.l10n.saving
                : context.l10n.save.toUpperCase(),
            onPressed:
                isSaving ? null : () => context.read<EditCardCubit>().save(),
          ),
        ),
      ],
    );
  }
}
