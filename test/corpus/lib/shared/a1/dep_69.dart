import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({
    this.preselectPremiumPlusLongest = false,
    this.isGated = true,
    super.key,
  });

  final bool preselectPremiumPlusLongest;
  final bool isGated;

  static MaterialPageRoute<void> route({bool isGated = true}) =>
      MaterialPageRoute(
        builder: (_) => SubscriptionScreen(isGated: isGated),
      );

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !isGated,
        child: BackgroundImage(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: SubscriptionBlocProvider(
                preselectPremiumPlusLongest: preselectPremiumPlusLongest,
                child: SubscriptionBody(isGated: isGated),
              ),
            ),
          ),
        ),
      );
}
