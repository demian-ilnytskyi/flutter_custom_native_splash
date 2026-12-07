import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:keyboard_actions/keyboard_actions.dart';

class TextFieldWidget extends StatefulWidget {
  const TextFieldWidget({
    required this.onChanged,
    required this.hintText,
    required this.readOnly,
    this.labelText,
    this.textAlign,
    super.key,
    this.error,
    this.keyboardType,
    this.maxLines,
    this.maxLength,
    this.contentPadding,
    this.border,
    this.controller,
    this.suffixIcon,
    this.prefixIcon,
    this.obscureText = false,
    this.fillColor,
    this.onEditingCompleted,
    this.onSubmitted,
    this.enabled = true,
    this.focusNode,
    this.enabledBorder,
    this.focusedBorder,
    this.errorMaxLines = 3,
    this.expands = false,
    this.minLines,
    this.hintStyle,
    this.suffixIconPadding,
    this.showErrorText = true,
    this.labelTextStyle,
    this.textStyle,
    this.cursor,
    this.disabledBorder,
    this.floatingLabelBehavior,
    this.description,
    this.textInputAction,
    this.focusColor,
    this.hoverColor,
    this.title,
    this.titleStyle,
    this.initValue,
    this.showCounter = true,
    this.onTap,
    this.autofocus = false,
    this.enableInteractiveSelection = true,
    this.showKeyboardActions = true,
  });
  final TextAlign? textAlign;
  final ValueChanged<String>? onChanged;
  final String? hintText;
  final String? Function(BuildContext context)? error;
  final TextInputType? keyboardType;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final EdgeInsetsGeometry? contentPadding;
  final OutlineInputBorder? border;
  final TextEditingController? controller;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final bool obscureText;
  final Color? fillColor;
  final void Function()? onEditingCompleted;
  final void Function(String)? onSubmitted;
  final bool? enabled;
  final FocusNode? focusNode;
  final OutlineInputBorder? enabledBorder;
  final OutlineInputBorder? disabledBorder;
  final InputBorder? focusedBorder;
  final int? errorMaxLines;
  final bool? readOnly;
  // final bool disposeFocusNode;
  final bool expands;
  final String? labelText;
  final TextStyle? hintStyle;
  // final String? text;
  final double? suffixIconPadding;
  final bool showErrorText;
  final TextStyle? labelTextStyle;
  final TextStyle? textStyle;
  final MouseCursor? cursor;
  final FloatingLabelBehavior? floatingLabelBehavior;
  final String? description;
  final TextInputAction? textInputAction;
  final Color? focusColor;
  final Color? hoverColor;
  final String? title;
  final TextStyle? titleStyle;
  final String Function()? initValue;
  final bool showCounter;
  final VoidCallback? onTap;
  final bool autofocus;
  final bool enableInteractiveSelection;
  final bool showKeyboardActions;

  @override
  State<TextFieldWidget> createState() => _TextFieldWidgetState();
}

class _TextFieldWidgetState extends State<TextFieldWidget> {
  late FocusNode _focusNode;
  TextEditingController? _controller;

