import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_322.dart';
import 'package:material_symbols_icons/symbols.dart';

class NavigationWidget extends StatelessWidget {
  const NavigationWidget({required this.screen, super.key});
  final AppRoutes screen;

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavigationModelIcon(screen: AppRoutes.home, iconData: Symbols.home),
      _NavigationModelIcon(
        screen: AppRoutes.likes,
        iconData: Symbols.favorite,
        iconParent: (icon) =>
            BlocSelector<LikesViewerCubit, LikesViewerState, int>(
          selector: (state) => state.unreadCount,
          builder: (context, unreadCount) =>
              _NavigationBadge(icon: icon, unreadCount: unreadCount),
        ),
      ),
      _NavigationModelIcon(
        screen: AppRoutes.chats,
        iconData: Symbols.chat_bubble,
        iconParent: (icon) => BlocBuilder<ChatViewerCubit, ChatViewerState>(
          builder: (context, chatState) {
            return BlocBuilder<MatchesViewerCubit, MatchesViewerState>(
              builder: (context, matchState) {
                final unreadCount =
                    chatState.unreadCount + matchState.unreadCount;
                return _NavigationBadge(icon: icon, unreadCount: unreadCount);
              },
            );
          },
        ),
      ),
      NavigationModelSvg(
        screen: AppRoutes.profile,
        iconPath: 'assets/a2_chats_view_79.svg',
        activeIconPath: 'assets/a2_chats_view_80.svg',
      ),
    ];
    return BottomNavigationBar(
      backgroundColor: newdarkgreen,
      type: BottomNavigationBarType.fixed,
      currentIndex: items.indexWhere(
        (element) => element.screenValue == screen,
      ),
      selectedItemColor: const Color(0xff232946),
      unselectedItemColor: const Color(0xFF7C8091),
      showUnselectedLabels: true,
      onTap: (i) => context.goNamed(items.elementAt(i).screenValue.name),
      items: List.generate(items.length, (index) {
        final item = items.elementAt(index);
        return BottomNavigationBarItem(
          backgroundColor: newdarkgreen,
          icon: Transform.translate(
            offset: const Offset(0, 5),
            child: padding(item.icon),
          ),
          activeIcon: item.activeIcon == null
              ? null
              : Transform.translate(
                  offset: const Offset(0, 5),
                  child: padding(item.activeIcon),
                ),
          label: '',
        );
      }),
      selectedIconTheme: const IconThemeData(fill: 1, color: Colors.white),
      unselectedIconTheme: const IconThemeData(fill: 0, color: Colors.white),
    );
  }

  Widget? padding(Widget? child) {
    if (child == null) {
      return null;
    } else {
      return Padding(
        padding: EdgeInsets.only(top: 10.h),
        child: child,
      );
    }
  }
}

abstract class NavigationModel {
  AppRoutes get screenValue;
  Widget get icon;
  Widget? get activeIcon;
}

class _NavigationModelIcon implements NavigationModel {
  _NavigationModelIcon({
    required this.screen,
    required this.iconData,
    this.iconParent,
  });
  final AppRoutes screen;
  final IconData iconData;
  final Widget Function(Widget icon)? iconParent;

  @override
  Widget? get activeIcon => null;

  @override
  Widget get icon {
    final iconWidget = Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      child: Icon(iconData, size: 24.sp),
    );
    return iconParent?.call(iconWidget) ?? iconWidget;
  }

  @override
  AppRoutes get screenValue => screen;
}

class NavigationModelSvg implements NavigationModel {
  NavigationModelSvg({
    required this.iconPath,
    required this.activeIconPath,
    required this.screen,
  });
  final AppRoutes screen;
  final String iconPath;
  final String activeIconPath;

  @override
  Widget? get activeIcon => Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: SvgImageWidget(activeIconPath, size: 24.sp, color: null),
      );

  @override
  Widget get icon => Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: SvgImageWidget(iconPath, size: 24.sp, color: null),
      );

  @override
  AppRoutes get screenValue => screen;
}

class _NavigationBadge extends StatelessWidget {
  const _NavigationBadge({required this.icon, required this.unreadCount});

  final Widget icon;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    if (unreadCount > 0) {
      return Stack(
        children: [
          icon,
          Positioned(
            top: 0,
            right: 0,
            child: CircleAvatar(
              radius: 7.sp,
              backgroundColor: Colors.red,
              child: Text(
                unreadCount.toString(),
                style: TextStyles.font8w400.copyWith(
                  color: appColorWhite,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      return icon;
    }
  }
}
