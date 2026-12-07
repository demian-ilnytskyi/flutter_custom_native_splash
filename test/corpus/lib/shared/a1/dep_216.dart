import 'package:flutter/material.dart';
import 'dep_9.dart';

class SubPageHeading extends StatelessWidget {
  const SubPageHeading({
    super.key,
    required this.title,
    this.description,
  });

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            if (description != null) ...[
              const SizedBox(height: 8.0),
              Text(
                description!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey09,
                    ),
              ),
            ],
          ],
        ),
      );
}
