import 'dart:math' as math;
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class AppFlippableCard extends StatefulWidget {
  const AppFlippableCard({
    required this.card,
    required this.frontBuilder,
    required this.backBuilder,
    this.cardSize = ReadingCardSize.compact,
    this.onCorrect,
    this.onKeepLearning,
    this.onTap,
    this.isRowActions = true,
    this.actionsInsideCard = true,
    this.endActionPane,
    this.slidableController,
    super.key,
  });

  final CardModel card;
  final Widget Function(BuildContext, CardModel) frontBuilder;
  final Widget Function(BuildContext, CardModel) backBuilder;
  final ReadingCardSize cardSize;
  final VoidCallback? onCorrect;
  final VoidCallback? onKeepLearning;
  final VoidCallback? onTap;
  final bool isRowActions;
  final bool actionsInsideCard;

  // For Slidable support (Home screen)
  final ActionPane? endActionPane;
  final SlidableController? slidableController;

  @override
  State<AppFlippableCard> createState() => _AppFlippableCardState();
}

class _AppFlippableCardState extends State<AppFlippableCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  late final Animation<double> _flipAnimation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(_flipController);
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleCard() {
    if (_isFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() {
      _isFront = !_isFront;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isTwoSided = !widget.card.isOneSide;

    final frontActions = CardActionButtons.front(
      onSeeAnswer: _toggleCard,
      isRow: widget.isRowActions,
      height: widget.actionsInsideCard ? 40.h : null,
      padding: widget.actionsInsideCard ? EdgeInsets.zero : null,
    );

    final backActions = CardActionButtons.back(
      onCorrect: () {
        widget.onCorrect?.call();
        _toggleCard();
      },
      onKeepLearning: () {
        widget.onKeepLearning?.call();
        _toggleCard();
      },
      isRow: widget.isRowActions,
      height: widget.actionsInsideCard ? 40.h : null,
      padding: widget.actionsInsideCard ? EdgeInsets.zero : null,
    );

    Widget buildInnerContent() {
      if (!isTwoSided) {
        return widget.frontBuilder(context, widget.card);
      }

      return AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final angle = _flipAnimation.value * math.pi;
          final isUnder = angle > math.pi / 2;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            alignment: Alignment.center,
            child: isUnder
                ? Transform(
                    transform: Matrix4.identity()..rotateY(math.pi),
                    alignment: Alignment.center,
                    child: widget.backBuilder(context, widget.card),
                  )
                : widget.frontBuilder(context, widget.card),
          );
        },
      );
    }

    Widget cardContent;
    if (widget.actionsInsideCard) {
      cardContent = LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth;
          final buttonAreaHeight = 80.h; // 20.h vertical padding + 40.h button
          final isFull = widget.cardSize == ReadingCardSize.full;

          return AppCard(
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? context.customTheme.cardBackground
                : context.customTheme.fieldFill,
            onTap: widget.onTap,
            isCorrect: widget.card.isCorrect ?? false,
            padding: EdgeInsets.zero,
            child: AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: isTwoSided
                  ? ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: side,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: side - buttonAreaHeight,
                            ),
                            child: Padding(
                              padding: EdgeInsets.only(
                                top: (_isFront
                                        ? !widget.card.isFrontImage
                                        : !widget.card.isBackImage)
                                    ? KPadding.kPaddingSize36.h
                                    : 0,
                              ),
                              child: Center(
                                child: buildInnerContent(),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: KPadding.kPaddingSize20.h,
                            ),
                            child: Center(
                              child: SizedBox(
                                width: _isFront ? 160.w : 310.w,
                                height: 40.h,
                                child: _isFront ? frontActions : backActions,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: widget.card.isFrontImage
                            ? 0
                            : (isFull ? 0 : KPadding.kPaddingSize36.h),
                      ),
                      child: SizedBox(
                        height: isFull ? side : null,
                        child: Center(
                          child: buildInnerContent(),
                        ),
                      ),
                    ),
            ),
          );
        },
      );

      if (widget.endActionPane != null) {
        cardContent = Slidable(
          key: Key(widget.card.id.toString()),
          controller: widget.slidableController,
          endActionPane: widget.endActionPane,
          child: cardContent,
        );
      }
      return cardContent;
    }

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: KPadding.kPaddingSize20.w,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: () {
                        final isFull = widget.cardSize == ReadingCardSize.full;
                        final squareSide = isFull
                            ? math.min(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              )
                            : constraints.maxWidth;
                        return BoxConstraints(
                          maxWidth: squareSide,
                          maxHeight:
                              isFull ? squareSide : constraints.maxHeight,
                        );
                      }(),
                      child: buildInnerContent(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (isTwoSided)
          Padding(
            padding: EdgeInsets.only(
              bottom: KPadding.kPaddingSize34.h,
              left: KPadding.kPaddingSize20.w,
              right: KPadding.kPaddingSize20.w,
            ),
            child: _isFront ? frontActions : backActions,
          ),
      ],
    );
  }
}
