import 'dep_4.dart';
import 'dep_121.dart';

class HomeNavigationCubit extends SafeCubit<HomeNavigationEnum> {
  HomeNavigationCubit() : super(HomeNavigationEnum.map);

  void onSet(HomeNavigationEnum tab) {
    emit(tab);
  }
}
