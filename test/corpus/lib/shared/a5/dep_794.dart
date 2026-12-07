import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'empty_stub.dart';

class TextFieldWidget extends StatelessWidget {
  const TextFieldWidget({
    required this.hintText,
    this.readOnly = false,
    this.controller,
    super.key,
    this.obscureText = false,
    this.suffixIcon,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w400,
    this.textAlign = TextAlign.start,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.fillColor,
    this.maxLines = 1,
    this.maxLength,
    this.radius = 8,
    this.inputFormatters,
    this.onChanged,
    this.showErrorText,
    this.error,
    this.autocorrect = false,
    this.autoFocus = false,
    this.enabled = true,
    this.expands = false,
    this.constraints,
    this.borderColor,
    this.contentPadding,
    this.borderWidth = 1,
    this.decoration,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.focusBorderColor,
    this.border,
    this.focusBorder,
    this.errorBorder,
    this.focusErrorBorder,
    this.hideHint = false,
    this.minLines,
    this.onTap,
    this.hintColor,
    this.textColor,
    this.hideErrorBorder = false,
    this.onSubmitted,
    this.textInputAction,
    this.textStyle,
    this.cursorColor,
    this.suffixIconConstraints,
    this.prefixIconConstraints,
    this.groupId,
  });

  final TextEditingController? controller;
  final String hintText;
  final bool obscureText;
  final Color? fillColor;
  final TextAlign textAlign;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final void Function(String value)? onChanged;
  final VoidCallback? onTap;
  final TextInputType keyboardType;
  final bool readOnly;
  final double fontSize;
  final FontWeight fontWeight;
  final int? maxLines;
  final int? maxLength;
  final double radius;
  final List<TextInputFormatter>? inputFormatters;
  final bool? showErrorText;
  final String? Function(BuildContext context)? error;
  final bool autocorrect;
  final bool autoFocus;
  final bool enabled;
  final bool expands;
  final BoxConstraints? constraints;
  final Color? borderColor;
  final Color? focusBorderColor;
  final EdgeInsets? contentPadding;
  final double borderWidth;
  final InputDecoration? decoration;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final InputBorder? border;
  final InputBorder? focusBorder;
  final InputBorder? errorBorder;
  final InputBorder? focusErrorBorder;
  final bool hideHint;
  final int? minLines;
  final Color? hintColor;
  final Color? textColor;
  final bool hideErrorBorder;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final TextStyle? textStyle;
  final Color? cursorColor;
  final BoxConstraints? suffixIconConstraints;
  final BoxConstraints? prefixIconConstraints;
  final String? groupId;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    final resolvedHintColor =
        hintColor ?? backgroundlight.withValues(alpha: 0.8);
    final resolvedTextColor = textColor ?? appColorBlack;

    final errorText = showErrorText ?? true ? error?.call(context) : null;
    return RepaintBoundary(
      child: TextField(
        onTap: onTap,
        style:
            textStyle ??
            th.titleLarge?.copyWith(
              fontSize: fontSize,
              height: 1.2,
              color: resolvedTextColor,
            ),
        cursorColor: cursorColor,
        maxLines: maxLines,
        minLines: minLines,
        groupId: groupId ?? EditableText,
        maxLength: maxLength,
        enabled: enabled,
        readOnly: readOnly,
        keyboardType: keyboardType,
        obscureText: obscureText,
        controller: controller,
        textAlign: textAlign,
        textAlignVertical: (maxLines ?? 0) <= 1
            ? TextAlignVertical.center
            : TextAlignVertical.top,
        onChanged: onChanged,
        autocorrect: autocorrect,
        autofocus: autoFocus,
        textCapitalization: textCapitalization,
        inputFormatters: inputFormatters,
        focusNode: focusNode,
        expands: expands,
        autofillHints: autofillHints,
        onSubmitted: onSubmitted,
        textInputAction: textInputAction,
        decoration:
            decoration ??
            InputDecoration(
              alignLabelWithHint: true,
              floatingLabelAlignment: _getFloatingAlignment,
              hintText: hideHint ? hintText : null,
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              labelText: hideHint ? null : hintText,
              floatingLabelStyle: th.titleLarge?.copyWith(
                color: resolvedHintColor,
                height: 1.2,
                fontSize: fontSize,
              ),
              labelStyle: th.titleLarge?.copyWith(
                color: resolvedHintColor,
                height: 1.2,
                fontSize: fontSize,
              ),
              hintStyle: th.titleLarge?.copyWith(
                color: resolvedHintColor,
                height: 1.2,
                fontSize: fontSize,
                fontWeight: fontWeight,
              ),
              focusedErrorBorder:
                  focusErrorBorder ??
                  OutlineInputBorder(
                    borderSide: BorderSide(
                      color: hideErrorBorder
                          ? (borderColor ?? newbordercolor)
                          : (borderColor ?? red),
                      width: borderWidth,
                    ),
                    borderRadius: BorderRadius.circular(radius),
                  ),
              fillColor: fillColor ?? Colors.transparent,
              filled: true,
              disabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: borderColor ?? newbordercolor,
                  width: borderWidth,
                ),
                borderRadius: BorderRadius.circular(radius),
              ),
              border:
                  border ??
                  OutlineInputBorder(
                    borderSide: BorderSide(
                      color: borderColor ?? newbordercolor,
                      width: borderWidth,
                    ),
                    borderRadius: BorderRadius.circular(radius),
                  ),
              enabledBorder:
                  border ??
                  OutlineInputBorder(
                    borderSide: BorderSide(
                      color: borderColor ?? newbordercolor,
                      width: borderWidth,
                    ),
                    borderRadius: BorderRadius.circular(radius),
                  ),
              focusedBorder:
                  focusBorder ??
                  OutlineInputBorder(
                    borderSide: BorderSide(
                      color: focusBorderColor ?? textcrousal,
                      width: borderWidth,
                    ),
                    borderRadius: BorderRadius.circular(radius),
                  ),
              errorMaxLines: 3,
              errorText: errorText,
              isDense: true,
              contentPadding:
                  contentPadding ??
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              errorBorder:
                  errorBorder ??
                  OutlineInputBorder(
                    borderSide: BorderSide(
                      color: hideErrorBorder
                          ? (borderColor ?? newbordercolor)
                          : appColorred,
                      width: borderWidth,
                    ),
                    borderRadius: BorderRadius.circular(radius),
                  ),
              errorStyle: const TextStyle(
                color: appColorred,
                fontSize: 12,
                height: 1.2,
                fontWeight: FontWeight.w500,
              ),
              prefixIconConstraints: prefixIconConstraints,
              suffixIconConstraints: suffixIconConstraints,
              constraints: constraints,
            ),
      ),
    );
  }

  FloatingLabelAlignment get _getFloatingAlignment {
    switch (textAlign) {
      case TextAlign.center:
        return FloatingLabelAlignment.center;
      case TextAlign.right:
      case TextAlign.end:
        return FloatingLabelAlignment.center;
      case TextAlign.left:
      case TextAlign.start:
      case TextAlign.justify:
        return FloatingLabelAlignment.start;
    }
  }
}
