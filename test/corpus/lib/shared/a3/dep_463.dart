import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_462.dart';
import 'dep_464.dart';
import 'dep_434.dart';

class DataLoadExampleBody extends StatelessWidget {
  const DataLoadExampleBody({super.key});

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
              context.read<DataLoadExampleBloc>().add(
                    const DataLoadExampleEvent.loadMore(),
                  );
            }
          }

          return false;
        },
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<DataLoadExampleBloc>().add(
                  const DataLoadExampleEvent.loadMore(refresh: true),
                );
            await Future<void>.delayed(Config.referDuration);
          },
          child: BlocBuilder<DataLoadExampleBloc, DataLoadExampleState>(
            builder: (context, state) {
              if (state.status.isError && state.dataLoadExamples.isEmpty) {
                return TryAgainWidget(
                  onPressed: () {
                    context.read<DataLoadExampleBloc>().add(
                          const DataLoadExampleEvent.loadMore(),
                        );
                  },
                  failure: state.failure,
                );
              }
              return ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: state.dataLoadExamples.length +
                    (state.hasMore
                        ? (state.status.isError
                            ? 1
                            : (state.dataLoadExamples.isEmpty ? 6 : 3))
                        : 0),
                itemBuilder: (context, index) {
                  if (index >= state.dataLoadExamples.length) {
                    if (state.status.isError) {
                      return TryAgainWidget(
                        onPressed: () {
                          context.read<DataLoadExampleBloc>().add(
                                const DataLoadExampleEvent.loadMore(),
                              );
                        },
                        failure: state.failure,
                      );
                    } else {
                      return const SkeletonizerWidget(
                        child: DataLoadExampleItem(
                          question: _mockTitle,
                          answer: _mockTitle,
                        ),
                      );
                    }
                  }
                  final dataLoadExample = state.dataLoadExamples.elementAt(
                    index,
                  );
                  return DataLoadExampleItem(
                    question: dataLoadExample.question,
                    answer: dataLoadExample.answer,
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
