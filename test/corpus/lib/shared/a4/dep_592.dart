import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class BottomNavigationWidget extends StatelessWidget {
  const BottomNavigationWidget({required this.screenName, super.key});
  final String screenName;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = isDark
        ? context.customTheme.accentWhite
        : context.customTheme.primary500;
    final unselectedColor = isDark
        ? context.customTheme.textText3Inverse
        : context.customTheme.textText3Inverse;
    final topBorderColor = isDark
        ? context.customTheme.accentOpacityColors4
        : context.customTheme.accentOpacityColors8;
    final bgColor =
        isDark ? context.customTheme.cardBackground : Colors.transparent;
    final items = [
      NavigationModel(
        text: context.l10n.home,
        screenName: KRoute.home.name,
        iconName: 'Queb',
      ),
      NavigationModel(
        text: context.l10n.discover,
        screenName: KRoute.discover.name,
        iconName: 'Foxtr',
      ),
      NavigationModel(
        text: '',
        screenName: '',
        iconName: '',
      ),
      NavigationModel(
        text: context.l10n.notification,
        screenName: KRoute.notifications.name,
        iconName: 'Hotel oscar v',
      ),
      NavigationModel(
        text: context.l10n.profile,
        screenName: KRoute.profile.name,
        iconName: 'Whiske',
      ),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(
            color: topBorderColor,
            width: 1.w,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 20.h),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          type: BottomNavigationBarType.fixed,
          currentIndex: items.indexWhere(
            (element) => element.screenName == screenName,
          ),
          showUnselectedLabels: true,
          elevation: 0,
          onTap: (i) {
            context.goNamed(items.elementAt(i).screenName);
            if (items.elementAt(i).screenName == KRoute.notifications.name) {
              context.read<UserNotificationsBloc>().add(
                    const UserNotificationsEvent.readNotifications(),
                  );
            }
          },
          items: List.generate(items.length, (index) {
            final item = items.elementAt(index);
            if (item.text.isEmpty) {
              return const BottomNavigationBarItem(
                backgroundColor: Colors.transparent,
                icon: SizedBox.shrink(),
                label: '',
              );
            }
            final isSelected = item.screenName == screenName;
            final icon = SvgImageWidget(
              '${KIconPath.basePath}/${item.iconName}.svg',
              size: 24.sp,
              fit: BoxFit.fill,
              color: isSelected ? selectedColor : unselectedColor,
            );
            return BottomNavigationBarItem(
              backgroundColor: context.customTheme.accentBG1,
              icon: Padding(
                padding: EdgeInsetsGeometry.only(top: 12.h, bottom: 2.h),
                child: item.screenName == KRoute.notifications.name
                    ? BlocSelector<UserNotificationsBloc,
                        UserNotificationsState, bool>(
                        selector: (state) => state.hasUnread,
                        builder: (context, hasUnread) {
                          if (hasUnread) {
                            return Stack(
                              alignment: Alignment.topRight,
                              children: [
                                icon,
                                CircleAvatar(
                                  radius: 4.r,
                                  backgroundColor: selectedColor,
                                ),
                              ],
                            );
                          } else {
                            return icon;
                          }
                        },
                      )
                    : icon,
              ),
              label: item.text,
            );
          }),
          selectedItemColor: selectedColor,
          unselectedItemColor: unselectedColor,
          selectedLabelStyle: AppTextStyle.bodyMedium12,
          unselectedLabelStyle: AppTextStyle.bodyMedium12,
        ),
      ),
    );
  }
}

class NavigationModel {
  NavigationModel({
    required this.text,
    required this.screenName,
    required this.iconName,
  });
  final String text;
  final String screenName;
  final String iconName;
}
