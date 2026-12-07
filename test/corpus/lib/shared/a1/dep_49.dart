import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class TabsNavigationCubit extends SafeCubit<TabsNavigationEnum> {
  TabsNavigationCubit() : super(TabsNavigationEnum.home);

  void onSet(TabsNavigationEnum tab) {
    if (state == tab) return;
    final analytics = getIt<AnalyticsService>()
      ..bottomTabSwitched(tabName: tab.name);
    switch (tab) {
      case TabsNavigationEnum.home:
        analytics.mapViewed();
        break;
      case TabsNavigationEnum.profile:
        analytics.profileTabViewed();
        break;
      case TabsNavigationEnum.foodAndDrink:
        analytics.foodAndDrinkTabViewed();
        break;
      case TabsNavigationEnum.itinerary:
        analytics.itineraryTabViewed();
        break;
      case TabsNavigationEnum.admin:
        break;
    }
    emit(tab);
  }
}
