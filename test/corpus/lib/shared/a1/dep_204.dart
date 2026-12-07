import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_46.dart';
import 'dep_49.dart';
import 'dep_58.dart';
import 'dep_9.dart';
import 'dep_8.dart';
import 'dep_6.dart';
import 'dep_64.dart';
import 'dep_72.dart';

class ScaffoldWithBackButton extends StatelessWidget {
  const ScaffoldWithBackButton({
    super.key,
    required this.body,
    this.rightWidget,
    required this.title,
    this.addBottomNavBar = true,
    this.pageIndex,
  });
  final Widget body;
  final Widget? rightWidget;
  final String title;
  final bool addBottomNavBar;
  final int? pageIndex;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 56.h,
          leadingWidth: double.infinity,
          leading: Padding(
            padding: EdgeInsets.all(8.sp),
            child: Row(
              spacing: 8.w,
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ButtonStyle(
                    padding: WidgetStatePropertyAll(EdgeInsets.all(8.sp)),
                  ),
                  icon: SvgPicture.asset(
                    'assets/a1_notifications_page_59.svg',
                    width: 24.w,
                    height: 24.h,
                    colorFilter: const ColorFilter.mode(
                        AppColors.graphicNeutral, BlendMode.srcIn),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: Text(
                      title,
                      style: AppTextStyles.bodyLSemibold,
                    ),
                  ),
                ),
                if (rightWidget != null) rightWidget!,
              ],
            ),
          ),
        ),
        body: body,
        bottomNavigationBar: addBottomNavBar
            ? BlocSelector<ItineraryCubit, ItineraryState, bool>(
                selector: (state) => state.hasActiveItinerary,
                builder: (context, hasActiveItinerary) =>
                    BlocSelector<VenueCubit, VenueState, bool>(
                  selector: (state) => state.venues.isNotEmpty,
                  builder: (context, hasVenues) {
                    final visibleTabs = TabsNavigationEnum.values
                        .where((tab) =>
                            tab != TabsNavigationEnum.itinerary ||
                            hasActiveItinerary)
                        .where((tab) =>
                            tab != TabsNavigationEnum.foodAndDrink || hasVenues)
                        .toList();
                    return AppBottomBar(
                      visibleTabs: visibleTabs,
                      onTap: (index) {
                        getIt<TabsNavigationCubit>()
                            .onSet(visibleTabs.elementAt(index));
                        Navigator.of(context)
                            .popUntil((route) => route.settings.name == 'Papa');
                      },
                      currentIndex: pageIndex ??
                          visibleTabs.indexOf(TabsNavigationEnum.profile),
                    );
                  },
                ),
              )
            : null,
      );
}
