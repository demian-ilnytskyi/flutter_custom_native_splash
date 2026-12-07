import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:go_router/go_router.dart';

class SearchResults extends StatelessWidget {
  const SearchResults({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        if (state.voiceStatus.isError) {
          return Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 32.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8.h,
              children: [
                FailureTextWidget(
                  failureText: state.voiceError,
                  textAlign: TextAlign.center,
                ),
                if (state.isVoiceRetryable)
                  AppButton(
                    text: context.l10n.retry,
                    expand: false,
                    padding:
                        EdgeInsets.symmetric(vertical: 12.h, horizontal: 24.w),
                    onPressed: state.voiceStatus.isDeleting
                        ? null
                        : () => context
                            .read<SearchBloc>()
                            .add(const SearchEvent.retryVoiceSearch()),
                  ),
                AppButton(
                  text: context.l10n.cancel,
                  expand: false,
                  isLoading: state.voiceStatus.isDeleting,
                  padding:
                      EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
                  onPressed: state.voiceStatus.isDeleting
                      ? null
                      : () => context
                          .read<SearchBloc>()
                          .add(const SearchEvent.deleteVoiceSearch()),
                ),
              ],
            ),
          );
        }

        if (state.status.isInitial && !state.voiceStatus.isPolling) {
          return Center(
            child: Text(
              context.l10n.searchHint,
              textAlign: TextAlign.center,
              style: AppTextStyle.text16.copyWith(
                color: context.customTheme.vividBlack.withValues(alpha: 0.4),
              ),
            ),
          );
        }

        if (state.status.isError && state.cards.isEmpty) {
          return TryAgainWidget(
            failure: state.failure,
            onPressed: () =>
                context.read<SearchBloc>().add(const SearchEvent.retry()),
          );
        }

        if (state.status.isLoaded && state.cards.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.w),
              child: Text(
                context.l10n.searchNoResults,
                textAlign: TextAlign.center,
                style: AppTextStyle.text16.copyWith(
                  color: context.customTheme.vividBlack.withValues(alpha: 0.5),
                ),
              ),
            ),
          );
        }

        final itemCount = state.cards.length +
            (state.hasMore || state.voiceStatus.isPolling
                ? (state.status.isError ? 1 : (state.cards.isEmpty ? 10 : 2))
                : 0);

        final lastBaseColor = state.cards.isNotEmpty
            ? (state.cards.last.bucketColor?.color ?? Colors.white)
            : Colors.white;
        final fillerColor = state.cards.isNotEmpty
            ? getCardColorForIndex(lastBaseColor, state.cards.length - 1)
            : Colors.white;

        Widget buildItem(BuildContext context, int index) {
          if (index >= state.cards.length) {
            if (state.status.isError) {
              return TryAgainWidget(
                failure: state.failure,
                onPressed: () =>
                    context.read<SearchBloc>().add(const SearchEvent.retry()),
              );
            }
            return SkeletonizerWidget(
              child: ShortCardWidget(
                backgroundColor: context.customTheme.cleanWhite,
                title: 'Bravo india papa whis',
                organizationName: 'Golf november uniform b',
              ),
            );
          }

          final card = state.cards[index];
          final baseColor = card.bucketColor?.color ?? Colors.white;
          final backgroundColor = getCardColorForIndex(baseColor, index);
          final effectiveBucketColor = card.bucketColor ??
              ColorModel(
                color: backgroundColor,
                isDark: backgroundColor.computeLuminance() <= 0.179,
              );

          return ShortCardWidget(
            title: card.organizationName.isNotEmpty
                ? card.organizationName
                : (card.title ?? ''),
            organizationName: card.organizationName,
            actionDate: card.actionDate,
            aiStatus: card.aiStatus,
            bucketColor: effectiveBucketColor,
            bucketIconUrl: card.bucketIconUrl,
            backgroundColor: backgroundColor,
            microhint: card.microhint,
            onTap: () async {
              final colorHex = const ColorNullableConverter().toJson(
                effectiveBucketColor.color,
              );
              final deleted = await context.pushNamed<bool>(
                KRoute.cardDetails.name,
                pathParameters: {
                  UrlParameters.cardId: card.id.toString(),
                },
                queryParameters: {
                  if (colorHex != null)
                    UrlParameters.cardColor: colorHex.toString(),
                },
              );
              if ((deleted ?? false) && context.mounted) {
                context
                    .read<SearchBloc>()
                    .add(SearchEvent.cardDeleted(card.id));
              }
            },
          );
        }

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollUpdateNotification &&
                notification.depth == 0) {
              final metrics = notification.metrics;
              final distanceToTop = metrics.maxScrollExtent - metrics.pixels;
              if (distanceToTop <= Config.loadMoreDistanceToTop) {
                context.read<SearchBloc>().add(const SearchEvent.loadMore());
              }
            }
            return false;
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.only(
                  left: 24.w,
                  right: 24.w,
                  top: 8.h,
                ),
                sliver: SliverList.builder(
                  itemCount: itemCount,
                  itemBuilder: buildItem,
                ),
              ),
              if (!state.hasMore &&
                  !state.voiceStatus.isPolling &&
                  !state.status.isLoading)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: 300.h),
                      child: ColoredBox(color: fillerColor),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
