import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class TextFieldWidget extends StatelessWidget {
  const TextFieldWidget({
    required this.hintText,
    this.groupId,
    this.readOnly = false,
    this.controller,
    super.key,
    this.obscureText = false,
    this.suffixIcon,
    this.fontSize = 14,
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
    this.borderWidth = 0.5,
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
    this.fontFamily = 'Pearl ',
    this.prefixIconConstraints,
    this.textColor,
    this.suffixIconConstraints,
    this.errorMainAxisAlignment = MainAxisAlignment.start,
    this.onTapOutside,
    this.contextMenuBuilder,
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
  final String fontFamily;
  final BoxConstraints? prefixIconConstraints;
  final BoxConstraints? suffixIconConstraints;
  final Color? textColor;
  final MainAxisAlignment errorMainAxisAlignment;
  final void Function(PointerDownEvent)? onTapOutside;
  final Widget Function(BuildContext, EditableTextState)? contextMenuBuilder;
  final String? groupId;

  @override
  Widget build(BuildContext context) {
    final errorText = showErrorText ?? true ? error?.call(context) : null;
    final hintTextStyle = TextStyles.font14w500.copyWith(
      color: hintColor,
      height: 1,
      fontSize: fontSize.sp,
      letterSpacing: -0.3.w,
      fontFamily: fontFamily,
    );
    return RepaintBoundary(
      child: TextField(
        onTap: onTap,
        style: TextStyles.font12w500.copyWith(
          fontSize: fontSize.sp,
          height: 1,
          color: textColor ?? appColorBlack,
          letterSpacing: -0.3.w,
          fontFamily: fontFamily,
        ),
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        enabled: enabled,
        readOnly: readOnly,
        onTapOutside: onTapOutside,
        contextMenuBuilder:
            contextMenuBuilder ??
            (context, editableTextState) {
              if (SystemContextMenu.isSupportedByField(editableTextState)) {
                return SystemContextMenu.editableText(
                  editableTextState: editableTextState,
                );
              }
              return AdaptiveTextSelectionToolbar.editableText(
                editableTextState: editableTextState,
              );
            },
        groupId: groupId ?? EditableText,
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
        decoration:
            decoration ??
            InputDecoration(
              alignLabelWithHint: true,
              visualDensity: VisualDensity.adaptivePlatformDensity,
              floatingLabelAlignment: _getFloatingAlignment,
              hintText: hideHint ? hintText : null,
              prefixIcon: prefixIcon,
              prefixIconConstraints: prefixIconConstraints,
              suffixIcon: suffixIcon,
              error: errorText == null
                  ? null
                  : Transform.translate(
                      offset: const Offset(-16, 0),
                      child: Padding(
                        padding: EdgeInsets.only(top: 2.h),
                        child: Row(
                          spacing: 2.w,
                          mainAxisAlignment: errorMainAxisAlignment,
                          children: [
                            SvgImageWidget(
                              'assets/a2_chats_view_81.svg',
                              size: 24.sp,
                              color: null,
                            ),
                            Flexible(
                              child: Text(
                                errorText,
                                style: TextStyles.font12w400.copyWith(
                                  color: Colors.red,
                                  letterSpacing: -0.1.w,
                                  fontSize: 12,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              labelText: hideHint ? null : hintText,
              floatingLabelStyle: hintTextStyle,
              labelStyle: hintTextStyle,
              hintStyle: hintTextStyle,
              focusedErrorBorder:
                  focusErrorBorder ??
                  OutlineInputBorder(
                    borderSide: BorderSide(color: red, width: borderWidth.w),
                    borderRadius: BorderRadius.circular(radius.r),
                  ),
              fillColor: fillColor ?? Colors.transparent,
              filled: true,
              disabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: borderColor ?? newbordercolor,
                  width: borderWidth.w,
                ),
                borderRadius: BorderRadius.circular(radius.r),
              ),
              suffixIconConstraints: suffixIconConstraints,
              border:
                  border ??
                  OutlineInputBorder(
                    borderSide: BorderSide(
                      color: borderColor ?? newbordercolor,
                      width: borderWidth.w,
                    ),
                    borderRadius: BorderRadius.circular(radius.r),
                  ),
              enabledBorder:
                  border ??
                  OutlineInputBorder(
                    borderSide: BorderSide(
                      color: borderColor ?? newbordercolor,
                      width: borderWidth.w,
                    ),
                    borderRadius: BorderRadius.circular(radius.r),
                  ),
              focusedBorder:
                  focusBorder ??
                  OutlineInputBorder(
                    borderSide: BorderSide(
                      color: focusBorderColor ?? textcrousal,
                      width: borderWidth.w,
                    ),
                    borderRadius: BorderRadius.circular(radius.r),
                  ),
              errorMaxLines: 3,
              isDense: true,
              contentPadding:
                  contentPadding ??
                  EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
              errorBorder:
                  errorBorder ??
                  OutlineInputBorder(
                    borderSide: BorderSide(color: appColorred, width: 1.w),
                    borderRadius: BorderRadius.circular(radius.r),
                  ),
              errorStyle: TextStyles.font12w500.copyWith(
                color: appColorred,
                letterSpacing: -0.3.w,
                fontFamily: fontFamily,
              ),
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