  @override
  void initState() {
    if (widget.initValue != null && widget.controller == null) {
      _controller = TextEditingController(text: widget.initValue!());
    }
    _focusNode = FocusNode();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant TextFieldWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initValue != null && _controller != null) {
      final newValue = widget.initValue!();
      if (newValue != _controller!.text) {
        _controller!.text = newValue;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      onTap: widget.onTap,
      autofocus: widget.autofocus,
      enableInteractiveSelection: widget.enableInteractiveSelection,
      expands: widget.expands,
      focusNode: widget.focusNode ?? _focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly ?? false,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingCompleted,
      obscureText: widget.obscureText,
      autocorrect: false,
      controller: //controller ??
          widget.controller ?? _controller,
      maxLines: widget.expands ? null : widget.maxLines ?? 1,
      minLines: widget.expands ? null : widget.minLines ?? 1,
      maxLength: widget.maxLength,
      keyboardType: widget.keyboardType ?? TextInputType.text,
      textInputAction: widget.textInputAction ?? TextInputAction.done,
      textAlign: widget.textAlign ?? TextAlign.start,
      style: widget.textStyle ?? AppTextStyle.bodyRegular14,
      cursorColor: Theme.of(context).brightness == Brightness.dark
          ? context.customTheme.accentWhite
          : null,
      // context.theme.textTheme.headlineSmall,
      onChanged: widget.onChanged,
      mouseCursor: widget.cursor,
      decoration: InputDecoration(
        focusedBorder: widget.focusedBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? context.customTheme.accentOpacityColors10
                    : context.customTheme.accentOpacityColors12,
                width: 1.w,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
        filled: true,
        alignLabelWithHint: true,
        errorStyle: AppTextStyle.bodyMedium12.copyWith(
          color: context.customTheme.semanticError300,
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: context.customTheme.semanticError300,
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        hintStyle: widget.hintStyle ??
            AppTextStyle.bodyRegular14.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? context.customTheme.textText2Inverse
                  : context.customTheme.textText3Inverse,
            ),
        contentPadding: widget.contentPadding ??
            EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: 14.h,
            ),
        labelText: widget.labelText,
        border: widget.border ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? context.customTheme.accentOpacityColors10
                    : context.customTheme.fieldFill,
                width: 1.w,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
        enabledBorder: widget.enabledBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? context.customTheme.accentOpacityColors10
                    : context.customTheme.fieldFill,
                width: 1.w,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
        hoverColor:
            widget.hoverColor ?? context.customTheme.accentOpacityColors10,
        focusColor: widget.focusColor,
        focusedErrorBorder: widget.border ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: context.customTheme.semanticError300,
                width: 1.w,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
        fillColor: widget.fillColor ??
            (Theme.of(context).brightness == Brightness.dark
                ? context.customTheme.accentBG2
                : (((widget.readOnly ?? false) || !(widget.enabled ?? true))
                    ? context.customTheme.accentOpacityColors8
                    : context.customTheme.fieldFill)),
        hintText: widget.hintText,
        errorText: widget.showErrorText ? widget.error?.call(context) : null,
        suffixIcon: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.suffixIconPadding ?? KPadding.kPaddingSize4,
          ),
          child: widget.suffixIcon,
        ),
        prefixIcon: widget.prefixIcon,
        errorMaxLines: widget.errorMaxLines,
        counterText: widget.showCounter ? null : '',
        labelStyle: widget.labelTextStyle ??
            AppTextStyle.bodyRegular14.copyWith(
              color: Theme.of(context).brightness == Brightness.dark
                  ? context.customTheme.textText2Inverse
                  : context.customTheme.textText3Inverse,
            ),
        disabledBorder: widget.disabledBorder ??
            OutlineInputBorder(
              borderSide: BorderSide(
                color: Theme.of(context).brightness == Brightness.dark
                    ? context.customTheme.accentOpacityColors10
                    : context.customTheme.accentOpacityColors12,
                width: 1.w,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
        floatingLabelBehavior:
            widget.floatingLabelBehavior ?? FloatingLabelBehavior.auto,
        helperText: widget.description,
        helperStyle: AppTextStyle.bodyRegular12,
        helperMaxLines: KMinMaxSize.messageMinLines,
      ),
    );
    Widget textField = RepaintBoundary(child: field);
    if (widget.showKeyboardActions) {
      textField = RepaintBoundary(
        child: KeyboardActions(
          config: KeyboardActionsConfig(
            keyboardBarColor: context.customTheme.accentBG1,
            actions: [
              KeyboardActionsItem(
                focusNode: widget.focusNode ?? _focusNode,
                displayArrows: false,
                toolbarButtons: [
                  (node) => TextButton(
                        onPressed: () => node.unfocus(),
                        child: Text(
                          context.l10n.done,
                          style: AppTextStyle.bodyMedium14.copyWith(
                            color: context.customTheme.textText1Inverse,
                          ),
                        ),
                      ),
                ],
              ),
            ],
          ),
          autoScroll: false,
          child: field,
        ),
      );
    }
    if (widget.title == null) {
      return textField;
    } else {
      return Column(
        spacing: 8.h,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title!,
            style: widget.titleStyle ??
                AppTextStyle.bodyMedium14.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? context.customTheme.accentWhite
                      : null,
                ),
          ),
          textField,
        ],
      );
    }
  }
}
