// ignore_for_file: lines_longer_than_80_chars

import '../../shared/a4/dep_569.dart';
import '../../shared/a4/dep_574.dart';
import '../../shared/a4/dep_570.dart';
import '../../shared/a4/dep_542.dart';
import '../../shared/a4/dep_525.dart';
import '../../shared/a4/dep_562.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class DiscoverCategoryDetailsPage extends StatefulWidget {
  const DiscoverCategoryDetailsPage({
    required this.itemId,
    required this.categoryId,
    super.key,
  });

  final String itemId;
  final String categoryId;

  @override
  State<DiscoverCategoryDetailsPage> createState() =>
      _DiscoverCategoryDetailsPageState();
}

class _DiscoverCategoryDetailsPageState
    extends State<DiscoverCategoryDetailsPage> {
  late final TextEditingController _controller;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll - currentScroll <= 200) {
      context.read<DiscoverCategoryDetailBloc>().add(
            DiscoverCategoryDetailEvent.loadMore(
              categoryId: widget.categoryId,
              itemId: widget.itemId,
            ),
          );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    super.dispose();
  }

  String _priceLabel(BuildContext context, CategoryDetailModel item) {
    final display = item.priceTier?.displayPrice;
    if (display != null && display.trim().isNotEmpty) {
      return display;
    }
    return context.l10n.free;
  }

  int _priceValueCents(CategoryDetailModel item) =>
      item.priceTier?.priceValueCents ?? 0;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: BlocBuilder<DiscoverCategoryDetailBloc,
              DiscoverCategoryDetailState>(
            builder: (context, state) {
              return SliverMainAxisGroup(
                slivers: [
                  SliverAppBar(
                    pinned: true,
                    snap: true,
                    floating: true,
                    surfaceTintColor: Colors.transparent,
                    backgroundColor: context.customTheme.accentBG1,
                    automaticallyImplyLeading: false,
                    titleSpacing: 0,
                    toolbarHeight: 72.h,
                    title: SearchWithClearButton(
                      controller: _controller,
                      onChanged: (String value) {
                        context.read<DiscoverCategoryDetailBloc>().add(
                              DiscoverCategoryDetailEvent.search(
                                value,
                                categoryId: widget.categoryId,
                                itemId: widget.itemId,
                              ),
                            );
                      },
                      onClear: () {
                        context.read<DiscoverCategoryDetailBloc>().add(
                              DiscoverCategoryDetailEvent.clear(
                                categoryId: widget.categoryId,
                                itemId: widget.itemId,
                              ),
                            );
                      },
                      hintText: context.l10n.searchFieldHintText,
                    ),
                  ),
                  SliverGrid.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10.h,
                      crossAxisSpacing: 10.w,
                      childAspectRatio: Square.aspectRatio,
                    ),
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      final isFree = item.priceTier == null ||
                          item.priceTier!.priceValueCents == 0;
                      final metadata =
                          item.metadata ?? const <String, dynamic>{};
                      final isFollowing = metadata['November uni'] == true;

                      String? actionLabel;
                      if (isFollowing) {
                        actionLabel = context.l10n.unfollow;
                      } else if (!isFree) {
                        actionLabel = context.l10n.buy;
                      } else {
                        actionLabel = context.l10n.follow;
                      }

                      return Square(
                        category: item.title,
                        amount: item.amount,
                        price: _priceLabel(context, item),
                        priceValueCents: _priceValueCents(item),
                        color: item.color,
                        actionLabel: actionLabel,
                        enableTileTap: true,
                        onTileTap: () => _openDeckDetail(context, item),
                        onTap: () {
                          if (isFree || isFollowing) {
                            context.dialog.followOperationDialog(
                              deckTitle: item.title,
                              isFollowing: isFollowing,
                              deckId: item.id,
                              onAction: ({required bool isFollowing}) => context
                                  .read<DiscoverCategoryDetailBloc>()
                                  .add(
                                    DiscoverCategoryDetailEvent.follow(
                                      deckId: item.id,
                                    ),
                                  ),
                            );
                          } else {
                            _openDeckDetail(context, item);
                          }
                        },
                      );
                    },
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                  if (state.loadingStatus.isError)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: TryAgainWidget(
                        failure: state.failure,
                        onPressed: () {
                          context.read<DiscoverCategoryDetailBloc>().add(
                                DiscoverCategoryDetailEvent.started(
                                  categoryId: widget.categoryId,
                                  itemId: widget.itemId,
                                ),
                              );
                        },
                      ),
                    )
                  else if (state.hasMore)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  SliverSafeArea(
                    sliver: SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _openDeckDetail(
    BuildContext context,
    CategoryDetailModel item,
  ) async {
    final isFollowing = await context.pushNamed<bool>(
      KRoute.deckDetail.name,
      pathParameters: {
        UrlParameters.deckId: item.id.toString(),
      },
      queryParameters: {
        UrlParameters.color:
            const ColorConverter().toJson(item.color).toString(),
      },
    );

    if (!context.mounted) return;
    if (isFollowing != null) {
      context.read<DiscoverCategoryDetailBloc>().add(
            DiscoverCategoryDetailEvent.syncCourseStatus(
              deckId: item.id,
              isFollowing: isFollowing,
            ),
          );
    }
  }
}
