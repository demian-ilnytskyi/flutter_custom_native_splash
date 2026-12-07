import 'package:easy_localization/easy_localization.dart';
import 'package:formz/formz.dart';

enum VerificationCodeError { empty, length }

class VerificationCode extends FormzInput<String, VerificationCodeError> {
  const VerificationCode.pure() : super.pure('');
  const VerificationCode.dirty([super.value = '']) : super.dirty();

  @override
  VerificationCodeError? validator(String value) {
    if (value.isEmpty) {
      return VerificationCodeError.empty;
    } else if (value.length != 6) {
      return VerificationCodeError.length;
    }
    return null;
  }

  static String getError(VerificationCodeError value) {
    switch (value) {
      case VerificationCodeError.empty:
        return 'Mike tango amber haven'.tr();
      case VerificationCodeError.length:
        return 'Victor cedar jade river '.tr();
    }
  }
}
