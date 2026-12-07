import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class DataLoadExampleItem extends StatelessWidget {
  const DataLoadExampleItem({
    required this.question,
    required this.answer,
    super.key,
  });
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      title: AppText(
        question,
        style: th.titleSmall?.copyWith(fontSize: 16),
        textColor: blueColor,
      ),
      shape: const Border(),
      collapsedShape: const Border(),
      childrenPadding: const EdgeInsets.only(top: 8, left: 16, right: 16),
      expandedAlignment: Alignment.topLeft,
      children: [
        AppText(
          answer,
          style: th.titleLarge?.copyWith(fontSize: 14),
          textColor: appColorBlack,
        ),
      ],
    );
  }
}
