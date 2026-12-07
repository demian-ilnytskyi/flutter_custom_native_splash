import 'package:flutter/material.dart';

/// Remove focus from the current focus node based on the provided [BuildContext].
void removeFocus(BuildContext context) {
  final FocusScopeNode currentFocus = FocusScope.of(context);
  if (!currentFocus.hasPrimaryFocus) {
    currentFocus.unfocus();
  }
}
