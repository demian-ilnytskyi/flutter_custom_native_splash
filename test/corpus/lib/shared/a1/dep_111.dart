import 'package:flutter/material.dart';
import 'dep_112.dart';

class SmsCodeTextField extends StatefulWidget {
  const SmsCodeTextField({
    super.key,
    required this.onChanged,
    this.validator,
    this.autovalidateMode,
    this.enabled,
    this.hintText,
    this.errorText,
  });

  final void Function(String) onChanged;
  final String? Function(String?)? validator;
  final AutovalidateMode? autovalidateMode;
  final bool? enabled;
  final String? hintText;
  final String? errorText;

  @override
  State<SmsCodeTextField> createState() => _SmsCodeTextFieldState();
}

class _SmsCodeTextFieldState extends State<SmsCodeTextField> {
  @override
  Widget build(BuildContext context) => TextFormField(
        autofocus: false,
        autovalidateMode: widget.autovalidateMode,
        onChanged: widget.onChanged,
        autocorrect: false,
        enabled: widget.enabled,
        validator: widget.validator,
        keyboardType: TextInputType.number,
        decoration: AppInputDecoration().inputDecoration(
          context,
          hintText: widget.hintText,
          errorText: widget.errorText,
        ),
      );
}
