import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'empty_stub.dart';

/// Title row with optional [leading], editable title, and close — same layout as
/// calendar event detail header.
class SidePanelTitleHeader extends StatelessWidget {
  const SidePanelTitleHeader({
    required this.titleController,
    required this.onTitleChanged,
    required this.onClose,
    required this.hintText,
    this.isOwner = true,
    this.leading,
    this.titleStyle,
    super.key,
  });

  final TextEditingController titleController;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onClose;
  final String hintText;
  final bool isOwner;

  /// e.g. completion checkbox for tasks.
  final Widget? leading;

  /// Optional override for the title text style (also used for hint style).
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final effectiveTitleStyle = titleStyle ??
        Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: mainText,
              fontSize: 18,
            );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(
            child: isOwner
                ? TextField(
                    controller: titleController,
                    onChanged: onTitleChanged,
                    maxLength: 50,
                    style: effectiveTitleStyle,
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: effectiveTitleStyle?.copyWith(
                        color: mainText2,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                      counterText: '',
                    ),
                  )
                : Text(titleController.text, style: effectiveTitleStyle),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Symbols.close, size: 24),
            style: IconButton.styleFrom(foregroundColor: mainText2),
          ),
        ],
      ),
    );
  }
}
