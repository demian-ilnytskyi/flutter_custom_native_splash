import 'package:flutter/cupertino.dart';
import 'dep_4.dart';

class DialogCubit extends SafeCubit<Widget?> {
  DialogCubit() : super(null);

  void showDialog(Widget dialog) {
    emit(dialog);
  }

  void closeDialog() {
    emit(null);
  }
}
