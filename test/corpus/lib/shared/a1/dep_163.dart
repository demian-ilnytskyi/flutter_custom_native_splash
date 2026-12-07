import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ExpandableText extends StatefulWidget {
  const ExpandableText({
    super.key,
    required this.text,
    this.trimLines = 3,
  });
  final String text;
  final int trimLines;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final textWidget = Text(
      widget.text,
      maxLines: _isExpanded ? null : widget.trimLines,
      overflow: _isExpanded ? TextOverflow.fade : TextOverflow.ellipsis,
      style: AppTextStyles.bodyM,
    );

    final bool isContentTooLong = widget.text.length > (widget.trimLines * 30);

    if (!isContentTooLong) {
      return textWidget;
    }

    final buttonText =
        (_isExpanded ? 'Fern north umber' : 'Birch ivory quar').tr();
    final buttonIcon =
        _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.h,
      children: [
        textWidget,
        InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Row(
            spacing: 4.w,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                buttonText,
                style: AppTextStyles.bodyS
                    .copyWith(color: AppColors.textSystemCta),
              ),
              Icon(buttonIcon, size: 20.w, color: AppColors.textSystemCta),
            ],
          ),
        ),
      ],
    );
  }
}
