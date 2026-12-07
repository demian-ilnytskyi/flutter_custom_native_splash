import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppManualFlowTextField extends StatefulWidget {
  const AppManualFlowTextField({
    required this.title,
    required this.hintText,
    required this.initialValue,
    required this.onChanged,
    required this.isInitiallyValid,
    this.minLines,
    this.maxLines,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.showCounter = false,
    this.contentPadding,
    this.error,
    this.showErrorText = false,
    this.isLoading = false,
    super.key,
  });

  final String title;
  final String hintText;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool isInitiallyValid;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final bool showCounter;
  final EdgeInsetsGeometry? contentPadding;
  final String? Function(BuildContext)? error;
  final bool showErrorText;
  final bool isLoading;

  @override
  State<AppManualFlowTextField> createState() => _AppManualFlowTextFieldState();
}

class _AppManualFlowTextFieldState extends State<AppManualFlowTextField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant AppManualFlowTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue &&
        widget.initialValue != _controller.text) {
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = context.customTheme;

    return TextFieldWidget(
      controller: _controller,
      title: widget.title,
      hintText: widget.hintText,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      showCounter: widget.showCounter,
      onChanged: widget.onChanged,
      readOnly: false,
      contentPadding: widget.contentPadding ??
          EdgeInsets.symmetric(
            vertical: 15.h,
            horizontal: 16.w,
          ),
      keyboardType: widget.keyboardType,
      suffixIcon: widget.suffixIcon,
      prefixIcon: widget.isLoading
          ? Padding(
              padding: EdgeInsets.all(12.w),
              child: SizedBox(
                width: 20.w,
                height: 20.h,
                child: CircularProgressIndicator.adaptive(
                  strokeWidth: 2,
                  valueColor: isDark
                      ? AlwaysStoppedAnimation<Color>(theme.accentWhite)
                      : null,
                ),
              ),
            )
          : widget.prefixIcon,
      error: widget.error,
      showErrorText: widget.showErrorText,
    );
  }
}
