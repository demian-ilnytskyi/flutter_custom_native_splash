import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Generic filter-dialog tile with checkbox, color picker, inline name edit,
/// optional delete button, and an edit/confirm icon button.
///
/// Handles its own [TextEditingController] and color state internally when
/// [isEditing] is true. Callers supply callbacks for confirm/delete/toggle.
class CategoryFilterTile extends StatefulWidget {
  const CategoryFilterTile({
    required this.name,
    required this.color,
    required this.isChecked,
    required this.isEditing,
    required this.canDelete,
    required this.onToggle,
    required this.onEditToggle,
    required this.onConfirmEdit,
    this.isToggleDisabled = false,
    this.onDelete,
    this.isPending = false,
    this.trailingError,
    super.key,
  });

  final String name;
  final Color color;
  final bool isChecked;
  final bool isEditing;
  final bool canDelete;
  final VoidCallback? onToggle;
  final bool isToggleDisabled;
  final VoidCallback? onEditToggle;

  /// Called with (name, color) when the user taps the confirm checkmark.
  final void Function(String name, Color color) onConfirmEdit;
  final VoidCallback? onDelete;
  final bool isPending;

  /// Optional widget shown instead of action buttons (e.g. error + retry row).
  final Widget? trailingError;

  @override
  State<CategoryFilterTile> createState() => _CategoryFilterTileState();
}

class _CategoryFilterTileState extends State<CategoryFilterTile> {
  late TextEditingController _nameController;
  late Color _selectedColor;
  bool _colorEditedLocally = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _selectedColor = widget.color;
  }

  @override
  void didUpdateWidget(CategoryFilterTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isEditing && oldWidget.isEditing) {
      _nameController.text = widget.name;
      _selectedColor = widget.color;
      _colorEditedLocally = false;
    } else if (widget.isEditing && !_colorEditedLocally) {
      _selectedColor = widget.color;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _confirm() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    widget.onConfirmEdit(name, _selectedColor);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.appThemeExt;
    final isEditing = widget.isEditing;
    final isPending = widget.isPending;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: isPending || isEditing || widget.isToggleDisabled
            ? null
            : widget.onToggle,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: t.mainWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderLight),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IgnorePointer(
                ignoring: isEditing || widget.isToggleDisabled,
                child: Opacity(
                  opacity: widget.isToggleDisabled ? 0.4 : 1.0,
                  child: SubscriptionStyleCheckbox(
                    value: widget.isChecked,
                    onChanged: isPending || isEditing || widget.isToggleDisabled
                        ? (_) {}
                        : (_) => widget.onToggle?.call(),
                  ),
                ),
              ),
              8.spaceW,
              CategoryColorSelectionButton(
                color: _selectedColor,
                enabled: isEditing,
                onColorSelected: (c) => setState(() {
                  _selectedColor = c;
                  _colorEditedLocally = true;
                }),
              ),
              12.spaceW,
              Expanded(
                child: isEditing
                    ? AnimatedBuilder(
                        animation: _nameController,
                        builder: (context, _) => TextField(
                          controller: _nameController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: t.mainLight,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: t.borderLight),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: t.borderLight),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: t.inputBorder),
                            ),
                          ),
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: t.mainText,
                                    fontWeight: FontWeight.w400,
                                  ),
                        ),
                      )
                    : Text(
                        widget.name,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: t.mainText,
                              fontWeight: FontWeight.w400,
                            ),
                      ),
              ),
              if (isPending) ...[
                8.spaceW,
                _PendingIndicator(t: t),
              ] else if (widget.trailingError != null) ...[
                8.spaceW,
                widget.trailingError!,
              ] else ...[
                if (isEditing && widget.canDelete) ...[
                  8.spaceW,
                  _IconActionButton(
                    t: t,
                    onTap: widget.onDelete,
                    child: SvgPicture.asset(
                      'assets/a5_calendar_view_95.svg',
                      width: 18,
                      height: 18,
                      colorFilter: const ColorFilter.mode(
                        Colors.red,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ],
                8.spaceW,
                AnimatedBuilder(
                  animation: _nameController,
                  builder: (context, _) {
                    final canConfirm = _nameController.text.trim().isNotEmpty;
                    final canTap = !isEditing || canConfirm;
                    return _IconActionButton(
                      t: t,
                      color: isEditing
                          ? (canConfirm ? t.mainText2 : t.mainLight)
                          : t.mainLight,
                      onTap: canTap
                          ? () {
                              if (isEditing) {
                                _confirm();
                              } else {
                                widget.onEditToggle?.call();
                              }
                            }
                          : null,
                      child: isEditing
                          ? Icon(
                              Icons.check,
                              size: 18,
                              color: canConfirm ? t.mainWhite : t.mainText2,
                            )
                          : SvgPicture.asset(
                              'assets/a5_calendar_view_94.svg',
                              width: 18,
                              height: 18,
                              colorFilter: ColorFilter.mode(
                                t.mainText2,
                                BlendMode.srcIn,
                              ),
                            ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _IconActionButton extends StatelessWidget {
  const _IconActionButton({
    required this.t,
    required this.child,
    this.onTap,
    this.color,
  });

  final AppThemeExtension t;
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color ?? t.mainLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: t.borderLight),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _PendingIndicator extends StatelessWidget {
  const _PendingIndicator({required this.t});
  final AppThemeExtension t;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: t.mainLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.borderLight),
      ),
      alignment: Alignment.center,
      child: SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: t.mainText2),
      ),
    );
  }
}
