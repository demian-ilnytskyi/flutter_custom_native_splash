import 'dart:ui';

import 'package:flutter/material.dart';
import '../../shared/a1/dep_9.dart';

class OutOfResortMapScreen extends StatelessWidget {
  const OutOfResortMapScreen({
    super.key,
    required this.inProgress,
  });

  final bool inProgress;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.grey07,
        child: BackdropFilter(
          filter: ImageFilter.blur(),
          child: Center(
            child: inProgress
                ? const CircularProgressIndicator()
                : Container(
                    margin: EdgeInsets.all(
                        MediaQuery.of(context).size.width * 0.15),
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(24.0),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Linen slate charli',
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          'Quebec xray elm maple topaz delta kilo romeo yankee fern north umber echo lima sierra zulu grove ',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppColors.grey09,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      );
}
