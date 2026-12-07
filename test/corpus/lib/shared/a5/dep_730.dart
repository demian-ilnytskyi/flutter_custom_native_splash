import 'package:flutter/material.dart';
import 'dep_638.dart';
import 'dep_689.dart';

class TryAgainWidget extends StatelessWidget {
  const TryAgainWidget({
    required this.failure,
    required this.onPressed,
    required this.title,
    super.key,
  });
  final SomeFailure? failure;
  final void Function() onPressed;
  final String title;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: th.bodyLarge?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            FailureTextWidget(
              failure: failure,
              textAlign: TextAlign.center,
              textStyle: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontSize: 12, color: appColorred),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              icon: const Icon(Icons.refresh, size: 18, color: Colors.white),
              label: Text(
                context.l10n.tryAgain,
                style: th.bodyLarge?.copyWith(color: Colors.white),
              ),
              onPressed: onPressed,
              style: ButtonStyle(
                backgroundColor: const WidgetStatePropertyAll(appbuttongreen),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
