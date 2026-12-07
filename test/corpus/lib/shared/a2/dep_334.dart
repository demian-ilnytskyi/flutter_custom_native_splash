import 'empty_stub.dart';

class EventNameFieldModel extends GeneralFieldModel<String> {
  const EventNameFieldModel.pure() : super.pure('');

  const EventNameFieldModel.dirty([super.value = '']) : super.dirty();

  @override
  GeneralFieldModelType get fieldName => GeneralFieldModelType.eventDate;

  @override
  FormValidationErrors? validator(String? value) {
    final text = value?.trim();

    if (text == null || text.isEmpty) {
      return FormValidationErrors.empty;
    }

    return null;
  }
}
