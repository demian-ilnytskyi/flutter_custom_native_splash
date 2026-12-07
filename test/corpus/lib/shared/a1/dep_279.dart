import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dep_112.dart';

class FeedbackTextField extends StatefulWidget {
  const FeedbackTextField({
    super.key,
    required this.onChanged,
    this.validator,
    this.autovalidateMode,
    this.enabled = true,
    this.hintText,
    this.errorText,
    this.initialValue,
    this.keyboardType,
  });

  final void Function(String) onChanged;
  final String? Function(String?)? validator;
  final AutovalidateMode? autovalidateMode;
  final bool enabled;
  final String? hintText;
  final String? errorText;
  final String? initialValue;
  final TextInputType? keyboardType;

  @override
  State<FeedbackTextField> createState() => _FeedbackTextFieldState();
}

class _FeedbackTextFieldState extends State<FeedbackTextField> {
  @override
  Widget build(BuildContext context) => TextFormField(
        autovalidateMode: widget.autovalidateMode,
        onChanged: widget.onChanged,
        autocorrect: true,
        enabled: widget.enabled,
        validator: widget.validator,
        initialValue: widget.initialValue,
        keyboardType: widget.keyboardType,
        inputFormatters: [
          LengthLimitingTextInputFormatter(500),
        ],
        maxLength: 500,
        maxLengthEnforcement: MaxLengthEnforcement.enforced,
        maxLines: null,
        decoration: AppInputDecoration().inputDecoration(
          context,
          hintText: widget.hintText,
          errorText: widget.errorText,
        ),
      );
}
