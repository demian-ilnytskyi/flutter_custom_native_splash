import 'package:flutter/material.dart';
import '../../shared/a3/dep_441.dart';
import '../../shared/a3/dep_443.dart';
import '../../shared/a3/dep_434.dart';

class CardDetailsScreen extends StatelessWidget {
  const CardDetailsScreen({
    required this.cardId,
    this.initialCardColor,
    super.key,
  });

  final int cardId;
  final Color? initialCardColor;

  @override
  Widget build(BuildContext context) {
    return CardDetailsBlocProvider(
      cardId: cardId,
      child: AppScaffold(
        showSearch: false,
        bottomSafeArea: false,
        extendBody: false,
        resizeToAvoidBottomInset: true,
        body: CardDetailsBody(
          cardId: cardId,
          initialCardColor: initialCardColor,
        ),
      ),
    );
  }
}
