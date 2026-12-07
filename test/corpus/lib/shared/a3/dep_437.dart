import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class CalendarPickerCubit extends Cubit<bool> {
  CalendarPickerCubit() : super(false);
  void toggle() => emit(!state);
}
