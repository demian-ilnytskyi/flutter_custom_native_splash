import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_symbols_icons/symbols.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.onChanged,
    required this.hintText,
    super.key,
    this.title,
    this.error,
    this.showErrorText = true,
    this.readOnly = false,
  });
  final ValueChanged<String>? onChanged;
  final String? title;
  final String? Function(BuildContext context)? error;
  final String? hintText;
  final bool showErrorText;
  final bool readOnly;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  late bool obscureText;
  @override
  void initState() {
    obscureText = true;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return TextFieldWidget(
      fillColor: context.customTheme.accentOpacityColors4,
      onChanged: widget.onChanged,
      hintText: widget.hintText,
      error: widget.error,
      showErrorText: widget.showErrorText,
      title: widget.title,
      readOnly: widget.readOnly,
      keyboardType: TextInputType.visiblePassword,
      obscureText: obscureText,
      prefixIcon: Icon(
        Symbols.lock,
        size: 20.sp,
        fontWeight: FontWeight.bold,
      ),
      suffixIcon: IconButton(
        onPressed: () => setState(() {
          obscureText = !obscureText;
        }),
        style: ButtonStyle(
          padding: WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              vertical: 14.h,
              horizontal: 16.w,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.horizontal(
                right: Radius.circular(16.r),
                left: Radius.zero,
              ),
            ),
          ),
        ),
        icon: obscureText
            ? SvgImageWidget(
                KIconPath.eyeOff,
                color: context.customTheme.textText1Inverse,
                fit: BoxFit.none,
                size: 20.sp,
              )
            : Icon(
                Symbols.visibility,
                size: 20.sp,
                fontWeight: FontWeight.bold,
              ),
      ),
    );
  }
}
