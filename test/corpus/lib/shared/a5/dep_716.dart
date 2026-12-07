import 'package:flutter/material.dart';
import 'empty_stub.dart';

/// Preview "create event" chip shown inside a single month cell
/// when the create-event panel is open.
class CreateEventPreviewChip extends StatelessWidget {
  const CreateEventPreviewChip({this.accentColor, this.label, super.key});

  final Color? accentColor;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? amber;
    final previewBackground = calendarPreviewBackground(accent);
    final previewText = calendarPreviewText(accent);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: SizedBox(
        height: 21,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: previewBackground,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    label ?? context.l10n.eventCreateTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.left,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: previewText,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
