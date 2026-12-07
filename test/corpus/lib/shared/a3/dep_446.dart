import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';

class CardDetailsOptionsButton extends StatelessWidget {
  const CardDetailsOptionsButton({
    required this.card,
    required this.isLoading,
    required this.isEditing,
    super.key,
  });

  final CardModel card;
  final bool isLoading;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return SizedBox(width: 48.w);
    return IconButton(
      icon: Icon(Icons.more_vert, size: 20.sp),
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          context.customTheme.fieldFill,
        ),
        padding: WidgetStatePropertyAll(EdgeInsets.all(12.r)),
        shape: const WidgetStatePropertyAll(CircleBorder()),
      ),
      color: context.customTheme.textText1Inverse,
      onPressed: isEditing
          ? null
          : () => context.dialog.agreeDialog(
                title: context.l10n.editCardTitle,
                description: context.l10n.editCardDescription,
                confirmButtonText: context.l10n.edit,
                cancelButtonText: context.l10n.cancel,
                onConfirm: () => context.read<EditCardCubit>().toggle(card),
              ),
    );
  }
}
