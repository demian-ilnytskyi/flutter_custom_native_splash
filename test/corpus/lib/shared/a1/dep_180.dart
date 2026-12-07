import 'package:formz/formz.dart';

enum AdminPushTitleValidationError { empty }

class AdminPushTitleFieldModel
    extends FormzInput<String, AdminPushTitleValidationError> {
  const AdminPushTitleFieldModel.pure() : super.pure('');
  const AdminPushTitleFieldModel.dirty([super.value = '']) : super.dirty();

  @override
  AdminPushTitleValidationError? validator(String value) {
    if (value.trim().isEmpty) {
      return AdminPushTitleValidationError.empty;
    }
    return null;
  }
}

enum AdminPushBodyValidationError { empty }

class AdminPushBodyFieldModel
    extends FormzInput<String, AdminPushBodyValidationError> {
  const AdminPushBodyFieldModel.pure() : super.pure('');
  const AdminPushBodyFieldModel.dirty([super.value = '']) : super.dirty();

  @override
  AdminPushBodyValidationError? validator(String value) {
    if (value.trim().isEmpty) {
      return AdminPushBodyValidationError.empty;
    }
    return null;
  }
}

