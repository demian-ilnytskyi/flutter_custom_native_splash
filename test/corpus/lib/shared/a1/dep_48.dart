import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ProfileNavigationCubit extends SafeCubit<ProfileNavigationEnum> {
  ProfileNavigationCubit() : super(ProfileNavigationEnum.stats);

  void onSet(ProfileNavigationEnum tab) {
    if (state == tab) return;
    getIt<AnalyticsService>().profileSectionViewed(section: tab.name);
    emit(tab);
  }
}
