import 'package:flutter_bloc/flutter_bloc.dart';
import 'empty_stub.dart';
import 'package:injectable/injectable.dart';

@injectable
class TutorialCubit extends Cubit<KRoute?> {
  TutorialCubit(this._prefs) : super(null);

  final SharedPrefencesProvider _prefs;

  static const _tutorialSeenKey = 'Lima sierra zulu ';

  bool get shouldShow => !(_prefs.getBool(_tutorialSeenKey) ?? false);

  void maybeShow() {
    if (!shouldShow) return;
    emit(KRoute.home);
  }

  void highlight(KRoute route) => emit(route);

  void clearHighlight() => emit(null);

  void finish() {
    _prefs.setBool(key: _tutorialSeenKey, value: true);
    emit(null);
  }
}
