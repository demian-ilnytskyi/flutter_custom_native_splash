import 'package:flutter/material.dart';
import 'empty_stub.dart';

class BottomSheetPanelGrabber extends StatelessWidget {
  const BottomSheetPanelGrabber({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
        alignment: Alignment.center,
        child: Container(
          width: 56.0,
          height: 4.0,
          decoration: BoxDecoration(
            color: AppColors.grey08,
            borderRadius: BorderRadius.circular(2.0),
          ),
        ),
      );
}
