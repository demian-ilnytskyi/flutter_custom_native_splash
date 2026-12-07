import 'package:basic_dropdown_button/basic_dropwon_button_widget.dart';
import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Color dot button with a dropdown color picker. When [enabled] is false,
/// renders a static colored dot (no interaction).
class CategoryColorSelectionButton extends StatelessWidget {
  const CategoryColorSelectionButton({
    required this.color,
    required this.onColorSelected,
    this.enabled = true,
    super.key,
  });

  final Color color;
  final ValueChanged<Color> onColorSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.appThemeExt;
    if (!enabled) {
      return Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return BasicDropDownButton(
      position: DropDownButtonPosition.topLeft,
      menuVerticalSpacing: 8,
      menuBackgroundColor: Colors.transparent,
      menuClipBehavior: Clip.none,
      buttonStyle: null,
      buttonText: null,
      menuItems: null,
      buttonIcon: null,
      customButton:
          ({required groupId, required showHideMenuEvent, required showMenu}) {
            return GestureDetector(
              onTap: showHideMenuEvent,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  6.spaceW,
                  Icon(Icons.keyboard_arrow_down, size: 18, color: t.mainText2),
                ],
              ),
            );
          },
      menuList: ({required buttonWidth, required hideMenu}) {
        return Transform.translate(
          offset: const Offset(-8, 0),
          child: ColorSelectionPopup(
            selectedColor: color,
            onColorSelected: (newColor) {
              onColorSelected(newColor);
              hideMenu();
            },
            rootContext: context,
            onPaletteModalRequested: () {
              hideMenu();
              ColorPaletteModal.show<void>(context);
            },
          ),
        );
      },
    );
  }
}
