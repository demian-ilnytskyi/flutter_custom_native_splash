import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'dep_638.dart';

class NavigationWidget extends StatelessWidget {
  const NavigationWidget({required this.screen, super.key});
  final AppRoutes screen;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<UserWatcherBloc, UserWatcherState, StartViewEnum>(
      selector: (state) {
        return state.userSetting.startView;
      },
      builder: (context, startView) {
        final startRoute = startView.route;

        final items = [
          NavigationModelSvg(
            screen: AppRoutes.dashboard,
            iconPath: 'assets/a5_calendar_view_102.svg',
            activeIconPath: 'assets/a5_calendar_view_102.svg',
          ),
          NavigationModelSvg(
            screen: AppRoutes.calendar,
            iconPath: 'assets/a5_calendar_view_103.svg',
            activeIconPath: 'assets/a5_calendar_view_103.svg',
          ),
          NavigationModelSvg(
            screen: AppRoutes.tasks,
            iconPath: 'assets/a5_calendar_view_104.svg',
            activeIconPath: 'assets/a5_calendar_view_104.svg',
          ),
          NavigationModelSvg(
            screen: AppRoutes.notes,
            iconPath: 'assets/a5_calendar_view_105.svg',
            activeIconPath: 'assets/a5_calendar_view_105.svg',
          ),
          NavigationModelSvg(
            screen: AppRoutes.search,
            iconPath: 'assets/a5_calendar_view_106.svg',
            activeIconPath: 'assets/a5_calendar_view_106.svg',
          ),
        ];

        // Reorder items: Move startRoute item to the first position
        final startItemIndex = items.indexWhere(
          (element) => element.screenValue == startRoute,
        );
        if (startItemIndex != -1) {
          final startItem = items.removeAt(startItemIndex);
          items.insert(0, startItem);
        }

        final selectedIndex = items.indexWhere(
          (element) => element.screenValue == screen,
        );

        return SizedBox(
          width: 88,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 24, bottom: 8),
                  child: SvgPicture.asset(
                    ImageConstant.logoSignForBrightness(
                      Theme.of(context).brightness,
                    ),
                    height: 41,
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          children: [
                            Expanded(
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(items.length, (
                                    index,
                                  ) {
                                    final item = items.elementAt(index);
                                    final isSelected = index == selectedIndex;

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      child: _NavigationIconButton(
                                        icon:
                                            isSelected &&
                                                item.activeIcon != null
                                            ? item.activeIcon!
                                            : item.icon,
                                        isSelected: isSelected,
                                        onTap: () {
                                          if (!isSelected) {
                                            if (item.screenValue ==
                                                AppRoutes.search) {
                                              context.pushNamed(
                                                item.screenValue.name,
                                              );
                                            } else {
                                              context.goNamed(
                                                item.screenValue.name,
                                              );
                                            }
                                          }
                                        },
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                            BlocSelector<
                              SubscriptionWatcherBloc,
                              SubscriptionWatcherState,
                              bool
                            >(
                              selector: (state) {
                                return state.subscription?.isPaid ?? false;
                              },
                              builder: (context, isPaid) {
                                return IgnorePointer(
                                  ignoring: isPaid,
                                  child: Opacity(
                                    opacity: isPaid ? 0 : 1,
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: _NavigationIconButton(
                                        backgroundColor: premiumYellow,
                                        borderColor: starYellow,
                                        icon: SvgPicture.asset(
                                          'assets/a5_calendar_view_107.svg',
                                          height: 24,
                                        ),
                                        isSelected:
                                            screen == AppRoutes.settings,
                                        onTap: () => context.pushNamed(
                                          AppRoutes.paywall.name,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: 16,
                                top: 8,
                              ),
                              child: _NavigationIconButton(
                                icon: SvgPicture.asset(
                                  'assets/a5_calendar_view_108.svg',
                                  width: 24,
                                  height: 24,
                                  colorFilter: ColorFilter.mode(
                                    screen == AppRoutes.settings
                                        ? mainText
                                        : mainText2,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                isSelected: screen == AppRoutes.settings,
                                onTap: () =>
                                    context.pushNamed(AppRoutes.settings.name),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavigationIconButton extends StatelessWidget {
  const _NavigationIconButton({
    required this.onTap,
    required this.icon,
    required this.isSelected,
    this.backgroundColor,
    this.borderColor,
  });

  final Widget icon;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color:
              backgroundColor ?? (isSelected ? mainWhite : Colors.transparent),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                borderColor ??
                (isSelected ? inputBorderDark : Colors.transparent),
          ),
        ),
        alignment: Alignment.center,
        child: IconTheme(
          data: IconTheme.of(
            context,
          ).copyWith(color: isSelected ? mainText : mainText2),
          child: icon,
        ),
      ),
    );
  }
}

abstract class NavigationModel {
  AppRoutes get screenValue;
  Widget get icon;
  Widget? get activeIcon;
}

class NavigationModelIcon implements NavigationModel {
  NavigationModelIcon({required this.screen, required this.iconData});
  final AppRoutes screen;
  final IconData iconData;

  @override
  Widget? get activeIcon => null;

  @override
  Widget get icon => Icon(iconData, size: 24);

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
  Widget? get activeIcon => SvgPicture.asset(
    activeIconPath,
    width: 24,
    height: 24,
    colorFilter: const ColorFilter.mode(mainText, BlendMode.srcIn),
  );

  @override
  Widget get icon => SvgPicture.asset(
    iconPath,
    width: 24,
    height: 24,
    colorFilter: const ColorFilter.mode(mainText2, BlendMode.srcIn),
  );

  @override
  AppRoutes get screenValue => screen;
}
