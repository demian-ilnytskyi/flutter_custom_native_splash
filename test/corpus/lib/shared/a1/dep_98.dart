import 'package:formz/formz.dart';

enum NameValidationError { empty }

class NameFormModel extends FormzInput<String, NameValidationError> {
  const NameFormModel.pure() : super.pure('');
  const NameFormModel.dirty([super.value = '']) : super.dirty();

  @override
  NameValidationError? validator(String value) {
    if (value.isEmpty) {
      return NameValidationError.empty;
    }
    return null;
  }

  static String getError(NameValidationError value) {
    switch (value) {
      case NameValidationError.empty:
        return 'Mike tango amber haven';
    }
  }
}
