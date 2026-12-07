import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class ReviewCard extends StatefulWidget {
  const ReviewCard({super.key});

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final int _totalPages = 5;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) => _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

  void _goToPrevious() =>
      _goToPage((_currentPage - 1 + _totalPages) % _totalPages);

  void _goToNext() => _goToPage((_currentPage + 1) % _totalPages);

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;
    final tt = Theme.of(context).textTheme;

    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersionEnum,
      builder: (context, appVersion) {
        final height = appVersion.isDesk ? 185.0 : 220.0;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height,
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (page) => setState(() => _currentPage = page),
                itemCount: _totalPages,
                itemBuilder: (context, index) {
                  final l10n = context.l10n;
                  final quote = switch (index) {
                    0 => l10n.welcomeReviewQuote,
                    1 => l10n.welcomeReviewQuote2,
                    2 => l10n.welcomeReviewQuote3,
                    3 => l10n.welcomeReviewQuote4,
                    _ => l10n.welcomeReviewQuote5,
                  };
                  final author = switch (index) {
                    0 => l10n.welcomeReviewAuthor,
                    1 => l10n.welcomeReviewAuthor2,
                    2 => l10n.welcomeReviewAuthor3,
                    3 => l10n.welcomeReviewAuthor4,
                    _ => l10n.welcomeReviewAuthor5,
                  };

                  return Container(
                    padding: const EdgeInsets.all(24),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: theme.reviewCardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: mainMid),
                      boxShadow: [
                        BoxShadow(
                          color: theme.textPrimary.withValues(alpha: 0.08),
                          blurRadius: 30,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _StarRating(starCount: 5),
                        const SizedBox(height: 16),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Text(
                              quote,
                              style: tt.bodyLarge?.copyWith(
                                color: theme.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          author,
                          style: tt.bodyLarge?.copyWith(
                            color: theme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            _ReviewNavigation(
              currentPage: _currentPage,
              totalPages: _totalPages,
              onPrevious: _goToPrevious,
              onNext: _goToNext,
            ),
          ],
        );
      },
    );
  }
}

class _StarRating extends StatelessWidget {
  const _StarRating({required this.starCount});
  final int starCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        starCount,
        (index) => Padding(
          padding: EdgeInsets.only(right: index < starCount - 1 ? 6 : 0),
          child: SvgPicture.asset(
            'assets/a5_change_email_view_109.svg',
            width: 26,
            height: 26,
          ),
        ),
      ),
    );
  }
}

/// The row of [← dots →] that sits below the review card.
class _ReviewNavigation extends StatelessWidget {
  const _ReviewNavigation({
    required this.currentPage,
    required this.totalPages,
    required this.onPrevious,
    required this.onNext,
  });

  final int currentPage;
  final int totalPages;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ArrowButton(
          assetPath: 'assets/a5_calendar_view_96.svg',
          onTap: onPrevious,
        ),
        DotsIndicator(count: totalPages, activeIndex: currentPage),
        _ArrowButton(
            assetPath: 'assets/a5_calendar_view_97.svg', onTap: onNext),
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.assetPath, required this.onTap});
  final String assetPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: context.appThemeExt.textPrimary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: SvgPicture.asset(
          assetPath,
          colorFilter: ColorFilter.mode(
            context.appThemeExt.panelText,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
