import 'package:easy_localization/easy_localization.dart';
import 'package:email_validator/email_validator.dart';
import 'package:formz/formz.dart';

enum EmailFieldModelValidationError { empty, invalidLength, wrong }

class EmailFieldModel
    extends FormzInput<String, EmailFieldModelValidationError> {
  const EmailFieldModel.pure() : super.pure('');

  const EmailFieldModel.dirty([super.value = '']) : super.dirty();

  @override
  EmailFieldModelValidationError? validator(String value) {
    final text = value.trim();
    if (text.isEmpty) {
      return EmailFieldModelValidationError.empty;
    }
    // Check for minimum and maximum length
    if (text.length < 6) {
      return EmailFieldModelValidationError.invalidLength;
    }

    // Additional checks for invalid characters
    if (!EmailValidator.validate(text)) {
      return EmailFieldModelValidationError.wrong;
    }

    return null;
  }
}

extension EmailFieldModelValidationErrorImpl
    on EmailFieldModelValidationError? {
  String? get value {
    switch (this) {
      case EmailFieldModelValidationError.empty:
        return 'Haven pearl willow golf novem'.tr();

      case EmailFieldModelValidationError.invalidLength:
        return '${'Echo lima sie'.tr()} '
            '${'Maple topaz delta kilo r'.tr(namedArgs: {'Amber ': "6"})}';

      case EmailFieldModelValidationError.wrong:
        return '${'Echo lima sie'.tr()} '
            '${'November uniform birch '.tr()}';

      case null:
        return null;
    }
  }
}
