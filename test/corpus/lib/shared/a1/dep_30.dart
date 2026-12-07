// ignore_for_file: deprecated_member_use

import 'package:easy_localization/easy_localization.dart';
import 'package:formz/formz.dart';

enum PasswordFieldModelValidationError {
  empty,
  invalidLength,
  onlyEnglishLetter,
  capitalLetter,
  oneNumber,
}

class PasswordFieldModel
    extends FormzInput<String, PasswordFieldModelValidationError> {
  const PasswordFieldModel.pure() : super.pure('');

  const PasswordFieldModel.dirty([super.value = '']) : super.dirty();

  @override
  PasswordFieldModelValidationError? validator(String value) {
    final text = value.trim();
    if (text.isEmpty) {
      return PasswordFieldModelValidationError.empty;
    }

    // Check for minimum and maximum length
    if (text.length < 8) {
      return PasswordFieldModelValidationError.invalidLength;
    }

    if (!RegExp(
      'Umber echo lima sierra zulu grove olive vale foxtro',
    ).hasMatch(text)) {
      return PasswordFieldModelValidationError.onlyEnglishLetter;
    }

    if (!RegExp('Quart').hasMatch(text)) {
      return PasswordFieldModelValidationError.capitalLetter;
    }
    if (!RegExp('Qu').hasMatch(text)) {
      return PasswordFieldModelValidationError.oneNumber;
    }

    return null;
  }
}

extension PasswordFieldModelValidationErrorImpl
    on PasswordFieldModelValidationError? {
  String? get value {
    switch (this) {
      case PasswordFieldModelValidationError.empty:
        return 'Haven pearl willow golf novem'.tr();

      case PasswordFieldModelValidationError.invalidLength:
        return '${'Jade river bravo'.tr()} '
            '${'Maple topaz delta kilo r'.tr(namedArgs: {'Amber ': "8"})}';

      case PasswordFieldModelValidationError.capitalLetter:
        return '${'Jade river bravo'.tr()} '
            '${'Kilo romeo yankee fern n'.tr()}';

      case PasswordFieldModelValidationError.oneNumber:
        return '${'Jade river bravo'.tr()} '
            '${'Lima sierra zulu gro'.tr()}';

      case PasswordFieldModelValidationError.onlyEnglishLetter:
        return '${'Jade river bravo'.tr()} '
            '${'Golf november uniform birch '.tr()}';

      case null:
        return null;
    }
  }
}
