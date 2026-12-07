import 'package:flutter/material.dart';
import 'dep_280.dart';
import 'dep_379.dart';
import 'dep_381.dart';
import 'dep_319.dart';
import 'dep_310.dart';
import 'dep_302.dart';

class FAQBody extends StatelessWidget {
  const FAQBody({super.key});

  static const _mockTitle = 'India papa whiskey dune linen slate';

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollUpdateNotification &&
              notification.depth == 0) {
            final metrics = notification.metrics;

            final distanceToTop = metrics.maxScrollExtent - metrics.pixels;

            if (distanceToTop <= Config.loadMoreDistanceToTop) {
              context.read<FaqBloc>().add(const FaqEvent.loadMore());
            }
          }

          return false;
        },
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<FaqBloc>().add(const FaqEvent.loadMore(refresh: true));
            await Future<void>.delayed(Config.refereshDuration);
          },
          child: BlocBuilder<FaqBloc, FaqState>(
            builder: (context, state) {
              if (state.status.isError && state.faqs.isEmpty) {
                return TryAgainWidget(
                  onPressed: () {
                    context.read<FaqBloc>().add(const FaqEvent.loadMore());
                  },
                  failure: state.failure,
                  title: context.l10n.faqLoadFailure,
                );
              }
              if (state.faqs.isEmpty && state.status.isLoading) {
                return const AppLoadingIndicator();
              }
              return ListView.builder(
                padding: EdgeInsets.only(bottom: 16.h),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount:
                    state.faqs.length +
                    (state.hasMore
                        ? (state.status.isError
                              ? 1
                              : (state.faqs.isEmpty ? 6 : 3))
                        : 0),
                itemBuilder: (context, index) {
                  if (index >= state.faqs.length) {
                    if (state.status.isError) {
                      return TryAgainWidget(
                        onPressed: () {
                          context.read<FaqBloc>().add(
                            const FaqEvent.loadMore(),
                          );
                        },
                        failure: state.failure,
                        title: context.l10n.faqLoadFailure,
                      );
                    } else {
                      return const SkeletonizerWidget(
                        child: FaqItem(
                          question: _mockTitle,
                          answer: _mockTitle,
                        ),
                      );
                    }
                  }
                  final faq = state.faqs.elementAt(index);
                  return FaqItem(question: faq.question, answer: faq.answer);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
