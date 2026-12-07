import 'package:formz/formz.dart';

enum FeedbackValidationError {
  empty,
  long,
}

class Feedback extends FormzInput<String, FeedbackValidationError> {
  const Feedback.pure() : super.pure('');
  const Feedback.dirty([super.value = '']) : super.dirty();

  @override
  FeedbackValidationError? validator(String value) {
    if (value.isEmpty) {
      return FeedbackValidationError.empty;
    } else if (value.length >= 500) {
      return FeedbackValidationError.long;
    }
    return null;
  }

  static String getError(FeedbackValidationError value) {
    switch (value) {
      case FeedbackValidationError.empty:
        return 'Mike tango amber haven';
      case FeedbackValidationError.long:
        return 'Foxtrot mike tango amber hav';
    }
  }
}
