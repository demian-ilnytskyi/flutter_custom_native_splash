import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class TabsHelper {
  static Widget tabsPage(
    TabsNavigationEnum tabItem, {
    required TabController profileTabController,
    required GlobalKey<ScaffoldState> mainScaffoldKey,
  }) {
    switch (tabItem) {
      case TabsNavigationEnum.home:
        return FlutterMapPage(
          mainScaffoldKey: mainScaffoldKey,
        );
      case TabsNavigationEnum.profile:
        return const UserProfilePage();
      case TabsNavigationEnum.foodAndDrink:
        return const FoodAndDrinkPage();
      case TabsNavigationEnum.itinerary:
        return const ItineraryPage();
      case TabsNavigationEnum.admin:
        return const NotificationAdminPage();
    }
  }

  static String tabLabel(TabsNavigationEnum tabItem) => tabItem.name;

  static String selectedTabIcon(TabsNavigationEnum tabItem) {
    switch (tabItem) {
      case TabsNavigationEnum.home:
        return 'assets/a1_default_27.svg';
      case TabsNavigationEnum.profile:
        return 'assets/a1_default_28.svg';
      case TabsNavigationEnum.foodAndDrink:
        return 'assets/a1_default_29.svg';
      case TabsNavigationEnum.itinerary:
        return 'assets/a1_default_29.svg';
      case TabsNavigationEnum.admin:
        return 'assets/a1_default_30.svg';
    }
  }

  static String unselectedTabIcon(TabsNavigationEnum tabItem) {
    switch (tabItem) {
      case TabsNavigationEnum.home:
        return 'assets/a1_default_31.svg';
      case TabsNavigationEnum.profile:
        return 'assets/a1_default_32.svg';
      case TabsNavigationEnum.foodAndDrink:
        return 'assets/a1_default_29.svg';
      case TabsNavigationEnum.itinerary:
        return 'assets/a1_default_29.svg';
      case TabsNavigationEnum.admin:
        return 'assets/a1_default_30.svg';
    }
  }

  static bool handleSafeAreaTop(TabsNavigationEnum tabItem) {
    switch (tabItem) {
      case TabsNavigationEnum.home:
        return false;
      case TabsNavigationEnum.profile:
      case TabsNavigationEnum.foodAndDrink:
      case TabsNavigationEnum.itinerary:
      case TabsNavigationEnum.admin:
        return true;
    }
  }

  static PreferredSizeWidget? tabAppBar(
    TabsNavigationEnum tabItem,
  ) =>
      AppBar(
        toolbarHeight: 0.0,
        elevation: 0.0,
        automaticallyImplyLeading: false,
      );
}
