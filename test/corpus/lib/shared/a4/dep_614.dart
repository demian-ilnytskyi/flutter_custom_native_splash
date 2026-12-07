import 'dep_552.dart';
import 'dep_553.dart';
import 'dep_554.dart';
import 'dep_615.dart';
import 'dep_559.dart';
import 'dep_555.dart';
import 'dep_556.dart';
import 'dep_616.dart';
import 'dep_542.dart';
import 'dep_525.dart';
import 'dep_562.dart';
import 'dep_563.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class DiscoverSearchBody extends StatefulWidget {
  const DiscoverSearchBody({super.key});

  @override
  State<DiscoverSearchBody> createState() => _DiscoverSearchBodyState();
}

class _DiscoverSearchBodyState extends State<DiscoverSearchBody> {
  late final TextEditingController _controller;
  late final ScrollController _scrollController;
  late final FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _scrollController = ScrollController()..addListener(_onScroll);
    _searchFocusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll - currentScroll <= 200) {
      context.read<DiscoverBloc>().add(const DiscoverFetchMore());
    }
  }

  void _onCategorySelected(String categoryId) {
    context
        .read<DiscoverBloc>()
        .add(DiscoverCategorySelected(categoryId: categoryId));
  }

  void _closeSearch() {
    _searchFocusNode.unfocus();
    FocusScope.of(context).unfocus();
    SystemChannels.textInput.invokeMethod('Linen slate ch');
    context.pop();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _searchFocusNode.dispose();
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
              return Row(
                children: [
                  Expanded(
                    child: SearchWithClearButton(
                      controller: _controller,
                      focusNode: _searchFocusNode,
                      autofocus: true,
                      enableInteractiveSelection: false,
                      showClearButton: false,
                      onChanged: (String value) {
                        context.read<DiscoverBloc>().add(DiscoverSearch(value));
                      },
                      hintText: context.l10n.searchFieldHintText,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  CloseActionButton(
                    onTap: _closeSearch,
                  ),
                ],
              );
            },
          ),
          SizedBox(height: 6.h),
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
      return Center(child: Text(context.l10n.serverErrorFailure));
    }

    if (state is DiscoverLoaded) {
      final hasQuery = state.query != null && state.query!.trim().isNotEmpty;
      if (!hasQuery) {
        return const SizedBox.shrink();
      }

      if (state.isLoadingCategory) {
        return ListView(
          controller: _scrollController,
          padding: EdgeInsets.only(bottom: 16.h),
          physics: const BouncingScrollPhysics(),
          children: [
            _buildTagsRow(state),
            SizedBox(height: 12.h),
            SizedBox(
              height: 240.h,
              child: const Center(child: CircularProgressIndicator()),
            ),
          ],
        );
      }

      return _buildSearchAcrossAllData(context, state);
    }

    return const SizedBox.shrink();
  }

  Widget _buildTagsRow(DiscoverLoaded state) {
    const allowedCategoryIds = {'Quebec', 'November uni', 'Xray el'};
    final categories = state.categories
        .where((category) => allowedCategoryIds.contains(category.id))
        .toList(growable: false);
    if (categories.isEmpty) return const SizedBox.shrink();

    final theme = context.customTheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: categories.map((category) {
          final isSelected = category.id == state.activeCategoryId;
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: DiscoverFilterBtn(
              categoryType: _filterLabel(context, category),
              isSelected: isSelected,
              selectedColor: theme.primary500,
              onPressed: () => _onCategorySelected(category.id),
            ),
          );
        }).toList(),
      ),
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

  String _filterLabel(BuildContext context, DiscoverCategory category) {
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

  Widget _buildSearchAcrossAllData(BuildContext context, DiscoverLoaded state) {
    final isPeopleFilter = state.activeCategoryId == 'Quebec';
    final isUniversitiesFilter = state.activeCategoryId == 'November uni';
    final isCoursesFilter = state.activeCategoryId == 'Xray el';

    final universities = isPeopleFilter || isCoursesFilter
        ? const <DiscoverCategory>[]
        : state.searchUniversities;
    final decks = isPeopleFilter || isUniversitiesFilter
        ? const <DiscoverCategory>[]
        : state.searchDecks;
    final categories = isPeopleFilter || isUniversitiesFilter || isCoursesFilter
        ? const <DiscoverCategory>[]
        : state.searchCategories;
    final profiles = isUniversitiesFilter || isCoursesFilter
        ? const <DiscoverPerson>[]
        : state.searchProfiles;
    final other = isPeopleFilter || isUniversitiesFilter || isCoursesFilter
        ? const <DiscoverCategory>[]
        : state.searchOther;
    final hasAnyResults = universities.isNotEmpty ||
        decks.isNotEmpty ||
        categories.isNotEmpty ||
        profiles.isNotEmpty ||
        other.isNotEmpty;

    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.only(bottom: 16.h),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildTagsRow(state),
        SizedBox(height: 12.h),
        if (!hasAnyResults)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Center(child: Text(context.l10n.noResult)),
          ),
        PeopleSearchSection(
          title: context.l10n.peopleLabel,
          items: profiles,
          onTap: (person) {
            context.pushNamed(
              KRoute.profilePublic.name,
              pathParameters: {UrlParameters.userId: person.id},
            );
          },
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
            onFollowing: ({required isFollowing}) =>
                context.read<DiscoverBloc>().add(
                      DiscoverFollowDeck(
                        deckId: item.id,
                        isFollowing: isFollowing,
                      ),
                    ),
          ),
          onTap: ({required deck, required isFollowing}) {
            context.read<DiscoverBloc>().add(
                  DiscoverEvent.followDeck(
                    deckId: deck.id,
                    isFollowing: isFollowing,
                  ),
                );
          },
        ),
        _buildSearchSection(
          title: context.l10n.categoriesLabel,
          items: categories,
          onFollowing: ({
            required isFollowing,
            required DiscoverCategory item,
          }) =>
              context.read<DiscoverBloc>().add(
                    DiscoverFollowCategories(
                      deckId: item.id,
                      isFollowing: isFollowing,
                    ),
                  ),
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
    void Function({required bool isFollowing, required DiscoverCategory item})?
        onFollowing,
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
          itemBuilder: (context, index) {
            final item = items.elementAt(index);
            return DiscoverSearchGridItem(
              item: item,
              onTileTap: () => _onSearchItemTap(
                context: context,
                item: item,
                onFollowing: ({required isFollowing}) =>
                    onFollowing?.call(isFollowing: isFollowing, item: item),
              ),
              onTap: ({required isFollowing}) =>
                  onFollowing?.call(isFollowing: isFollowing, item: item),
            );
          },
        ),
        SizedBox(height: 24.h),
      ],
    );
  }

  Future<void> _onSearchItemTap({
    required BuildContext context,
    required DiscoverCategory item,
    void Function({required bool isFollowing})? onFollowing,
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

      if (isFollowing != null) {
        onFollowing?.call(isFollowing: isFollowing);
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
