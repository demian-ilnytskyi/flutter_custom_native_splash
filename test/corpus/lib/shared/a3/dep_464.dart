import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    return ExpansionTile(
      tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
      title: Text(
        question,
        style: AppTextStyle.text16,
        textAlign: TextAlign.center,
      ),
      shape: const Border(),
      collapsedShape: const Border(),
      childrenPadding: EdgeInsets.only(top: 8.h, left: 16.w, right: 16.w),
      expandedAlignment: Alignment.topLeft,
      children: [
        Text(answer, style: AppTextStyle.text14),
      ],
    );
  }
}
