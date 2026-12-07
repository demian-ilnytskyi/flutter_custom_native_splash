import 'dart:io';

import 'package:flutter/material.dart';
import 'dep_9.dart';

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({
    super.key,
    required this.onPressed,
  });

  final void Function() onPressed;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(40.0),
        child: Material(
          color: AppColors.grey06,
          child: InkWell(
            onTap: onPressed,
            child: Container(
              height: 40.0,
              width: 40.0,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Platform.isIOS ? Icons.arrow_back_ios_new : Icons.arrow_back,
                color: AppColors.black,
                size: 24.0,
              ),
            ),
          ),
        ),
      );
}
