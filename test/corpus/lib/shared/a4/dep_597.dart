import 'empty_stub.dart';
import 'package:flutter/material.dart';

class EmptyListWidget extends StatelessWidget {
  const EmptyListWidget({this.message, this.textColor, super.key});
  final String? message;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              message ?? context.l10n.emptyList,
              textAlign: TextAlign.center,
              style: AppTextStyle.bodyMedium14.copyWith(
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
