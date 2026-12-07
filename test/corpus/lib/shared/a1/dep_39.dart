import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class GeneralTextField extends StatelessWidget {
  const GeneralTextField({
    super.key,
    required this.onChanged,
    this.validator,
    this.autovalidateMode,
    this.enabled = true,
    this.hintText,
    this.errorText,
    this.initialValue,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.controller,
    this.backgroundColor,
    this.prefixIcon,
    this.focusNode,
    this.contentPadding,
    this.autofocus = false,
    this.borderRadius,
    this.showError = true,
    this.readOnly = false,
    this.scrollPadding = const EdgeInsets.all(20.0),
  });

  final void Function(String) onChanged;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final AutovalidateMode? autovalidateMode;
  final bool enabled;
  final String? hintText;
  final String? initialValue;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final Color? backgroundColor;
  final Widget? prefixIcon;
  final bool autofocus;
  final EdgeInsets? contentPadding;
  final double? borderRadius;
  final String? errorText;
  final bool showError;
  final bool readOnly;
  final EdgeInsets scrollPadding;

  @override
  Widget build(BuildContext context) => TextFormField(
        scrollPadding: scrollPadding,
        autofocus: autofocus,
        autovalidateMode: autovalidateMode,
        onChanged: readOnly ? null : onChanged,
        autocorrect: false,
        style: AppTextStyles.bodyMMedium.copyWith(
          color: AppColors.textPrimary,
        ),
        enabled: enabled,
        obscureText: obscureText,
        validator: validator,
        controller: controller,
        initialValue: initialValue,
        keyboardType: keyboardType,
        contextMenuBuilder: readOnly
            ? (context, editableTextState) => const SizedBox.shrink()
            : null,
        focusNode: focusNode,
        readOnly: readOnly,
        decoration: AppInputDecoration().inputDecoration(
          context,
          hintText: hintText,
          errorText: showError ? errorText : null,
          suffixIcon: suffixIcon,
          prefixIcon: prefixIcon,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
        ),
      );
}
