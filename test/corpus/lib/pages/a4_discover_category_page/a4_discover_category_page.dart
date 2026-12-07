import '../../shared/a4/dep_564.dart';
import '../../shared/a4/dep_560.dart';
import '../../shared/a4/dep_525.dart';
import '../../shared/a4/dep_562.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class DiscoverCategoryPage extends StatelessWidget {
  const DiscoverCategoryPage({
    required this.categoryId,
    super.key,
  });

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    return _DiscoverCategoryView(categoryId: categoryId);
  }
}

class _DiscoverCategoryView extends StatefulWidget {
  const _DiscoverCategoryView({required this.categoryId});

  final String categoryId;

  @override
  State<_DiscoverCategoryView> createState() => _DiscoverCategoryViewState();
}

class _DiscoverCategoryViewState extends State<_DiscoverCategoryView> {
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
      context.read<DiscoverCategoryBloc>().add(
            DiscoverCategoryEvent.loadMore(
              categoryId: widget.categoryId,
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

  @override
  Widget build(BuildContext context) {
    final categoryTitle = widget.categoryId == 'November uni'
        ? context.l10n.universities
        : (widget.categoryId.isNotEmpty
            ? widget.categoryId
            : context.l10n.discover);

    return AppScaffold(
      appBar: CustomAppBar(
        onBack: () => context.goNamed(KRoute.discover.name),
        pathName: KRoute.discover.name,
        title: categoryTitle,
      ),
      body: BlocBuilder<DiscoverCategoryBloc, DiscoverCategoryState>(
        builder: (context, state) {
          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                sliver: SliverMainAxisGroup(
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
                          context.read<DiscoverCategoryBloc>().add(
                                DiscoverCategoryEvent.search(
                                  query: value,
                                  categoryId: widget.categoryId,
                                ),
                              );
                        },
                        onClear: () {
                          context.read<DiscoverCategoryBloc>().add(
                                DiscoverCategoryEvent.clear(
                                  categoryId: widget.categoryId,
                                ),
                              );
                        },
                        hintText: context.l10n.searchFieldHintText,
                      ),
                    ),
                    SliverList.separated(
                      itemCount: state.items.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 8.h),
                      itemBuilder: (context, index) {
                        final item = state.items[index];
                        return InkWell(
                          onTap: () {
                            context.goNamed(
                              KRoute.discoverCategoryDetails.name,
                              pathParameters: {
                                UrlParameters.categoryType: widget.categoryId,
                                UrlParameters.itemId: item.id,
                              },
                              extra: item.title,
                            );
                          },
                          child: CategoryCard(item: item),
                        );
                      },
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                    if (state.status.isError)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: TryAgainWidget(
                          failure: state.failure,
                          onPressed: () {
                            context.read<DiscoverCategoryBloc>().add(
                                  DiscoverCategoryEvent.started(
                                    widget.categoryId,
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
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
