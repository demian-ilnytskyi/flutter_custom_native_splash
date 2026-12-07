import 'dart:math';

import 'package:flutter/material.dart';
import 'empty_stub.dart';

class PercentageBar extends StatelessWidget {
  const PercentageBar({
    required this.percentage,
    super.key,
    this.fillColor = const Color(0xFF0AA0A0),
    this.backgroundColor = const Color(0xFFE0E0E0),
    this.textColor = appColorBlack, // Default text color
    this.textStyle,
  });
  final num percentage; // Accepts both int and double
  final Color fillColor;
  final Color backgroundColor;
  final Color textColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final percent = percentage.toDouble().clamp(0.0, 100.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${percent.round()}%',
          style:
              textStyle ??
              TextStyles.font12w600.copyWith(color: textColor, height: 1.2),
          textAlign: TextAlign.center,
        ),
        SizedBox(
          height: 2.h,
          width: 26.w,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percent / 100.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ScoreCircle extends StatelessWidget {
  const ScoreCircle({
    required this.score,
    super.key,
    this.size = 100.0,
    this.progressColor = Colors.cyan,
    this.backgroundColor = Colors.grey,
    this.strokeWidth = 6.0,
    this.textShadow,
    this.textColor,
    this.showText = true,
  });
  final double score;
  final double size;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;
  final List<Shadow>? textShadow;
  final Color? textColor;
  final bool showText;

  @override
  Widget build(BuildContext context) {
    final clamped = score.clamp(0.0, 100.0);
    final textShadowValue =
        textShadow ??
        [
          Shadow(
            blurRadius: 4,
            offset: const Offset(2, 2),
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ];

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ScorePainter(
              fraction: clamped / 100.0,
              progressColor: progressColor,
              backgroundColor: backgroundColor,
              strokeWidth: strokeWidth,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(
                      text: clamped.toStringAsFixed(0),
                      style: TextStyles.font23w600.copyWith(
                        color: textColor ?? appColorWhite,
                        height: 1,
                        shadows: textShadowValue,
                      ),
                      children: [
                        TextSpan(
                          text: '%',
                          style: TextStyles.font12w600.copyWith(
                            color: textColor ?? appColorWhite,
                            height: 1,
                            shadows: textShadowValue,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (showText)
                    Text(
                      context.l10n.match,
                      style: TextStyles.font12w600.copyWith(
                        color: appColorWhite,
                        height: 1,
                        shadows: textShadowValue,
                      ),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScorePainter extends CustomPainter {
  _ScorePainter({
    required this.fraction,
    required this.progressColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });
  final double fraction;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final glowPaint = Paint()
      ..color = progressColor
          .withValues(alpha: 0.4) // softer color
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          strokeWidth +
          6 // wider for glow effect
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        6,
      ); // blur for glow

    final darkShadowPaint = Paint()
      ..color = const Color(0x99002125)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);

    final fgPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // draw background circle
    canvas.drawCircle(center, radius, bgPaint);

    const startAngle = -pi / 2;
    final sweepAngle = -2 * pi * fraction; // anti-clockwise

    // draw dark shadow for progress arc
    canvas
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        darkShadowPaint,
      )
      // draw glow first (behind)
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        glowPaint,
      )
      // draw actual progress arc on top
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        fgPaint,
      );
  }

  @override
  bool shouldRepaint(covariant _ScorePainter old) {
    return old.fraction != fraction ||
        old.progressColor != progressColor ||
        old.backgroundColor != backgroundColor ||
        old.strokeWidth != strokeWidth;
  }
}

class ScoreCircle2 extends StatelessWidget {
  const ScoreCircle2({
    required this.score,
    super.key,
    this.size = 32.0, // 2 * radius (16) + strokeWidth (3)
    this.progressColor = Colors.cyan,
    this.backgroundColor = Colors.grey,
    this.strokeWidth = 3.0,
  });
  final double score;
  final double size;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final clamped = score.clamp(0.0, 100.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _ScorePainter2(
              fraction: clamped / 100.0,
              progressColor: progressColor,
              backgroundColor: backgroundColor,
              strokeWidth: strokeWidth,
            ),
          ),
          Center(
            child: Text(
              '${clamped.toStringAsFixed(0)}%',
              style: TextStyles.font10w700Height1.copyWith(
                color: appColorBlack,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScorePainter2 extends CustomPainter {
  _ScorePainter2({
    required this.fraction,
    required this.progressColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });
  final double fraction;
  final Color progressColor;
  final Color backgroundColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final fgPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Background circle
    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    const startAngle = -pi / 2;
    final sweepAngle = -2 * pi * fraction;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
