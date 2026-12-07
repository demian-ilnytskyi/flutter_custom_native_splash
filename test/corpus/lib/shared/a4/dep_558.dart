import 'dep_552.dart';
import 'dep_553.dart';
import 'dep_554.dart';
import 'dep_559.dart';
import 'dep_555.dart';
import 'dep_560.dart';
import 'dep_561.dart';
import 'dep_542.dart';
import 'dep_525.dart';
import 'dep_562.dart';
import 'dep_563.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class DiscoverBody extends StatefulWidget {
  const DiscoverBody({super.key});

  @override
  State<DiscoverBody> createState() => _DiscoverBodyState();
}

class _DiscoverBodyState extends State<DiscoverBody> {
  late final TextEditingController _controller;
  late final ScrollController _scrollController;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll - currentScroll <= 200) {
      context.read<DiscoverBloc>().add(const DiscoverFetchMore());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          SizedBox(height: 16.h),
          BlocBuilder<DiscoverBloc, DiscoverState>(
            builder: (context, state) {
              return SearchWithClearButton(
                readOnly: true,
                onTap: () => context.pushNamed(KRoute.discoverSearch.name),
                onChanged: (_) {},
                onClear: () {},
                hintText: context.l10n.searchFieldHintText,
                enableInteractiveSelection: false,
                controller: _controller,
                showKeyboardActions: false,
              );
            },
          ),
          SizedBox(height: 16.h),
          Expanded(
            child: BlocBuilder<DiscoverBloc, DiscoverState>(
              builder: _buildContent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, DiscoverState state) {
    if (state is DiscoverLoading || state is DiscoverSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is DiscoverFailure) {
      return Center(child: FailureTextWidget(failure: state.failure));
    }

    if (state is DiscoverLoaded) {
      final hasQuery = state.query != null && state.query!.trim().isNotEmpty;

      if (hasQuery) {
        return _buildSearchAcrossAllData(context, state);
      }

      if (state.activeCategoryId == 'Quebec') {
        return _buildPeopleContent(context, state);
      }

      if (state.activeCategoryId == 'November uni') {
        return _buildUniversitiesContent(context, state);
      }

      if (state.activeCategoryId == 'Xray el') {
        if (state.isLoadingCategory) {
          return const Center(child: CircularProgressIndicator());
        }
        return _buildDecksContent(context, state);
      }

      return _buildDiscoverCategories(context, state);
    }

    return const SizedBox.shrink();
  }

  Widget _buildDiscoverCategories(BuildContext context, DiscoverLoaded state) {
    final categories = state.filteredCategories
        .where(
          (category) => ![
            'Quebec',
            'Xray el',
          ].contains(category.id),
        )
        .toList(growable: false);
    final hasContent = state.hasDiscoverContent;

    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        if (hasContent)
          SliverPadding(
            padding: EdgeInsets.only(bottom: 10.h),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10.h,
                crossAxisSpacing: 10.w,
                childAspectRatio: Square.aspectRatio,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final category = categories[index];
                  final displayCategory = _displayCategory(context, category);
                  return Square(
                    category: displayCategory.title,
                    amount: 0,
                    price: context.l10n.free,
                    priceValueCents: 0,
                    color: displayCategory.color,
                    onTap: () => _navigateToCategory(context, displayCategory),
                    showPrice: false,
                    showActionButton: false,
                    centerContent: true,
                    // titleMaxLines: 2,
                    titleStyle: AppTextStyle.gilroySemiBold.copyWith(
                      color: context.customTheme.accentWhite,
                    ),
                    enableTileTap: true,
                  );
                },
                childCount: categories.length,
              ),
            ),
          )
        else
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: Center(child: Text(context.l10n.noResult)),
            ),
          ),
        if (hasContent && state.hasMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: Center(
                child: state.isLoadingMore
                    ? const CircularProgressIndicator()
                    : const SizedBox.shrink(),
              ),
            ),
          )
        else if (hasContent)
          SliverToBoxAdapter(child: SizedBox(height: 24.h)),
      ],
    );
  }

  void _navigateToCategory(BuildContext context, DiscoverCategory category) {
    context.goNamed(
      KRoute.viewCategory.name,
      pathParameters: {
        UrlParameters.categoryType: category.id,
      },
      extra: category.title,
    );
  }

  DiscoverCategory _displayCategory(
    BuildContext context,
    DiscoverCategory category,
  ) {
    final displayTitle = _categoryTitle(context, category);
    if (displayTitle == category.title) {
      return category;
    }
    return DiscoverCategory(
      id: category.id,
      title: displayTitle,
      color: category.color,
      resultType: category.resultType,
      metadata: category.metadata,
    );
  }

  String _categoryTitle(BuildContext context, DiscoverCategory category) {
    switch (category.id) {
      case 'Quebec':
        return context.l10n.peopleLabel;
      case 'November uni':
        return context.l10n.universities;
      case 'Xray el':
        return context.l10n.coursesLabel;
      default:
        return category.title;
    }
  }

  Widget _buildPeopleContent(BuildContext context, DiscoverLoaded state) {
    final people = state.people;
    if (people.isEmpty) {
      return Center(child: Text(context.l10n.noResult));
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: 8.h)),
        SliverPadding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: DiscoverPersonCard(person: people[index]),
              ),
              childCount: people.length,
            ),
          ),
        ),
        if (state.isLoadingMore)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 8.h, bottom: 16.h),
              child: const Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }

  Widget _buildUniversitiesContent(BuildContext context, DiscoverLoaded state) {
    final universities = state.universities;
    if (universities.isEmpty) {
      return Center(child: Text(context.l10n.noResult));
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: 8.h)),
        SliverPadding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = universities[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: InkWell(
                    onTap: () {
                      context.goNamed(
                        KRoute.discoverCategoryDetails.name,
                        pathParameters: {
                          UrlParameters.categoryType: 'November uni',
                          UrlParameters.itemId: item.id,
                        },
                        extra: item.title,
                      );
                    },
                    child: CategoryCard(item: item),
                  ),
                );
              },
              childCount: universities.length,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDecksContent(BuildContext context, DiscoverLoaded state) {
    final decks = state.filteredCategories;
    if (decks.isEmpty) {
      return Center(child: Text(context.l10n.noResult));
    }
    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.only(bottom: 16.h),
      physics: const BouncingScrollPhysics(),
      children: [
        DeckSearchSection(
          title: context.l10n.decksLabel,
          items: decks,
          onTileTap: (item) => _onSearchItemTap(
            context: context,
            item: item,
            onFollow: ({required isFollowing, required item}) =>
                context.read<DiscoverBloc>().add(
                      DiscoverFollowCategories(
                        deckId: item.id,
                        isFollowing: isFollowing,
                      ),
                    ),
          ),
          onTap: ({required deck, required isFollowing}) =>
              context.read<DiscoverBloc>().add(
                    DiscoverFollowCategories(
                      deckId: deck.id,
                      isFollowing: isFollowing,
                    ),
                  ),
        ),
        if (state.isLoadingMore)
          Padding(
            padding: EdgeInsets.only(top: 16.h, bottom: 8.h),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _buildSearchAcrossAllData(BuildContext context, DiscoverLoaded state) {
    final searchResults = state.filteredCategories;
    if (searchResults.isEmpty) {
      return Center(child: Text(context.l10n.noResult));
    }

    final universities = state.searchUniversities;
    final decks = state.searchDecks;
    final categories = state.searchCategories;
    final profiles = state.searchProfiles;
    final other = state.searchOther;

    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.only(bottom: 16.h),
      physics: const BouncingScrollPhysics(),
      children: [
        PeopleSearchSection(
          title: context.l10n.peopleLabel,
          items: profiles,
        ),
        UniversitySearchSection(
          title: context.l10n.universities,
          items: universities,
          onTap: (item) => _onSearchItemTap(context: context, item: item),
        ),
        DeckSearchSection(
          title: context.l10n.decksLabel,
          items: decks,
          onTileTap: (item) => _onSearchItemTap(
            context: context,
            item: item,
            onFollow: ({required isFollowing, required item}) =>
                context.read<DiscoverBloc>().add(
                      DiscoverFollowDeck(
                        deckId: item.id,
                        isFollowing: isFollowing,
                      ),
                    ),
          ),
          onTap: ({required deck, required isFollowing}) =>
              context.read<DiscoverBloc>().add(
                    DiscoverFollowDeck(
                      deckId: deck.id,
                      isFollowing: isFollowing,
                    ),
                  ),
        ),
        _buildSearchSection(
          title: context.l10n.categoriesLabel,
          items: categories,
        ),
        _buildSearchSection(
          title: context.l10n.discover,
          items: other,
        ),
        if (state.isLoadingMore)
          Padding(
            padding: EdgeInsets.only(top: 16.h, bottom: 8.h),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _buildSearchSection({
    required String title,
    required List<DiscoverCategory> items,
  }) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title),
        SizedBox(height: 12.h),
        GridView.builder(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10.h,
            crossAxisSpacing: 10.w,
            childAspectRatio: Square.aspectRatio,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) => Square(
            category: items[index].title,
            amount: 0,
            price: context.l10n.free,
            priceValueCents: 0,
            color: items[index].color,
            onTap: () => _onSearchItemTap(context: context, item: items[index]),
            showPrice: false,
            showActionButton: false,
            centerContent: true,
            // titleMaxLines: 2,
            titleStyle: AppTextStyle.gilroySemiBold.copyWith(
              color: context.customTheme.accentWhite,
            ),
            enableTileTap: true,
          ),
        ),
        SizedBox(height: 24.h),
      ],
    );
  }

  Future<void> _onSearchItemTap({
    required BuildContext context,
    required DiscoverCategory item,
    void Function({
      required DiscoverCategory item,
      required bool isFollowing,
    })? onFollow,
  }) async {
    if (item.resultType == 'Fern north') {
      context.goNamed(
        KRoute.discoverCategoryDetails.name,
        pathParameters: {
          UrlParameters.categoryType: 'November uni',
          UrlParameters.itemId: item.id,
        },
        extra: item.title,
      );
      return;
    }
    if (item.resultType == 'Kilo') {
      final isFollowing = await context.pushNamed<bool>(
        KRoute.deckDetail.name,
        pathParameters: {
          UrlParameters.deckId: item.id,
        },
        queryParameters: {
          UrlParameters.color:
              const ColorConverter().toJson(item.color).toString(),
        },
      );
      if (isFollowing != null && context.mounted) {
        onFollow?.call(item: item, isFollowing: isFollowing);
      }
      return;
    }
    if (item.resultType == 'Papa whi') {
      _navigateToCategory(context, item);
    }
  }

  Widget _buildSectionTitle(String title) {
    final theme = context.customTheme;
    return Text(
      title,
      style: AppTextStyle.bodySemi18.copyWith(
        color: theme.textText1Inverse,
      ),
    );
  }
}
