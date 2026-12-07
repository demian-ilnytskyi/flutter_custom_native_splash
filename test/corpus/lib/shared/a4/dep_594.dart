import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CardActionButtons extends StatelessWidget {
  const CardActionButtons.front({
    required this.onSeeAnswer,
    this.isRow = true,
    this.height,
    this.padding,
    super.key,
  })  : isFront = true,
        onCorrect = null,
        onKeepLearning = null;

  const CardActionButtons.back({
    required this.onCorrect,
    required this.onKeepLearning,
    this.isRow = true,
    this.height,
    this.padding,
    super.key,
  })  : isFront = false,
        onSeeAnswer = null;

  final bool isFront;
  final bool isRow;
  final VoidCallback? onSeeAnswer;
  final VoidCallback? onCorrect;
  final VoidCallback? onKeepLearning;
  final double? height;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    if (isFront) {
      return SizedBox(
        height: height ?? 48.h,
        child: AppButton(
          text: context.l10n.seeAnswer,
          onPressed: onSeeAnswer,
          background: context.customTheme.primary500,
          padding: padding,
        ),
      );
    }

    final correctButton = SizedBox(
      height: height,
      child: AppButton(
        text: context.l10n.correct,
        textColor: context.customTheme.correctText,
        onPressed: onCorrect,
        background: context.customTheme.correctBg,
        expand: !isRow,
        padding: padding,
      ),
    );

    final keepLearningButton = SizedBox(
      height: height,
      child: AppButton(
        text: context.l10n.keepLearning,
        textColor: context.customTheme.learningText,
        onPressed: onKeepLearning,
        background: context.customTheme.learningBg,
        expand: !isRow,
        padding: padding,
      ),
    );

    if (isRow) {
      return Row(
        spacing: 12.w,
        children: [
          Expanded(child: correctButton),
          Expanded(child: keepLearningButton),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12.h,
      children: [
        correctButton,
        keepLearningButton,
      ],
    );
  }
}
