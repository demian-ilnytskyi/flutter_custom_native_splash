import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchWithClearButton extends StatefulWidget {
  const SearchWithClearButton({
    required this.controller,
    required this.onChanged,
    required this.hintText,
    super.key,
    this.readOnly = false,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.enableInteractiveSelection = true,
    this.showClearButton = true,
    this.onClear,
    this.showKeyboardActions = true,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final String hintText;
  final bool readOnly;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool enableInteractiveSelection;
  final bool showClearButton;
  final bool showKeyboardActions;

  @override
  State<SearchWithClearButton> createState() => _SearchWithClearButtonState();
}

class _SearchWithClearButtonState extends State<SearchWithClearButton> {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFieldWidget(
            controller: widget.controller,
            prefixIcon: Padding(
              padding: EdgeInsets.all(16.sp),
              child: SvgImageWidget(
                KIconPath.searchIcon,
                size: 1,
                color: Theme.of(context).iconTheme.color,
              ),
            ),
            hintText: widget.hintText,
            onChanged: widget.onChanged,
            readOnly: widget.readOnly,
            onTap: widget.onTap,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            enableInteractiveSelection: widget.enableInteractiveSelection,
            showKeyboardActions: widget.showKeyboardActions,
          ),
        ),
        if (widget.showClearButton)
          AnimatedBuilder(
            animation: widget.controller,
            builder: (context, child) {
              final hasText = widget.controller.text.isNotEmpty;
              if (!hasText) {
                return const SizedBox.shrink();
              }
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: 12.w),
                  CloseActionButton(
                    onTap: () {
                      widget.controller.clear();
                      widget.onChanged('');
                      widget.onClear?.call();
                    },
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}
