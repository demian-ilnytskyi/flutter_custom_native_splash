import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class PasswordTextField extends StatefulWidget {
  const PasswordTextField({
    super.key,
    required this.onChanged,
    required this.hintText,
    this.errorText,
    this.showError = false,
    this.readOnly = false,
  });
  final void Function(String value) onChanged;
  final String hintText;
  final String? errorText;
  final bool showError;
  final bool readOnly;

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  late bool hide;
  @override
  void initState() {
    hide = true;
    super.initState();
  }

  @override
  Widget build(BuildContext context) => GeneralTextField(
        onChanged: widget.onChanged,
        hintText: widget.hintText,
        obscureText: hide,
        errorText: widget.errorText,
        showError: widget.showError,
        readOnly: widget.readOnly,
        suffixIcon: IconButton(
          icon: Icon(
            hide
                ? Icons.remove_red_eye_outlined
                : Icons.visibility_off_outlined,
            color: AppColors.graphicNeutral,
          ),
          style: ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.all(12.sp)),
          ),
          onPressed: () {
            setState(() {
              hide = !hide;
            });
          },
        ),
      );
}
