import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeckNotFoundWidget extends StatelessWidget {
  const DeckNotFoundWidget({
    required this.deckId,
    required this.color,
    super.key,
  });

  final int? deckId;
  final int? color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgImageWidget(
              KIconPath.error,
              size: 64.sp,
              color: context.customTheme.semanticError300,
            ),
            SizedBox(height: 16.h),
            Text(
              context.l10n.deckNotFound,
              textAlign: TextAlign.center,
              style: AppTextStyle.bodyBold20.copyWith(
                color: context.customTheme.textText1Inverse,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              context.l10n.deckNotFoundDesc,
              textAlign: TextAlign.center,
              style: AppTextStyle.bodyRegular14.copyWith(
                color: context.customTheme.textText2Inverse,
              ),
            ),
            SizedBox(height: 32.h),
            AppButton(
              text: context.l10n.tryAgain,
              onPressed: () {
                context.read<DeckDetailBloc>().add(
                      DeckDetailEvent.started(
                        deckId: deckId,
                        color: color,
                      ),
                    );
              },
              textStyle: AppTextStyle.bodySemi16,
              background: context.customTheme.primary500,
              textColor: context.customTheme.accentWhite,
            ),
          ],
        ),
      ),
    );
  }
}
