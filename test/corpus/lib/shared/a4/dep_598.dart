import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FormBottomPaddingWidget extends StatefulWidget {
  const FormBottomPaddingWidget({super.key});

  @override
  State<FormBottomPaddingWidget> createState() =>
      _FormBottomPaddingWidgetState();
}

class _FormBottomPaddingWidgetState extends State<FormBottomPaddingWidget>
    with WidgetsBindingObserver {
  bool _isKeyboardOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateKeyboardState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    _updateKeyboardState();
  }

  void _updateKeyboardState() {
    final bottomInsetPx = WidgetsBinding
        .instance.platformDispatcher.views.first.viewInsets.bottom;

    final isOpen = bottomInsetPx > 0;

    if (isOpen == _isKeyboardOpen) return; // ⛔ no rebuild

    setState(() {
      _isKeyboardOpen = isOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _isKeyboardOpen ? 48.h : 0,
    );
  }
}
