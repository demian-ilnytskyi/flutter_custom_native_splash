import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EventsBodyEmptyPlaceholder extends StatelessWidget {
  const EventsBodyEmptyPlaceholder({
    required this.title,
    required this.subtitleParts,
    super.key,
  });

  final String title;
  final List<SubtitlePart> subtitleParts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/a2_chat_messages_screen_75.svg',
            height: 80.h,
            width: 80.w,
            colorFilter: const ColorFilter.mode(appColorBlack, BlendMode.srcIn),
          ),
          SizedBox(height: 30.h),
          AppText(
            title,
            style: TextStyles.font20w600Height125Spacing03W.copyWith(
              color: appColorBlack,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Text.rich(
            TextSpan(
              children: subtitleParts.map((part) {
                return TextSpan(
                  text: part.text,
                  style: TextStyles.font16w400Height125Spacing03W.copyWith(
                    color: part.textColor,
                    fontWeight: part.fontWeight,
                  ),
                );
              }).toList(),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class SubtitlePart {
  const SubtitlePart({
    required this.text,
    this.textColor = appColorBlack,
    this.fontWeight = FontWeight.w400,
  });

  final String text;
  final Color textColor;
  final FontWeight fontWeight;
}
