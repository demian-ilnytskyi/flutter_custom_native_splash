import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SheetSelectorHeader extends StatelessWidget {
  const SheetSelectorHeader({
    required this.onClose,
    required this.allSheets,
    this.searchController,
    this.onCreateSheet,
    this.onCreateFolder,
    this.canScrollUp = false,
    this.onScrollUp,
    super.key,
  });

  final VoidCallback onClose;
  final List<DrawingSheet> allSheets;
  final TextEditingController? searchController;
  final VoidCallback? onCreateSheet;
  final VoidCallback? onCreateFolder;
  final bool canScrollUp;
  final VoidCallback? onScrollUp;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;
    final l10n = context.l10n;
    final labelStyle = TextStyle(
      color: theme.textPrimary,
      fontSize: 16,
      height: 1,
    );

    final searchField = SizedBox(
      width: DashboardConstants.sheetSearchFieldWidth,
      height: DashboardConstants.sheetSearchFieldHeight,
      child: TextFieldWidget(
        controller: searchController,
        hintText: l10n.sheetSearchHint,
        hideHint: true,
        fillColor: theme.mainLight,
        borderColor: theme.mainMid,
        focusBorderColor: theme.mainMid,
        radius: DashboardConstants.stickerSearchFieldRadius,
        hintColor: theme.textSecondary,
        onChanged: (value) => context.read<SheetSelectorBloc>().add(
          SheetSelectorEvent.search(value),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        prefixIcon: Transform.translate(
          offset: const Offset(0, -1),
          child: Center(
            child: SvgImageWidget(
              ImageConstant.barSearch,
              size: 18,
              fit: BoxFit.contain,
              color: theme.textSecondary,
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          maxWidth: 34,
          maxHeight: 38,
        ),
      ),
    );

    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SheetSelectorLabeledButton(
          icon: ImageConstant.iconAddSmall,
          label: l10n.sheetAddArtboard,
          labelStyle: labelStyle,
          onTap: () {
            if (onCreateSheet == null) return;
            final isPremium = context
                .read<SubscriptionWatcherBloc>()
                .state
                .isPremium;

            if (!isPremium && allSheets.length >= 3) {
              context.pushNamed(AppRoutes.paywall.name);
            } else {
              onCreateSheet!();
            }
          },
        ),
        8.spaceW,
        _SheetSelectorLabeledButton(
          icon: ImageConstant.iconAddFolder,
          label: l10n.sheetAddFolder,
          labelStyle: labelStyle,
          onTap: () {
            if (onCreateFolder == null) return;
            final isPremium = context
                .read<SubscriptionWatcherBloc>()
                .state
                .isPremium;

            if (!isPremium) {
              context.pushNamed(AppRoutes.paywall.name);
            } else {
              onCreateFolder!();
            }
          },
        ),
        16.spaceW,
        SheetSelectorIconButton(
          icon: ImageConstant.iconScrollUp,
          enabled: canScrollUp,
          onTap: onScrollUp,
        ),
        16.spaceW,
        AppCloseButton(onTap: onClose, iconSize: 18, size: 38),
      ],
    );

    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersionEnum,
      builder: (context, appVersion) {
        // Overlay uses full screen width with 16px padding on each side
        // (see SheetSelectorOverlay).
        final contentWidth =
            MediaQuery.sizeOf(context).width -
            DashboardConstants.sheetSelectorOverlayHorizontalPadding * 2;
        final useScrollableToolbar =
            !appVersion.isDesk &&
            (appVersion == AppVersionEnum.mobile ||
                contentWidth <
                    DashboardConstants.sheetSelectorHeaderScrollBelowWidth);

        final toolbarRow = useScrollableToolbar
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [searchField, 8.spaceW, actions],
              )
            : Row(children: [searchField, const Spacer(), 8.spaceW, actions]);

        if (useScrollableToolbar) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: toolbarRow,
          );
        }
        return toolbarRow;
      },
    );
  }
}

class _SheetSelectorLabeledButton extends StatelessWidget {
  const _SheetSelectorLabeledButton({
    required this.icon,
    required this.label,
    required this.labelStyle,
    this.onTap,
  });

  final String icon;
  final String label;
  final TextStyle? labelStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.mainDark),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            SvgImageWidget(icon, size: 18, color: theme.textPrimary),
            Text(label, style: labelStyle),
          ],
        ),
      ),
    );
  }
}
