import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class CreateEventBottomButtons extends StatelessWidget {
  const CreateEventBottomButtons({
    required this.onCancel,
    required this.onCreate,
    this.isLoading = false,
    this.failure,
    super.key,
  });

  final VoidCallback onCancel;
  final VoidCallback? onCreate;
  final bool isLoading;
  final SomeFailure? failure;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 16,
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: isLoading ? null : onCancel,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: mainLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    context.l10n.eventCancel,
                    style: textStyle?.copyWith(color: mainText),
                  ),
                ),
              ),
            ),
            12.spaceW,
            Expanded(
              child: GestureDetector(
                onTap: (isLoading || onCreate == null) ? null : onCreate,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: (isLoading || onCreate == null)
                          ? [
                              mainText2.withValues(alpha: 0.35),
                              mainText.withValues(alpha: 0.35),
                            ]
                          : const [mainText2, mainText],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: mainWhite,
                          ),
                        )
                      : Text(
                          context.l10n.eventSave,
                          style: textStyle?.copyWith(color: mainWhite),
                        ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
