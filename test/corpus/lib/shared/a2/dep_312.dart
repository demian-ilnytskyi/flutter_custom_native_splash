import 'package:flutter/material.dart';
import 'dep_280.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.appBar,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.useSafeArea = true,
    this.bottomSafeArea = true,
    this.floatingActionButton,
    this.resizeToAvoidBottomInset = true,
  });
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;
  final bool useSafeArea;
  final Widget? floatingActionButton;
  final bool bottomSafeArea;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      bottomNavigationBar: bottomNavigationBar,
      body: body,
      appBar: appBar,
      backgroundColor: Colors.transparent,
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
    return ColoredBox(
      color: backgroundColor ?? appColorBackground,
      child: useSafeArea
          ? SafeArea(
              bottom: bottomSafeArea && bottomNavigationBar == null,
              top: appBar == null,
              child: scaffold,
            )
          : scaffold,
    );
  }
}
