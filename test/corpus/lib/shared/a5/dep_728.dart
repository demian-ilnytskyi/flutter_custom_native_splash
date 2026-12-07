import 'package:flutter/material.dart';
import 'dep_638.dart';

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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
    return ColoredBox(
      color: backgroundColor ?? mainLight,
      child: useSafeArea
          ? SafeArea(
              bottom: bottomSafeArea && bottomNavigationBar == null,
              child: scaffold,
            )
          : scaffold,
    );
  }
}
