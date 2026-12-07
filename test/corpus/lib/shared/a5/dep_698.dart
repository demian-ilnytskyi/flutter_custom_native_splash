import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'empty_stub.dart';

class CreateEventHeader extends StatelessWidget {
  const CreateEventHeader({
    required this.initialTitle,
    required this.hintText,
    required this.onTitleChanged,
    required this.onClose,
    this.readOnly = false,
    super.key,
  });

  final String initialTitle;
  final String hintText;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onClose;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;
    final titleStyle = th.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      color: mainText,
      fontSize: 18,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              initialValue: initialTitle,
              onChanged: onTitleChanged,
              readOnly: readOnly,
              maxLength: 50,
              style: titleStyle,
              decoration: InputDecoration(
                hintText: hintText,
                counterText: '',
                hintStyle: titleStyle?.copyWith(color: mainText),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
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
