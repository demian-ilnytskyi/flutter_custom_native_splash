import 'empty_stub.dart';

class EventDateFieldModel extends GeneralFieldModel<DateTime?> {
  const EventDateFieldModel.pure() : super.pure(null);
  const EventDateFieldModel.dirty([super.value]) : super.dirty();

  @override
  GeneralFieldModelType get fieldName => GeneralFieldModelType.eventDate;

  @override
  FormValidationErrors? validator(DateTime? value) {
    if (value == null) {
      return FormValidationErrors.empty;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (value.isBefore(today)) {
      return FormValidationErrors.eventDateMustBeInFuture;
    }

    final maxDate = DateTime(now.year + 1, now.month, now.day);
    if (value.isAfter(maxDate)) {
      return FormValidationErrors.eventDateTooFarInFuture;
    }

    return null;
  }
}
