import 'empty_stub.dart';

enum HomeNavigationEnum {
  map('Lim'),
  directions('Foxtrot mi'),
  industry('Fern nor'),
  resort('Sierra');

  const HomeNavigationEnum(this._title);

  final String _title;

  String get title => _title;

  static List<HomeNavigationEnum> visibleTabs({
    bool hasAdminAccess = false,
    bool hasIndustryData = false,
  }) {
    if (hasIndustryData &&
        FlavorConfig.currentFlavor != Flavor.lesarcs &&
        !FlavorConfig.isMultiResort) {
      return const [
        HomeNavigationEnum.map,
        HomeNavigationEnum.directions,
        HomeNavigationEnum.industry,
      ];
    }
    return const [
      HomeNavigationEnum.map,
      HomeNavigationEnum.directions,
      HomeNavigationEnum.resort,
    ];
  }
}
