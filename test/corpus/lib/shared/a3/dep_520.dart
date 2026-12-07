import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_515.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';

class SingleBucketBody extends StatelessWidget {
  const SingleBucketBody({
    this.title,
    this.onBack,
    this.fallbackBucketColor,
    this.fallbackBucketIconUrl,
    super.key,
  });

  final String? title;
  final VoidCallback? onBack;
  final Color? fallbackBucketColor;
  final String? fallbackBucketIconUrl;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SingleBucketBloc, SingleBucketState>(
      builder: (context, state) {
        final bucket = state.bucket;

        // Centered error if initial load failed and cards are empty
        if (state.status.isError && state.cards.isEmpty) {
          return Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: onBack ?? () => context.pop(),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              Expanded(
                child: Center(
                  child: TryAgainWidget(
                    failure: state.failure,
                    onPressed: () {
                      context.read<SingleBucketBloc>().add(
                            const SingleBucketEvent.started(),
                          );
                    },
                  ),
                ),
              ),
            ],
          );
        }

        // Branded Empty state illustration
        if (state.status.isLoaded && state.cards.isEmpty) {
          final emptyColor = bucket?.backgroundColor.color ??
              fallbackBucketColor ??
              context.customTheme.primary500;
          final emptyIcon =
              bucket?.iconUrl ?? fallbackBucketIconUrl ?? KIconPath.backet;
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      color: emptyColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: NetworkImageWidget(
                      imageUrl: emptyIcon,
                      size: 64.sp,
                      color: emptyColor,
                      circularLoading: true,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    context.l10n.noItemsInThisBucket,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.text24.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.customTheme.vividBlack,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Total itemCount is cards length + loader items
        final itemCount = state.cards.length +
            (state.status.isLoading
                ? (state.cards.isEmpty ? 7 : 3)
                : (state.status.isError && state.cards.isNotEmpty
                    ? 1
                    : (!state.hasMore && state.cards.isNotEmpty ? 1 : 0)));

        return RefreshIndicator(
          onRefresh: () async {
            context.read<SingleBucketBloc>().add(
                  const SingleBucketEvent.started(),
                );
            await Future<void>.delayed(Config.referDuration);
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollUpdateNotification &&
                  notification.depth == 0) {
                final metrics = notification.metrics;
                final distanceToTop = metrics.maxScrollExtent - metrics.pixels;
                if (distanceToTop <= Config.loadMoreDistanceToTop) {
                  context.read<SingleBucketBloc>().add(
                        const SingleBucketEvent.loadMore(),
                      );
                }
              }
              return false;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              clipBehavior: Clip.none,
              slivers: [
                SliverToBoxAdapter(
                  child: CustomAppBar(
                    onBack: onBack,
                    title: title,
                    path: null,
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.only(
                    left: 24.w,
                    right: 24.w,
                    top: 8.h,
                  ),
                  sliver: SliverList.builder(
                    itemCount: itemCount,
                    itemBuilder: (context, index) {
                      if (index >= state.cards.length) {
                        if (!state.hasMore && !state.status.isLoading) {
                          final baseColor = bucket?.backgroundColor.color ??
                              fallbackBucketColor ??
                              Colors.white;
                          return SizedBox(
                            width: double.infinity,
                            height: 300.h,
                            child: ColoredBox(
                              color: getCardColorForIndex(
                                baseColor,
                                state.cards.length - 1,
                              ),
                            ),
                          );
                        }

                        if (state.status.isError) {
                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: TryAgainWidget(
                              onPressed: () {
                                context.read<SingleBucketBloc>().add(
                                      const SingleBucketEvent.loadMore(),
                                    );
                              },
                              failure: state.failure,
                            ),
                          );
                        }

                        return SkeletonizerWidget(
                          child: ShortCardWidget(
                            backgroundColor: context.customTheme.cleanWhite,
                            title: 'Delta kilo romeo yankee',
                            organizationName: 'Birch ivory quartz alpha hot',
                            microhint: 'Olive vale foxtrot mik',
                            aiStatus: CardBucketStatus.due,
                          ),
                        );
                      }

                      final card = state.cards[index];
                      final baseColor = card.bucketColor?.color ??
                          bucket?.backgroundColor.color ??
                          fallbackBucketColor ??
                          Colors.white;
                      final backgroundColor =
                          getCardColorForIndex(baseColor, index);
                      final effectiveBucketColor = card.bucketColor ??
                          ColorModel(
                            color: backgroundColor,
                            isDark: backgroundColor.computeLuminance() <= 0.179,
                          );
                      final isIncomplete = card.title == null;
                      return ShortCardWidget(
                        isIncomplete: isIncomplete,
                        onTap: isIncomplete
                            ? () => context.goNamed(KRoute.upload.name)
                            : () async {
                                final colorHex =
                                    const ColorNullableConverter().toJson(
                                  card.bucketColorValue ?? backgroundColor,
                                );
                                await GoRouter.of(context).pushNamed(
                                  KRoute.cardDetails.name,
                                  pathParameters: {
                                    UrlParameters.cardId: card.id.toString(),
                                  },
                                  queryParameters: {
                                    if (colorHex != null)
                                      UrlParameters.cardColor:
                                          colorHex.toString(),
                                  },
                                );
                                if (context.mounted) {
                                  context
                                      .read<SingleBucketBloc>()
                                      .add(const SingleBucketEvent.started());
                                }
                              },
                        title: isIncomplete
                            ? context.l10n.upload
                            : (card.organizationName.isNotEmpty
                                ? card.organizationName
                                : card.title!),
                        organizationName: card.organizationName,
                        actionDate: card.actionDate,
                        aiStatus: isIncomplete
                            ? CardBucketStatus.needs
                            : card.aiStatus,
                        bucketColor: effectiveBucketColor,
                        bucketIconUrl:
                            card.bucketIconUrl ?? fallbackBucketIconUrl,
                        backgroundColor: backgroundColor,
                        microhint: card.microhint,
                        repeats: card.repeats,
                      );
                    },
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
